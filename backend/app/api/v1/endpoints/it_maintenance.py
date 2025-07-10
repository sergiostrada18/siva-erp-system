"""
API endpoints para gestión de mantenimientos de TI
"""
from fastapi import APIRouter, Depends, HTTPException, Query, Request
from typing import Optional, List
from datetime import datetime, timedelta
from beanie import PydanticObjectId

from app.core.security import get_current_active_user
from app.models.user import User
from app.models.it_maintenance import ITMaintenance, MaintenanceStatus
from app.schemas.it_schemas import (
    ITMaintenanceCreate, 
    ITMaintenanceUpdate, 
    ITMaintenanceResponse,
    MaintenanceSchedule
)
from app.services.audit_service import AuditService, ActionType

router = APIRouter()

@router.post("/", response_model=ITMaintenanceResponse)
async def create_maintenance(
    maintenance_data: ITMaintenanceCreate,
    current_user: User = Depends(get_current_active_user),
    request: Request = None
):
    """
    Crear un nuevo mantenimiento de TI
    """
    try:
        # Verificar que el activo existe
        from app.models.it_asset import ITAsset
        asset = await ITAsset.get(PydanticObjectId(maintenance_data.asset_id))
        if not asset:
            raise HTTPException(status_code=404, detail="Activo no encontrado")
        
        # Crear el mantenimiento
        maintenance = ITMaintenance(
            **maintenance_data.dict(),
            created_by=str(current_user.id)
        )
        
        await maintenance.save()
        
        # Registrar en auditoría
        await AuditService.log_action(
            action_type=ActionType.SYSTEM_ACTION,
            description=f"Mantenimiento creado: {maintenance_data.maintenance_type}",
            user=current_user,
            request=request,
            resource_type="ITMaintenance",
            resource_id=str(maintenance.id),
            resource_name=maintenance_data.maintenance_type,
            metadata={
                "asset_id": maintenance_data.asset_id,
                "maintenance_type": maintenance_data.maintenance_type,
                "scheduled_date": maintenance_data.scheduled_date.isoformat(),
                "priority": maintenance_data.priority
            }
        )
        
        return ITMaintenanceResponse(**maintenance.dict())
        
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.get("/", response_model=List[ITMaintenanceResponse])
async def list_maintenances(
    skip: int = Query(0, ge=0),
    limit: int = Query(50, ge=1, le=100),
    asset_id: Optional[str] = None,
    status: Optional[MaintenanceStatus] = None,
    maintenance_type: Optional[str] = None,
    assigned_technician: Optional[str] = None,
    date_from: Optional[datetime] = None,
    date_to: Optional[datetime] = None,
    current_user: User = Depends(get_current_active_user)
):
    """
    Obtener lista de mantenimientos con filtros opcionales
    """
    try:
        # Construir filtros
        filters = {}
        
        if asset_id:
            filters["asset_id"] = asset_id
        if status:
            filters["status"] = status
        if maintenance_type:
            filters["maintenance_type"] = {"$regex": maintenance_type, "$options": "i"}
        if assigned_technician:
            filters["assigned_technician"] = assigned_technician
        
        # Filtros de fecha
        if date_from or date_to:
            date_filter = {}
            if date_from:
                date_filter["$gte"] = date_from
            if date_to:
                date_filter["$lte"] = date_to
            filters["scheduled_date"] = date_filter
        
        # Obtener mantenimientos con paginación
        maintenances = await ITMaintenance.find(filters).skip(skip).limit(limit).to_list()
        
        return [ITMaintenanceResponse(**maintenance.dict()) for maintenance in maintenances]
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.get("/schedule", response_model=MaintenanceSchedule)
async def get_maintenance_schedule(
    current_user: User = Depends(get_current_active_user)
):
    """
    Obtener cronograma de mantenimientos organizados por fechas
    """
    try:
        now = datetime.utcnow()
        week_start = now - timedelta(days=now.weekday())
        week_end = week_start + timedelta(days=6)
        next_week_start = week_end + timedelta(days=1)
        next_week_end = next_week_start + timedelta(days=6)
        month_end = now + timedelta(days=30)
        
        # Mantenimientos vencidos
        overdue = await ITMaintenance.find({
            "scheduled_date": {"$lt": now},
            "status": {"$in": [MaintenanceStatus.SCHEDULED, MaintenanceStatus.IN_PROGRESS]}
        }).to_list()
        
        # Esta semana
        this_week = await ITMaintenance.find({
            "scheduled_date": {"$gte": week_start, "$lte": week_end},
            "status": {"$in": [MaintenanceStatus.SCHEDULED, MaintenanceStatus.IN_PROGRESS]}
        }).to_list()
        
        # Próxima semana
        next_week = await ITMaintenance.find({
            "scheduled_date": {"$gte": next_week_start, "$lte": next_week_end},
            "status": MaintenanceStatus.SCHEDULED
        }).to_list()
        
        # Este mes
        this_month = await ITMaintenance.find({
            "scheduled_date": {"$gte": now, "$lte": month_end},
            "status": MaintenanceStatus.SCHEDULED
        }).to_list()
        
        return MaintenanceSchedule(
            overdue=[ITMaintenanceResponse(**m.dict()) for m in overdue],
            this_week=[ITMaintenanceResponse(**m.dict()) for m in this_week],
            next_week=[ITMaintenanceResponse(**m.dict()) for m in next_week],
            this_month=[ITMaintenanceResponse(**m.dict()) for m in this_month]
        )
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.get("/{maintenance_id}", response_model=ITMaintenanceResponse)
async def get_maintenance(
    maintenance_id: str,
    current_user: User = Depends(get_current_active_user)
):
    """
    Obtener detalles de un mantenimiento específico
    """
    try:
        maintenance = await ITMaintenance.get(PydanticObjectId(maintenance_id))
        if not maintenance:
            raise HTTPException(status_code=404, detail="Mantenimiento no encontrado")
        
        return ITMaintenanceResponse(**maintenance.dict())
        
    except ValueError:
        raise HTTPException(status_code=400, detail="ID de mantenimiento inválido")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.put("/{maintenance_id}", response_model=ITMaintenanceResponse)
async def update_maintenance(
    maintenance_id: str,
    maintenance_update: ITMaintenanceUpdate,
    current_user: User = Depends(get_current_active_user),
    request: Request = None
):
    """
    Actualizar un mantenimiento existente
    """
    try:
        maintenance = await ITMaintenance.get(PydanticObjectId(maintenance_id))
        if not maintenance:
            raise HTTPException(status_code=404, detail="Mantenimiento no encontrado")
        
        # Actualizar campos
        update_data = maintenance_update.dict(exclude_unset=True)
        if update_data:
            update_data["updated_at"] = datetime.utcnow()
            
            for field, value in update_data.items():
                setattr(maintenance, field, value)
            
            await maintenance.save()
        
        # Registrar en auditoría
        await AuditService.log_action(
            action_type=ActionType.UPDATE_RECORD,
            description=f"Mantenimiento actualizado: {maintenance.maintenance_type}",
            user=current_user,
            request=request,
            resource_type="ITMaintenance",
            resource_id=str(maintenance.id),
            resource_name=maintenance.maintenance_type,
            metadata={
                "updated_fields": list(update_data.keys()),
                "asset_id": maintenance.asset_id,
                "status": maintenance.status
            }
        )
        
        return ITMaintenanceResponse(**maintenance.dict())
        
    except ValueError:
        raise HTTPException(status_code=400, detail="ID de mantenimiento inválido")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.post("/{maintenance_id}/start")
async def start_maintenance(
    maintenance_id: str,
    current_user: User = Depends(get_current_active_user),
    request: Request = None
):
    """
    Iniciar un mantenimiento programado
    """
    try:
        maintenance = await ITMaintenance.get(PydanticObjectId(maintenance_id))
        if not maintenance:
            raise HTTPException(status_code=404, detail="Mantenimiento no encontrado")
        
        if maintenance.status != MaintenanceStatus.SCHEDULED:
            raise HTTPException(
                status_code=400, 
                detail=f"No se puede iniciar mantenimiento en estado: {maintenance.status}"
            )
        
        # Actualizar estado
        maintenance.status = MaintenanceStatus.IN_PROGRESS
        maintenance.updated_at = datetime.utcnow()
        
        # Asignar técnico si no está asignado
        if not maintenance.assigned_technician:
            maintenance.assigned_technician = str(current_user.id)
        
        await maintenance.save()
        
        # Registrar en auditoría
        await AuditService.log_action(
            action_type=ActionType.SYSTEM_ACTION,
            description=f"Mantenimiento iniciado: {maintenance.maintenance_type}",
            user=current_user,
            request=request,
            resource_type="ITMaintenance",
            resource_id=str(maintenance.id),
            resource_name=maintenance.maintenance_type,
            metadata={
                "asset_id": maintenance.asset_id,
                "maintenance_type": maintenance.maintenance_type,
                "assigned_technician": maintenance.assigned_technician
            }
        )
        
        return {"message": "Mantenimiento iniciado exitosamente"}
        
    except ValueError:
        raise HTTPException(status_code=400, detail="ID de mantenimiento inválido")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.post("/{maintenance_id}/complete")
async def complete_maintenance(
    maintenance_id: str,
    completion_notes: str,
    actual_hours: Optional[float] = None,
    actual_cost: Optional[float] = None,
    parts_used: Optional[List[str]] = None,
    current_user: User = Depends(get_current_active_user),
    request: Request = None
):
    """
    Completar un mantenimiento en progreso
    """
    try:
        maintenance = await ITMaintenance.get(PydanticObjectId(maintenance_id))
        if not maintenance:
            raise HTTPException(status_code=404, detail="Mantenimiento no encontrado")
        
        if maintenance.status != MaintenanceStatus.IN_PROGRESS:
            raise HTTPException(
                status_code=400, 
                detail=f"No se puede completar mantenimiento en estado: {maintenance.status}"
            )
        
        # Actualizar mantenimiento
        maintenance.status = MaintenanceStatus.COMPLETED
        maintenance.completion_notes = completion_notes
        maintenance.completed_date = datetime.utcnow()
        maintenance.updated_at = datetime.utcnow()
        
        if actual_hours is not None:
            maintenance.actual_hours = actual_hours
        if actual_cost is not None:
            maintenance.actual_cost = actual_cost
        if parts_used is not None:
            maintenance.parts_used = parts_used
        
        await maintenance.save()
        
        # Actualizar fecha de último mantenimiento del activo
        from app.models.it_asset import ITAsset
        asset = await ITAsset.get(PydanticObjectId(maintenance.asset_id))
        if asset:
            asset.last_maintenance = datetime.utcnow()
            asset.updated_at = datetime.utcnow()
            await asset.save()
        
        # Registrar en auditoría
        await AuditService.log_action(
            action_type=ActionType.SYSTEM_ACTION,
            description=f"Mantenimiento completado: {maintenance.maintenance_type}",
            user=current_user,
            request=request,
            resource_type="ITMaintenance",
            resource_id=str(maintenance.id),
            resource_name=maintenance.maintenance_type,
            metadata={
                "asset_id": maintenance.asset_id,
                "maintenance_type": maintenance.maintenance_type,
                "actual_hours": actual_hours,
                "actual_cost": actual_cost
            }
        )
        
        return {"message": "Mantenimiento completado exitosamente"}
        
    except ValueError:
        raise HTTPException(status_code=400, detail="ID de mantenimiento inválido")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.delete("/{maintenance_id}")
async def delete_maintenance(
    maintenance_id: str,
    current_user: User = Depends(get_current_active_user),
    request: Request = None
):
    """
    Cancelar/eliminar un mantenimiento
    """
    try:
        maintenance = await ITMaintenance.get(PydanticObjectId(maintenance_id))
        if not maintenance:
            raise HTTPException(status_code=404, detail="Mantenimiento no encontrado")
        
        # Solo permitir eliminar si está programado
        if maintenance.status == MaintenanceStatus.COMPLETED:
            raise HTTPException(
                status_code=400, 
                detail="No se puede eliminar un mantenimiento completado"
            )
        
        # Guardar información para auditoría
        maintenance_info = {
            "asset_id": maintenance.asset_id,
            "maintenance_type": maintenance.maintenance_type,
            "scheduled_date": maintenance.scheduled_date.isoformat(),
            "status": maintenance.status
        }
        
        await maintenance.delete()
        
        # Registrar en auditoría
        await AuditService.log_action(
            action_type=ActionType.DELETE_RECORD,
            description=f"Mantenimiento eliminado: {maintenance.maintenance_type}",
            user=current_user,
            request=request,
            resource_type="ITMaintenance",
            resource_id=maintenance_id,
            resource_name=maintenance.maintenance_type,
            metadata=maintenance_info
        )
        
        return {"message": "Mantenimiento eliminado exitosamente"}
        
    except ValueError:
        raise HTTPException(status_code=400, detail="ID de mantenimiento inválido")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")
