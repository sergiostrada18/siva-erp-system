from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Optional
from datetime import datetime, timedelta

from app.core.security import get_current_user
from app.models.user import User
from app.models.warranty import Warranty, WarrantyStatus, WarrantyType
from app.models.supplier import Supplier
from app.services.audit_service import AuditService, ActionType

router = APIRouter()


@router.post("/", response_model=dict)
async def create_warranty(
    warranty: Warranty,
    current_user: User = Depends(get_current_user)
):
    """Crear una nueva garantía"""
    try:
        # Verificar que el proveedor existe
        supplier = await Supplier.find_one(Supplier.supplier_id == warranty.supplier_id)
        if not supplier:
            raise HTTPException(status_code=404, detail="Proveedor no encontrado")
        
        # Asignar información del usuario y proveedor
        warranty.created_by = current_user.email
        warranty.supplier_name = supplier.company_name
        
        # Guardar garantía
        await warranty.create()
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.CREATE,
            description=f"Garantía creada: {warranty.warranty_number} - {warranty.product_name}",
            user=current_user,
            resource_type="warranty",
            resource_id=warranty.warranty_id,
            resource_name=warranty.product_name
        )
        
        return {
            "message": "Garantía creada exitosamente",
            "warranty_id": warranty.warranty_id,
            "warranty_number": warranty.warranty_number
        }
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/", response_model=List[Warranty])
async def get_warranties(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=1000),
    status: Optional[WarrantyStatus] = None,
    warranty_type: Optional[WarrantyType] = None,
    supplier_id: Optional[str] = None,
    expiring_soon: Optional[bool] = None,
    search: Optional[str] = None,
    current_user: User = Depends(get_current_user)
):
    """Obtener lista de garantías con filtros"""
    try:
        query = {}
        
        # Filtrar por estado
        if status:
            query["status"] = status
        
        # Filtrar por tipo
        if warranty_type:
            query["warranty_type"] = warranty_type
        
        # Filtrar por proveedor
        if supplier_id:
            query["supplier_id"] = supplier_id
        
        # Filtrar garantías que expiran pronto (próximos 30 días)
        if expiring_soon:
            thirty_days_from_now = datetime.utcnow() + timedelta(days=30)
            query["end_date"] = {"$lte": thirty_days_from_now}
            query["status"] = WarrantyStatus.ACTIVE
        
        # Búsqueda por texto
        if search:
            query["$or"] = [
                {"warranty_number": {"$regex": search, "$options": "i"}},
                {"product_name": {"$regex": search, "$options": "i"}},
                {"supplier_name": {"$regex": search, "$options": "i"}},
                {"serial_number": {"$regex": search, "$options": "i"}},
                {"product_model": {"$regex": search, "$options": "i"}}
            ]
        
        warranties = await Warranty.find(query).sort("-created_at").skip(skip).limit(limit).to_list()
        return warranties
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/{warranty_id}", response_model=Warranty)
async def get_warranty(
    warranty_id: str,
    current_user: User = Depends(get_current_user)
):
    """Obtener una garantía específica"""
    try:
        warranty = await Warranty.find_one(Warranty.warranty_id == warranty_id)
        if not warranty:
            raise HTTPException(status_code=404, detail="Garantía no encontrada")
        
        return warranty
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.put("/{warranty_id}", response_model=dict)
async def update_warranty(
    warranty_id: str,
    warranty_data: dict,
    current_user: User = Depends(get_current_user)
):
    """Actualizar una garantía"""
    try:
        warranty = await Warranty.find_one(Warranty.warranty_id == warranty_id)
        if not warranty:
            raise HTTPException(status_code=404, detail="Garantía no encontrada")
        
        # Actualizar campos
        update_data = {k: v for k, v in warranty_data.items() if v is not None}
        update_data["updated_at"] = datetime.utcnow()
        
        await warranty.update({"$set": update_data})
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.UPDATE,
            description=f"Garantía actualizada: {warranty.warranty_number}",
            user=current_user,
            resource_type="warranty",
            resource_id=warranty_id,
            resource_name=warranty.product_name
        )
        
        return {"message": "Garantía actualizada exitosamente"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.post("/{warranty_id}/claim", response_model=dict)
async def create_warranty_claim(
    warranty_id: str,
    description: str,
    current_user: User = Depends(get_current_user)
):
    """Crear un reclamo de garantía"""
    try:
        warranty = await Warranty.find_one(Warranty.warranty_id == warranty_id)
        if not warranty:
            raise HTTPException(status_code=404, detail="Garantía no encontrada")
        
        # Verificar que la garantía esté activa
        if not warranty.is_active:
            raise HTTPException(
                status_code=400,
                detail="La garantía no está activa o ha expirado"
            )
        
        # Crear reclamo
        claim = {
            "claim_id": f"CLAIM_{len(warranty.claims) + 1:03d}",
            "claim_date": datetime.utcnow(),
            "description": description,
            "status": "pending"
        }
        
        # Agregar reclamo a la garantía
        warranty.claims.append(claim)
        
        # Cambiar estado de la garantía a "reclamada"
        warranty.status = WarrantyStatus.CLAIMED
        warranty.updated_at = datetime.utcnow()
        
        await warranty.save()
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.CREATE,
            description=f"Reclamo de garantía creado: {warranty.warranty_number} - {claim['claim_id']}",
            user=current_user,
            resource_type="warranty_claim",
            resource_id=warranty_id,
            resource_name=warranty.product_name
        )
        
        return {
            "message": "Reclamo de garantía creado exitosamente",
            "claim_id": claim["claim_id"]
        }
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.put("/{warranty_id}/claim/{claim_id}", response_model=dict)
async def update_warranty_claim(
    warranty_id: str,
    claim_id: str,
    claim_data: dict,
    current_user: User = Depends(get_current_user)
):
    """Actualizar un reclamo de garantía"""
    try:
        warranty = await Warranty.find_one(Warranty.warranty_id == warranty_id)
        if not warranty:
            raise HTTPException(status_code=404, detail="Garantía no encontrada")
        
        # Buscar el reclamo
        claim_index = None
        for i, claim in enumerate(warranty.claims):
            if claim["claim_id"] == claim_id:
                claim_index = i
                break
        
        if claim_index is None:
            raise HTTPException(status_code=404, detail="Reclamo no encontrado")
        
        # Actualizar campos del reclamo
        for key, value in claim_data.items():
            if key in ["status", "resolution", "cost", "notes"]:
                warranty.claims[claim_index][key] = value
        
        # Si se marca como completado, agregar fecha de resolución
        if claim_data.get("status") == "completed":
            warranty.claims[claim_index]["resolved_date"] = datetime.utcnow()
            
            # Verificar si todos los reclamos están completados
            all_completed = all(
                claim["status"] == "completed" for claim in warranty.claims
            )
            
            if all_completed:
                warranty.status = WarrantyStatus.COMPLETED
        
        warranty.updated_at = datetime.utcnow()
        await warranty.save()
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.UPDATE,
            description=f"Reclamo de garantía actualizado: {warranty.warranty_number} - {claim_id}",
            user=current_user,
            resource_type="warranty_claim",
            resource_id=warranty_id,
            resource_name=warranty.product_name
        )
        
        return {"message": "Reclamo de garantía actualizado exitosamente"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/expiring/alerts")
async def get_expiring_warranties(
    days_ahead: int = Query(30, ge=1, le=365),
    current_user: User = Depends(get_current_user)
):
    """Obtener alertas de garantías que expiran"""
    try:
        cutoff_date = datetime.utcnow() + timedelta(days=days_ahead)
        
        warranties = await Warranty.find({
            "status": WarrantyStatus.ACTIVE,
            "end_date": {"$lte": cutoff_date}
        }).sort("end_date").to_list()
        
        alerts = []
        for warranty in warranties:
            days_remaining = warranty.days_remaining
            urgency = "critical" if days_remaining <= 7 else "warning" if days_remaining <= 30 else "info"
            
            alerts.append({
                "warranty_id": warranty.warranty_id,
                "warranty_number": warranty.warranty_number,
                "product_name": warranty.product_name,
                "supplier_name": warranty.supplier_name,
                "end_date": warranty.end_date,
                "days_remaining": days_remaining,
                "urgency": urgency
            })
        
        return {
            "total_expiring": len(alerts),
            "alerts": alerts,
            "summary": {
                "critical": sum(1 for a in alerts if a["urgency"] == "critical"),
                "warning": sum(1 for a in alerts if a["urgency"] == "warning"),
                "info": sum(1 for a in alerts if a["urgency"] == "info")
            }
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/reports/summary")
async def get_warranties_summary(
    current_user: User = Depends(get_current_user)
):
    """Obtener resumen de garantías"""
    try:
        warranties = await Warranty.find().to_list()
        
        total_warranties = len(warranties)
        by_status = {}
        by_type = {}
        by_supplier = {}
        
        for warranty in warranties:
            # Por estado
            status = warranty.status.value
            by_status[status] = by_status.get(status, 0) + 1
            
            # Por tipo
            w_type = warranty.warranty_type.value
            by_type[w_type] = by_type.get(w_type, 0) + 1
            
            # Por proveedor
            supplier = warranty.supplier_name
            by_supplier[supplier] = by_supplier.get(supplier, 0) + 1
        
        # Garantías activas
        active_warranties = sum(1 for w in warranties if w.status == WarrantyStatus.ACTIVE)
        
        # Garantías por expirar (próximos 30 días)
        expiring_soon = sum(1 for w in warranties if w.is_active and w.days_remaining <= 30)
        
        return {
            "summary": {
                "total_warranties": total_warranties,
                "active_warranties": active_warranties,
                "expiring_soon": expiring_soon
            },
            "by_status": by_status,
            "by_type": by_type,
            "by_supplier": by_supplier
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")
