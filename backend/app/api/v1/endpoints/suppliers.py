from fastapi import APIRouter, Depends, HTTPException, Query
from typing import List, Optional
from datetime import datetime

from app.core.security import get_current_user
from app.models.user import User
from app.models.supplier import Supplier, SupplierStatus
from app.services.audit_service import AuditService, ActionType

router = APIRouter()


@router.post("/", response_model=dict)
async def create_supplier(
    supplier: Supplier,
    current_user: User = Depends(get_current_user)
):
    """Crear un nuevo proveedor"""
    try:
        # Verificar si ya existe un proveedor con el mismo ID
        existing = await Supplier.find_one(Supplier.supplier_id == supplier.supplier_id)
        if existing:
            raise HTTPException(
                status_code=400,
                detail="Ya existe un proveedor con este ID"
            )
        
        # Verificar RFC si se proporciona
        if supplier.rfc:
            existing_rfc = await Supplier.find_one(Supplier.rfc == supplier.rfc)
            if existing_rfc:
                raise HTTPException(
                    status_code=400,
                    detail="Ya existe un proveedor con este RFC"
                )
        
        # Guardar proveedor
        await supplier.create()
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.CREATE,
            description=f"Proveedor creado: {supplier.company_name}",
            user=current_user,
            resource_type="supplier",
            resource_id=supplier.supplier_id,
            resource_name=supplier.company_name
        )
        
        return {
            "message": "Proveedor creado exitosamente",
            "supplier_id": supplier.supplier_id
        }
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/", response_model=List[Supplier])
async def get_suppliers(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, ge=1, le=1000),
    status: Optional[SupplierStatus] = None,
    category: Optional[str] = None,
    search: Optional[str] = None,
    current_user: User = Depends(get_current_user)
):
    """Obtener lista de proveedores con filtros"""
    try:
        query = {}
        
        # Filtrar por estado
        if status:
            query["status"] = status
        
        # Filtrar por categoría
        if category:
            query["category"] = category
        
        # Búsqueda por texto
        if search:
            query["$or"] = [
                {"company_name": {"$regex": search, "$options": "i"}},
                {"commercial_name": {"$regex": search, "$options": "i"}},
                {"rfc": {"$regex": search, "$options": "i"}},
                {"supplier_id": {"$regex": search, "$options": "i"}}
            ]
        
        suppliers = await Supplier.find(query).skip(skip).limit(limit).to_list()
        return suppliers
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/{supplier_id}", response_model=Supplier)
async def get_supplier(
    supplier_id: str,
    current_user: User = Depends(get_current_user)
):
    """Obtener un proveedor específico"""
    try:
        supplier = await Supplier.find_one(Supplier.supplier_id == supplier_id)
        if not supplier:
            raise HTTPException(status_code=404, detail="Proveedor no encontrado")
        
        return supplier
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.put("/{supplier_id}", response_model=dict)
async def update_supplier(
    supplier_id: str,
    supplier_data: dict,
    current_user: User = Depends(get_current_user)
):
    """Actualizar un proveedor"""
    try:
        supplier = await Supplier.find_one(Supplier.supplier_id == supplier_id)
        if not supplier:
            raise HTTPException(status_code=404, detail="Proveedor no encontrado")
        
        # Actualizar campos
        update_data = {k: v for k, v in supplier_data.items() if v is not None}
        update_data["updated_at"] = datetime.utcnow()
        
        await supplier.update({"$set": update_data})
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.UPDATE,
            description=f"Proveedor actualizado: {supplier.company_name}",
            user=current_user,
            resource_type="supplier",
            resource_id=supplier_id,
            resource_name=supplier.company_name
        )
        
        return {"message": "Proveedor actualizado exitosamente"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.delete("/{supplier_id}", response_model=dict)
async def delete_supplier(
    supplier_id: str,
    current_user: User = Depends(get_current_user)
):
    """Eliminar un proveedor"""
    try:
        supplier = await Supplier.find_one(Supplier.supplier_id == supplier_id)
        if not supplier:
            raise HTTPException(status_code=404, detail="Proveedor no encontrado")
        
        # Verificar si tiene relaciones activas
        # TODO: Verificar cotizaciones, órdenes de compra, etc.
        
        await supplier.delete()
        
        # Registrar auditoría
        await AuditService.log_action(
            action_type=ActionType.DELETE,
            description=f"Proveedor eliminado: {supplier.company_name}",
            user=current_user,
            resource_type="supplier",
            resource_id=supplier_id,
            resource_name=supplier.company_name
        )
        
        return {"message": "Proveedor eliminado exitosamente"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/{supplier_id}/account-statement")
async def get_supplier_account_statement(
    supplier_id: str,
    start_date: Optional[datetime] = None,
    end_date: Optional[datetime] = None,
    current_user: User = Depends(get_current_user)
):
    """Obtener estado de cuenta de un proveedor"""
    try:
        supplier = await Supplier.find_one(Supplier.supplier_id == supplier_id)
        if not supplier:
            raise HTTPException(status_code=404, detail="Proveedor no encontrado")
        
        # TODO: Implementar lógica para generar estado de cuenta
        # Por ahora retornamos estructura básica
        
        return {
            "supplier_id": supplier_id,
            "supplier_name": supplier.company_name,
            "period_start": start_date,
            "period_end": end_date,
            "total_balance": 0,
            "transactions": [],
            "summary": {
                "total_purchases": 0,
                "total_payments": 0,
                "current_balance": 0,
                "overdue_amount": 0
            }
        }
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")


@router.get("/categories/list")
async def get_supplier_categories(
    current_user: User = Depends(get_current_user)
):
    """Obtener lista de categorías de proveedores"""
    try:
        # Obtener categorías únicas de la base de datos
        categories = await Supplier.distinct("category")
        
        # Categorías predefinidas si no hay datos
        default_categories = [
            "Materiales de Construcción",
            "Equipos y Herramientas",
            "Servicios Profesionales",
            "Suministros de Oficina",
            "Tecnología",
            "Transporte y Logística",
            "Mantenimiento",
            "Seguridad",
            "Alimentación",
            "Limpieza"
        ]
        
        all_categories = list(set(categories + default_categories))
        return sorted([cat for cat in all_categories if cat])
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")
