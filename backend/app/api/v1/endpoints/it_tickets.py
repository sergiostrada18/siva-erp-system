"""
Endpoints para tickets de TI (ITIL básico)
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query, Request
from typing import Any, List, Optional
from beanie import PydanticObjectId
from datetime import datetime, timedelta

from app.models.it_ticket import ITTicket, TicketType, TicketStatus, TicketPriority, TicketCategory, TicketUpdate
from app.models.user import User
from app.core.security import get_current_user
from app.services.audit_service import AuditService, ActionType, LogLevel

router = APIRouter()

@router.get("/", response_model=List[dict])
async def get_tickets(
    skip: int = 0,
    limit: int = 100,
    status: Optional[TicketStatus] = Query(None),
    priority: Optional[TicketPriority] = Query(None),
    category: Optional[TicketCategory] = Query(None),
    assigned_to: Optional[str] = Query(None),
    requester_id: Optional[str] = Query(None),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener tickets de TI con filtros
    """
    query_filters = {}
    
    if status:
        query_filters["status"] = status
    if priority:
        query_filters["priority"] = priority
    if category:
        query_filters["category"] = category
    if assigned_to:
        query_filters["assigned_to"] = assigned_to
    if requester_id:
        query_filters["requester_id"] = requester_id
    
    tickets = await ITTicket.find(query_filters).skip(skip).limit(limit).sort("-created_at").to_list()
    
    # Convertir a dict para respuesta
    tickets_data = []
    for ticket in tickets:
        ticket_dict = ticket.dict()
        ticket_dict["id"] = str(ticket_dict.get("id", ""))
        
        # Calcular métricas de tiempo
        if ticket.created_at:
            ticket_dict["age_hours"] = (datetime.utcnow() - ticket.created_at).total_seconds() / 3600
        
        if ticket.resolved_at and ticket.created_at:
            ticket_dict["resolution_time_hours"] = (ticket.resolved_at - ticket.created_at).total_seconds() / 3600
        
        # Verificar SLA
        if ticket.sla_target_minutes and ticket.created_at:
            sla_deadline = ticket.created_at + timedelta(minutes=ticket.sla_target_minutes)
            ticket_dict["sla_deadline"] = sla_deadline.isoformat()
            ticket_dict["sla_breached"] = datetime.utcnow() > sla_deadline and ticket.status not in [TicketStatus.RESOLVED, TicketStatus.CLOSED]
        
        tickets_data.append(ticket_dict)
    
    # Log de auditoría
    await AuditService.log_action(
        action_type=ActionType.SYSTEM_RESTORE,  # Usar un ActionType apropiado
        description='Consulta de tickets de TI',
        user=current_user,
        request=request,
        resource_type='it_ticket',
        resource_id='multiple',
        resource_name='Consulta de tickets',
        metadata={"filters": query_filters},
        level=LogLevel.INFO,
        success=True
    )
    
    return tickets_data

@router.post("/", response_model=dict)
async def create_ticket(
    ticket_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Crear nuevo ticket de TI
    """
    try:
        # Generar número de ticket único
        ticket_count = await ITTicket.count()
        ticket_number = f"IT-{datetime.utcnow().year}-{ticket_count + 1:06d}"
        
        # Establecer SLA según prioridad
        sla_targets = {
            TicketPriority.CRITICAL: 60,     # 1 hora
            TicketPriority.HIGH: 240,        # 4 horas
            TicketPriority.MEDIUM: 480,      # 8 horas
            TicketPriority.LOW: 1440         # 24 horas
        }
        
        priority = TicketPriority(ticket_data.get("priority", TicketPriority.MEDIUM))
        sla_target = sla_targets.get(priority, 480)
        
        # Preparar datos del ticket
        ticket_data.update({
            "ticket_number": ticket_number,
            "sla_target_minutes": sla_target,
            "created_at": datetime.utcnow(),
            "updated_at": datetime.utcnow()
        })
        
        # Si el solicitante no se especifica, usar el usuario actual
        if not ticket_data.get("requester_id"):
            ticket_data["requester_id"] = str(current_user.id)
            ticket_data["requester_name"] = current_user.full_name
            ticket_data["requester_email"] = current_user.email
        
        # Crear el ticket
        ticket = ITTicket(**ticket_data)
        await ticket.insert()
        
        result = ticket.dict()
        result["id"] = str(result.get("id", ""))
        
        # Log de auditoría
        await AuditService.log_action(
            action_type=ActionType.SYSTEM_BACKUP,  # Usar un ActionType apropiado
            description=f'Creación de ticket: {ticket.title}',
            user=current_user,
            request=request,
            resource_type='it_ticket',
            resource_id=ticket.ticket_number,
            resource_name=ticket.title,
            new_values=ticket.dict(),
            level=LogLevel.INFO,
            success=True
        )
        
        return result
    except Exception as e:
        await AuditService.log_action(
            action_type=ActionType.SYSTEM_BACKUP,
            description=f'Error al crear ticket',
            user=current_user,
            request=request,
            resource_type='it_ticket',
            level=LogLevel.ERROR,
            success=False,
            error_message=str(e)
        )
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Error al crear ticket: {str(e)}"
        )

@router.get("/{ticket_id}", response_model=dict)
async def get_ticket(
    ticket_id: PydanticObjectId,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener ticket por ID con historial de actualizaciones
    """
    ticket = await ITTicket.get(ticket_id)
    if not ticket:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Ticket no encontrado"
        )
    
    # Obtener historial de actualizaciones
    updates = await TicketUpdate.find(TicketUpdate.ticket_id == str(ticket_id)).sort("created_at").to_list()
    
    result = ticket.dict()
    result["id"] = str(result.get("id", ""))
    result["updates"] = [update.dict() for update in updates]
    
    # Log de auditoría
    await AuditService.log_action(
        action_type=ActionType.SYSTEM_RESTORE,
        description=f'Consulta de ticket: {ticket.title}',
        user=current_user,
        request=request,
        resource_type='it_ticket',
        resource_id=ticket.ticket_number,
        resource_name=ticket.title,
        level=LogLevel.INFO,
        success=True
    )
    
    return result

@router.put("/{ticket_id}", response_model=dict)
async def update_ticket(
    ticket_id: PydanticObjectId,
    ticket_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Actualizar ticket
    """
    ticket = await ITTicket.get(ticket_id)
    if not ticket:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Ticket no encontrado"
        )
    
    # Guardar valores anteriores
    old_values = ticket.dict()
    
    # Actualizar campos
    ticket_data["updated_at"] = datetime.utcnow()
    
    # Manejar cambios de estado especiales
    if "status" in ticket_data:
        new_status = TicketStatus(ticket_data["status"])
        
        if new_status == TicketStatus.RESOLVED and ticket.status != TicketStatus.RESOLVED:
            ticket_data["resolved_at"] = datetime.utcnow()
            if ticket.created_at:
                resolution_time = (datetime.utcnow() - ticket.created_at).total_seconds() / 60
                ticket_data["resolution_time_minutes"] = int(resolution_time)
        
        elif new_status == TicketStatus.CLOSED and ticket.status != TicketStatus.CLOSED:
            ticket_data["closed_at"] = datetime.utcnow()
    
    # Registrar primera respuesta
    if "assigned_to" in ticket_data and not ticket.first_response_at:
        ticket_data["first_response_at"] = datetime.utcnow()
    
    for field, value in ticket_data.items():
        if hasattr(ticket, field):
            setattr(ticket, field, value)
    
    await ticket.save()
    
    # Crear registro de actualización
    if "status" in ticket_data or "assigned_to" in ticket_data:
        update = TicketUpdate(
            ticket_id=str(ticket_id),
            update_type="status_change" if "status" in ticket_data else "assignment",
            description=f"Ticket actualizado por {current_user.full_name}",
            created_by=current_user.email
        )
        await update.insert()
    
    result = ticket.dict()
    result["id"] = str(result.get("id", ""))
    
    # Log de auditoría
    await AuditService.log_action(
        action_type=ActionType.SYSTEM_RESTORE,
        description=f'Actualización de ticket: {ticket.title}',
        user=current_user,
        request=request,
        resource_type='it_ticket',
        resource_id=ticket.ticket_number,
        resource_name=ticket.title,
        old_values=old_values,
        new_values=ticket.dict(),
        level=LogLevel.INFO,
        success=True
    )
    
    return result

@router.post("/{ticket_id}/comments")
async def add_ticket_comment(
    ticket_id: PydanticObjectId,
    comment_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Agregar comentario a un ticket
    """
    ticket = await ITTicket.get(ticket_id)
    if not ticket:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Ticket no encontrado"
        )
    
    # Crear actualización
    update = TicketUpdate(
        ticket_id=str(ticket_id),
        update_type="comment",
        description=comment_data.get("description", ""),
        created_by=current_user.email,
        attachments=comment_data.get("attachments", [])
    )
    await update.insert()
    
    # Actualizar timestamp del ticket
    ticket.updated_at = datetime.utcnow()
    await ticket.save()
    
    return {"message": "Comentario agregado exitosamente"}

@router.get("/dashboard/metrics")
async def get_ticket_metrics(
    days: int = Query(30, description="Días para calcular métricas"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener métricas de tickets para dashboard
    """
    start_date = datetime.utcnow() - timedelta(days=days)
    
    # Tickets por estado
    tickets_by_status = {}
    for ticket_status in TicketStatus:
        count = await ITTicket.count(ITTicket.status == ticket_status)
        tickets_by_status[ticket_status.value] = count
    
    # Tickets por prioridad
    tickets_by_priority = {}
    for priority in TicketPriority:
        count = await ITTicket.count(ITTicket.priority == priority)
        tickets_by_priority[priority.value] = count
    
    # Tickets creados en el período
    tickets_created = await ITTicket.count(ITTicket.created_at >= start_date)
    
    # Tickets resueltos en el período
    tickets_resolved = await ITTicket.count(
        ITTicket.resolved_at >= start_date,
        ITTicket.resolved_at != None
    )
    
    # SLA compliance
    total_resolved = await ITTicket.find(ITTicket.resolved_at != None).to_list()
    sla_compliant = 0
    if total_resolved:
        for ticket in total_resolved:
            if ticket.sla_target_minutes and ticket.resolution_time_minutes:
                if ticket.resolution_time_minutes <= ticket.sla_target_minutes:
                    sla_compliant += 1
    
    sla_compliance_rate = (sla_compliant / len(total_resolved) * 100) if total_resolved else 0
    
    metrics = {
        "tickets_by_status": tickets_by_status,
        "tickets_by_priority": tickets_by_priority,
        "tickets_created_period": tickets_created,
        "tickets_resolved_period": tickets_resolved,
        "total_open_tickets": sum(tickets_by_status[s] for s in ["nuevo", "asignado", "en_progreso", "pendiente"]),
        "sla_compliance_rate": round(sla_compliance_rate, 2),
        "total_tickets": sum(tickets_by_status.values())
    }
    
    return metrics
