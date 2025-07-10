from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Optional
from datetime import datetime

from app.core.security import get_current_user
from app.models.user import User
from app.models.quotation import Quotation, QuotationStatus
from app.models.supplier import Supplier
from app.services.audit_service import AuditService, ActionType

router = APIRouter()


@router.post("/", response_model=dict)
async def create_quotation(
    quotation: Quotation,
    current_user: User = Depends(get_current_user)
):
    """Crear una nueva cotización"""
    try:
        # Verificar que el proveedor existe
        supplier = await Supplier.find_one(Supplier.supplier_id == quotation.supplier_id)
        if not supplier:
            raise HTTPException(status_code=404, detail="Proveedor no encontrado")
        
        # Asignar información del usuario
        quotation.created_by = current_user.email
        quotation.supplier_name = supplier.company_name
        
        # Calcular totales
        quotation.subtotal = sum(item.total for item in quotation.items)
        quotation.tax_amount = quotation.subtotal * (quotation.tax_percentage / 100)
        quotation.total_amount = quotation.subtotal + quotation.tax_amount - quotation.discount_amount
        
        # Guardar cotización
        await quotation.create()
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.CREATE,
            description=f"Cotización creada: {quotation.quotation_number}",
            user=current_user,
            resource_type="quotation",
            resource_id=quotation.quotation_id,
            resource_name=quotation.title
        )
        
        return {
            "message": "Cotización creada exitosamente",
            "quotation_id": quotation.quotation_id,
            "quotation_number": quotation.quotation_number
        }
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/", response_model=List[Quotation])
async def get_quotations(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=1000),
    status: Optional[QuotationStatus] = None,
    supplier_id: Optional[str] = None,
    search: Optional[str] = None,
    current_user: User = Depends(get_current_user)
):
    """Obtener lista de cotizaciones con filtros"""
    try:
        query = {}
        
        # Filtrar por estado
        if status:
            query["status"] = status
        
        # Filtrar por proveedor
        if supplier_id:
            query["supplier_id"] = supplier_id
        
        # Búsqueda por texto
        if search:
            query["$or"] = [
                {"quotation_number": {"$regex": search, "$options": "i"}},
                {"title": {"$regex": search, "$options": "i"}},
                {"supplier_name": {"$regex": search, "$options": "i"}},
                {"description": {"$regex": search, "$options": "i"}}
            ]
        
        quotations = await Quotation.find(query).sort("-quotation_date").skip(skip).limit(limit).to_list()
        return quotations
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/{quotation_id}", response_model=Quotation)
async def get_quotation(
    quotation_id: str,
    current_user: User = Depends(get_current_user)
):
    """Obtener una cotización específica"""
    try:
        quotation = await Quotation.find_one(Quotation.quotation_id == quotation_id)
        if not quotation:
            raise HTTPException(status_code=404, detail="Cotización no encontrada")
        
        return quotation
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.put("/{quotation_id}", response_model=dict)
async def update_quotation(
    quotation_id: str,
    quotation_data: dict,
    current_user: User = Depends(get_current_user)
):
    """Actualizar una cotización"""
    try:
        quotation = await Quotation.find_one(Quotation.quotation_id == quotation_id)
        if not quotation:
            raise HTTPException(status_code=404, detail="Cotización no encontrada")
        
        # Actualizar campos
        update_data = {k: v for k, v in quotation_data.items() if v is not None}
        update_data["updated_at"] = datetime.utcnow()
        
        # Recalcular totales si se actualizaron items
        if "items" in update_data:
            items = update_data["items"]
            subtotal = sum(item.get("total", 0) for item in items)
            tax_percentage = quotation_data.get("tax_percentage", quotation.tax_percentage)
            discount_amount = quotation_data.get("discount_amount", quotation.discount_amount)
            
            update_data["subtotal"] = subtotal
            update_data["tax_amount"] = subtotal * (tax_percentage / 100)
            update_data["total_amount"] = subtotal + update_data["tax_amount"] - discount_amount
        
        await quotation.update({"$set": update_data})
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.UPDATE,
            description=f"Cotización actualizada: {quotation.quotation_number}",
            user=current_user,
            resource_type="quotation",
            resource_id=quotation_id,
            resource_name=quotation.title
        )
        
        return {"message": "Cotización actualizada exitosamente"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.post("/{quotation_id}/approve", response_model=dict)
async def approve_quotation(
    quotation_id: str,
    current_user: User = Depends(get_current_user)
):
    """Aprobar una cotización"""
    try:
        quotation = await Quotation.find_one(Quotation.quotation_id == quotation_id)
        if not quotation:
            raise HTTPException(status_code=404, detail="Cotización no encontrada")
        
        if quotation.status != QuotationStatus.RECEIVED:
            raise HTTPException(
                status_code=400, 
                detail="Solo se pueden aprobar cotizaciones recibidas"
            )
        
        await quotation.update({"$set": {
            "status": QuotationStatus.APPROVED,
            "updated_at": datetime.utcnow()
        }})
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.APPROVE,
            description=f"Cotización aprobada: {quotation.quotation_number}",
            user=current_user,
            resource_type="quotation",
            resource_id=quotation_id,
            resource_name=quotation.title
        )
        
        return {"message": "Cotización aprobada exitosamente"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.post("/{quotation_id}/reject", response_model=dict)
async def reject_quotation(
    quotation_id: str,
    reason: str,
    current_user: User = Depends(get_current_user)
):
    """Rechazar una cotización"""
    try:
        quotation = await Quotation.find_one(Quotation.quotation_id == quotation_id)
        if not quotation:
            raise HTTPException(status_code=404, detail="Cotización no encontrada")
        
        await quotation.update({"$set": {
            "status": QuotationStatus.REJECTED,
            "notes": f"Rechazada: {reason}",
            "updated_at": datetime.utcnow()
        }})
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.REJECT,
            description=f"Cotización rechazada: {quotation.quotation_number} - {reason}",
            user=current_user,
            resource_type="quotation",
            resource_id=quotation_id,
            resource_name=quotation.title
        )
        
        return {"message": "Cotización rechazada exitosamente"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.delete("/{quotation_id}", response_model=dict)
async def delete_quotation(
    quotation_id: str,
    current_user: User = Depends(get_current_user)
):
    """Eliminar una cotización"""
    try:
        quotation = await Quotation.find_one(Quotation.quotation_id == quotation_id)
        if not quotation:
            raise HTTPException(status_code=404, detail="Cotización no encontrada")
        
        # Solo permitir eliminar cotizaciones en borrador
        if quotation.status not in [QuotationStatus.DRAFT, QuotationStatus.REJECTED]:
            raise HTTPException(
                status_code=400,
                detail="Solo se pueden eliminar cotizaciones en borrador o rechazadas"
            )
        
        await quotation.delete()
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.DELETE,
            description=f"Cotización eliminada: {quotation.quotation_number}",
            user=current_user,
            resource_type="quotation",
            resource_id=quotation_id,
            resource_name=quotation.title
        )
        
        return {"message": "Cotización eliminada exitosamente"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/reports/summary")
async def get_quotations_summary(
    start_date: Optional[datetime] = None,
    end_date: Optional[datetime] = None,
    current_user: User = Depends(get_current_user)
):
    """Obtener resumen de cotizaciones"""
    try:
        query = {}
        
        if start_date and end_date:
            query["quotation_date"] = {
                "$gte": start_date,
                "$lte": end_date
            }
        
        quotations = await Quotation.find(query).to_list()
        
        # Calcular estadísticas
        total_quotations = len(quotations)
        total_amount = sum(q.total_amount for q in quotations)
        
        by_status = {}
        by_supplier = {}
        
        for quotation in quotations:
            # Por estado
            status = quotation.status.value
            by_status[status] = by_status.get(status, 0) + 1
            
            # Por proveedor
            supplier = quotation.supplier_name
            if supplier not in by_supplier:
                by_supplier[supplier] = {"count": 0, "amount": 0}
            by_supplier[supplier]["count"] += 1
            by_supplier[supplier]["amount"] += quotation.total_amount
        
        return {
            "summary": {
                "total_quotations": total_quotations,
                "total_amount": total_amount,
                "average_amount": total_amount / total_quotations if total_quotations > 0 else 0
            },
            "by_status": by_status,
            "by_supplier": by_supplier,
            "period": {
                "start_date": start_date,
                "end_date": end_date
            }
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")
