from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Optional
from datetime import datetime

from app.core.security import get_current_user
from app.models.user import User
from app.models.requisition import Requisition, RequisitionStatus, ApprovalLevel
from app.services.audit_service import AuditService, ActionType

router = APIRouter()


@router.post("/", response_model=dict)
async def create_requisition(
    requisition: Requisition,
    current_user: User = Depends(get_current_user)
):
    """Crear una nueva requisición"""
    try:
        # Asignar información del usuario
        requisition.requested_by = current_user.email
        requisition.created_by = current_user.email
        
        # Calcular total estimado
        requisition.estimated_total = sum(
            item.estimated_price or 0 for item in requisition.items
        )
        
        # Configurar niveles de aprobación según el monto
        requisition.approval_levels = _configure_approval_levels(requisition.estimated_total)
        
        # Guardar requisición
        await requisition.create()
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.CREATE,
            description=f"Requisición creada: {requisition.requisition_number}",
            user=current_user,
            resource_type="requisition",
            resource_id=requisition.requisition_id,
            resource_name=requisition.title
        )
        
        return {
            "message": "Requisición creada exitosamente",
            "requisition_id": requisition.requisition_id,
            "requisition_number": requisition.requisition_number
        }
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/", response_model=List[Requisition])
async def get_requisitions(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=1000),
    status: Optional[RequisitionStatus] = None,
    department: Optional[str] = None,
    requested_by: Optional[str] = None,
    search: Optional[str] = None,
    current_user: User = Depends(get_current_user)
):
    """Obtener lista de requisiciones con filtros"""
    try:
        query = {}
        
        # Filtrar por estado
        if status:
            query["status"] = status
        
        # Filtrar por departamento
        if department:
            query["department"] = department
        
        # Filtrar por solicitante
        if requested_by:
            query["requested_by"] = requested_by
        
        # Búsqueda por texto
        if search:
            query["$or"] = [
                {"requisition_number": {"$regex": search, "$options": "i"}},
                {"title": {"$regex": search, "$options": "i"}},
                {"description": {"$regex": search, "$options": "i"}},
                {"department": {"$regex": search, "$options": "i"}}
            ]
        
        requisitions = await Requisition.find(query).sort("-created_at").skip(skip).limit(limit).to_list()
        return requisitions
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/{requisition_id}", response_model=Requisition)
async def get_requisition(
    requisition_id: str,
    current_user: User = Depends(get_current_user)
):
    """Obtener una requisición específica"""
    try:
        requisition = await Requisition.find_one(Requisition.requisition_id == requisition_id)
        if not requisition:
            raise HTTPException(status_code=404, detail="Requisición no encontrada")
        
        return requisition
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.put("/{requisition_id}", response_model=dict)
async def update_requisition(
    requisition_id: str,
    requisition_data: dict,
    current_user: User = Depends(get_current_user)
):
    """Actualizar una requisición"""
    try:
        requisition = await Requisition.find_one(Requisition.requisition_id == requisition_id)
        if not requisition:
            raise HTTPException(status_code=404, detail="Requisición no encontrada")
        
        # Solo permitir actualizar requisiciones en borrador
        if requisition.status != RequisitionStatus.DRAFT:
            raise HTTPException(
                status_code=400,
                detail="Solo se pueden actualizar requisiciones en borrador"
            )
        
        # Actualizar campos
        update_data = {k: v for k, v in requisition_data.items() if v is not None}
        update_data["updated_at"] = datetime.utcnow()
        
        # Recalcular total estimado si se actualizaron items
        if "items" in update_data:
            items = update_data["items"]
            estimated_total = sum(item.get("estimated_price", 0) or 0 for item in items)
            update_data["estimated_total"] = estimated_total
            
            # Reconfigurar niveles de aprobación
            update_data["approval_levels"] = _configure_approval_levels(estimated_total)
        
        await requisition.update({"$set": update_data})
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.UPDATE,
            description=f"Requisición actualizada: {requisition.requisition_number}",
            user=current_user,
            resource_type="requisition",
            resource_id=requisition_id,
            resource_name=requisition.title
        )
        
        return {"message": "Requisición actualizada exitosamente"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.post("/{requisition_id}/submit", response_model=dict)
async def submit_requisition(
    requisition_id: str,
    current_user: User = Depends(get_current_user)
):
    """Enviar requisición para aprobación"""
    try:
        requisition = await Requisition.find_one(Requisition.requisition_id == requisition_id)
        if not requisition:
            raise HTTPException(status_code=404, detail="Requisición no encontrada")
        
        if requisition.status != RequisitionStatus.DRAFT:
            raise HTTPException(
                status_code=400,
                detail="Solo se pueden enviar requisiciones en borrador"
            )
        
        # Cambiar estado a pendiente de aprobación
        await requisition.update({"$set": {
            "status": RequisitionStatus.PENDING_APPROVAL,
            "updated_at": datetime.utcnow()
        }})
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.SUBMIT,
            description=f"Requisición enviada para aprobación: {requisition.requisition_number}",
            user=current_user,
            resource_type="requisition",
            resource_id=requisition_id,
            resource_name=requisition.title
        )
        
        # TODO: Enviar notificación al aprobador
        
        return {"message": "Requisición enviada para aprobación"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.post("/{requisition_id}/approve", response_model=dict)
async def approve_requisition(
    requisition_id: str,
    comments: Optional[str] = None,
    current_user: User = Depends(get_current_user)
):
    """Aprobar una requisición"""
    try:
        requisition = await Requisition.find_one(Requisition.requisition_id == requisition_id)
        if not requisition:
            raise HTTPException(status_code=404, detail="Requisición no encontrada")
        
        if requisition.status != RequisitionStatus.PENDING_APPROVAL:
            raise HTTPException(
                status_code=400,
                detail="Solo se pueden aprobar requisiciones pendientes de aprobación"
            )
        
        # Verificar si el usuario tiene permisos para aprobar
        # TODO: Implementar lógica de permisos por rol
        
        # Actualizar nivel de aprobación actual
        current_level = requisition.current_approval_level
        if current_level < len(requisition.approval_levels):
            requisition.approval_levels[current_level].status = "approved"
            requisition.approval_levels[current_level].approver_user_id = current_user.id
            requisition.approval_levels[current_level].approval_date = datetime.utcnow()
            requisition.approval_levels[current_level].comments = comments
            
            # Avanzar al siguiente nivel
            requisition.current_approval_level += 1
            
            # Verificar si se completaron todas las aprobaciones
            if requisition.current_approval_level >= len(requisition.approval_levels):
                requisition.status = RequisitionStatus.APPROVED
            
            await requisition.save()
            
            # Registrar auditoría
            await AuditService.log_action(
                action_type=ActionType.APPROVE,
                description=f"Requisición aprobada (nivel {current_level + 1}): {requisition.requisition_number}",
                user=current_user,
                resource_type="requisition",
                resource_id=requisition_id,
                resource_name=requisition.title
            )
            
            return {"message": "Requisición aprobada exitosamente"}
        
        raise HTTPException(status_code=400, detail="No hay niveles de aprobación pendientes")
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.post("/{requisition_id}/reject", response_model=dict)
async def reject_requisition(
    requisition_id: str,
    reason: str,
    current_user: User = Depends(get_current_user)
):
    """Rechazar una requisición"""
    try:
        requisition = await Requisition.find_one(Requisition.requisition_id == requisition_id)
        if not requisition:
            raise HTTPException(status_code=404, detail="Requisición no encontrada")
        
        if requisition.status != RequisitionStatus.PENDING_APPROVAL:
            raise HTTPException(
                status_code=400,
                detail="Solo se pueden rechazar requisiciones pendientes de aprobación"
            )
        
        await requisition.update({"$set": {
            "status": RequisitionStatus.REJECTED,
            "rejection_reason": reason,
            "updated_at": datetime.utcnow()
        }})
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.REJECT,
            description=f"Requisición rechazada: {requisition.requisition_number} - {reason}",
            user=current_user,
            resource_type="requisition",
            resource_id=requisition_id,
            resource_name=requisition.title
        )
        
        return {"message": "Requisición rechazada exitosamente"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/pending-approvals/my")
async def get_my_pending_approvals(
    current_user: User = Depends(get_current_user)
):
    """Obtener requisiciones pendientes de aprobación para el usuario actual"""
    try:
        # TODO: Implementar lógica basada en roles del usuario
        # Por ahora, devolvemos todas las pendientes
        
        requisitions = await Requisition.find(
            Requisition.status == RequisitionStatus.PENDING_APPROVAL
        ).to_list()
        
        return {
            "pending_approvals": len(requisitions),
            "requisitions": requisitions
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


def _configure_approval_levels(estimated_total: float) -> List[ApprovalLevel]:
    """Configurar niveles de aprobación según el monto"""
    levels = []
    
    if estimated_total <= 10000:
        # Hasta $10,000 - Solo supervisor
        levels.append(ApprovalLevel(
            level=1,
            approver_role="supervisor"
        ))
    elif estimated_total <= 50000:
        # $10,001 - $50,000 - Supervisor + Gerente
        levels.extend([
            ApprovalLevel(level=1, approver_role="supervisor"),
            ApprovalLevel(level=2, approver_role="manager")
        ])
    elif estimated_total <= 100000:
        # $50,001 - $100,000 - Supervisor + Gerente + Director
        levels.extend([
            ApprovalLevel(level=1, approver_role="supervisor"),
            ApprovalLevel(level=2, approver_role="manager"),
            ApprovalLevel(level=3, approver_role="director")
        ])
    else:
        # Más de $100,000 - Todos los niveles
        levels.extend([
            ApprovalLevel(level=1, approver_role="supervisor"),
            ApprovalLevel(level=2, approver_role="manager"),
            ApprovalLevel(level=3, approver_role="director"),
            ApprovalLevel(level=4, approver_role="ceo")
        ])
    
    return levels
