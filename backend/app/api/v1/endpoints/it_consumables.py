"""
Endpoints para gestión de consumibles de TI
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query, Request
from typing import Any, List, Optional
from beanie import PydanticObjectId
from datetime import datetime

from app.models.it_consumable import ITConsumable, ConsumableTransaction, StockMovement, ConsumableCategory, ConsumableStatus, MovementType
from app.models.user import User
from app.core.security import get_current_user
from app.services.audit_service import AuditService, ActionType, LogLevel
from app.schemas.it_schemas import (
    ITConsumableCreate, ITConsumableUpdate, ITConsumableResponse,
    StockMovementCreate, StockMovementResponse
)

router = APIRouter()

@router.get("/", response_model=List[dict])
async def get_consumables(
    skip: int = 0,
    limit: int = 100,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Obtener consumibles de TI (versión simplificada)
    """
    try:
        consumables = await ITConsumable.find({}).skip(skip).limit(limit).to_list()
        
        # Convertir a diccionario simple
        result = []
        for consumable in consumables:
            result.append({
                "id": str(consumable.id),
                "item_code": consumable.item_code,
                "name": consumable.name,
                "category": consumable.category.value if consumable.category else None,
                "status": consumable.status.value if consumable.status else None,
                "current_stock": consumable.current_stock,
                "minimum_stock": consumable.minimum_stock,
                "reorder_point": consumable.reorder_point,
                "manufacturer": consumable.manufacturer,
                "model": consumable.model,
                "description": consumable.description,
                "unit_cost": consumable.unit_cost,
                "supplier": consumable.supplier,
                "storage_location": consumable.storage_location,
                "bin_location": consumable.bin_location
            })
        
        return result
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener consumibles: {str(e)}"
        )

@router.post("/", response_model=dict)
async def create_consumable(
    consumable: ITConsumableCreate,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Crear nuevo consumible de TI
    """
    try:
        # Generar código único
        item_code = f"CONS-{datetime.now().strftime('%Y%m%d%H%M%S')}"
        
        # Verificar si ya existe
        existing = await ITConsumable.find_one({"item_code": item_code})
        if existing:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Código de consumible ya existe"
            )
        
        # Determinar estado inicial
        initial_status = ConsumableStatus.IN_STOCK
        if consumable.current_stock == 0:
            initial_status = ConsumableStatus.OUT_OF_STOCK
        elif consumable.current_stock <= consumable.minimum_stock:
            initial_status = ConsumableStatus.LOW_STOCK
        
        # Crear consumible
        new_consumable = ITConsumable(
            item_code=item_code,
            name=consumable.name,
            category=consumable.category,
            status=initial_status,
            current_stock=consumable.current_stock,
            minimum_stock=consumable.minimum_stock,
            maximum_stock=consumable.maximum_stock,
            reorder_point=consumable.reorder_point,
            manufacturer=consumable.brand or "",
            model=consumable.model,
            part_number=consumable.part_number,
            unit_cost=consumable.unit_price,
            supplier=consumable.supplier,
            compatible_assets=consumable.compatible_assets or [],
            storage_location=consumable.storage_location or "Almacén principal",
            created_by=current_user.username
        )
        
        await new_consumable.save()
        
        # Registrar movimiento inicial si hay stock
        if consumable.current_stock > 0:
            initial_movement = StockMovement(
                consumable_id=str(new_consumable.id),
                movement_type=MovementType.ENTRY,
                quantity=consumable.current_stock,
                previous_stock=0,
                new_stock=consumable.current_stock,
                reason="Stock inicial",
                created_by=current_user.username
            )
            await initial_movement.save()
        
        # Auditoría
        if request:
            await AuditService.log(
                user_id=current_user.username,
                action=ActionType.CREATE,
                resource_type="consumable",
                resource_id=str(new_consumable.id),
                details=f"Created consumable: {consumable.name}",
                ip_address=request.client.host if request.client else None,
                user_agent=request.headers.get("user-agent"),
                level=LogLevel.INFO
            )
        
        result = new_consumable.dict()
        result["id"] = str(new_consumable.id)
        return result
    
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al crear consumible: {str(e)}"
        )

@router.get("/{consumable_id}", response_model=dict)
async def get_consumable(
    consumable_id: str,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener consumible específico
    """
    try:
        consumable = await ITConsumable.get(PydanticObjectId(consumable_id))
        if not consumable:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Consumible no encontrado"
            )
        
        result = consumable.dict()
        result["id"] = str(consumable.id)
        
        # Calcular estado del stock
        if consumable.current_stock == 0:
            result["stock_status"] = "out_of_stock"
        elif consumable.current_stock <= consumable.minimum_stock:
            result["stock_status"] = "low"
        elif consumable.current_stock <= consumable.reorder_point:
            result["stock_status"] = "critical"
        else:
            result["stock_status"] = "ok"
        
        # Auditoría
        if request:
            await AuditService.log(
                user_id=current_user.username,
                action=ActionType.READ,
                resource_type="consumable",
                resource_id=consumable_id,
                details=f"Retrieved consumable: {consumable.name}",
                ip_address=request.client.host if request.client else None,
                user_agent=request.headers.get("user-agent"),
                level=LogLevel.INFO
            )
        
        return result
    
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener consumible: {str(e)}"
        )

@router.put("/{consumable_id}", response_model=dict)
async def update_consumable(
    consumable_id: str,
    consumable_update: ITConsumableUpdate,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Actualizar consumible existente
    """
    try:
        consumable = await ITConsumable.get(PydanticObjectId(consumable_id))
        if not consumable:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Consumible no encontrado"
            )
        
        # Actualizar campos
        update_data = consumable_update.dict(exclude_unset=True)
        
        # Actualizar estado si se cambió el stock
        if "current_stock" in update_data:
            new_stock = update_data["current_stock"]
            if new_stock == 0:
                update_data["status"] = ConsumableStatus.OUT_OF_STOCK
            elif new_stock <= consumable.minimum_stock:
                update_data["status"] = ConsumableStatus.LOW_STOCK
            else:
                update_data["status"] = ConsumableStatus.IN_STOCK
        
        update_data["updated_at"] = datetime.utcnow()
        
        for field, value in update_data.items():
            setattr(consumable, field, value)
        
        await consumable.save()
        
        # Auditoría
        if request:
            await AuditService.log(
                user_id=current_user.username,
                action=ActionType.UPDATE,
                resource_type="consumable",
                resource_id=consumable_id,
                details=f"Updated consumable: {consumable.name}",
                ip_address=request.client.host if request.client else None,
                user_agent=request.headers.get("user-agent"),
                level=LogLevel.INFO
            )
        
        result = consumable.dict()
        result["id"] = str(consumable.id)
        return result
    
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al actualizar consumible: {str(e)}"
        )

@router.delete("/{consumable_id}")
async def delete_consumable(
    consumable_id: str,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Eliminar consumible
    """
    try:
        consumable = await ITConsumable.get(PydanticObjectId(consumable_id))
        if not consumable:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Consumible no encontrado"
            )
        
        # Verificar si tiene stock
        if consumable.current_stock > 0:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="No se puede eliminar un consumible con stock disponible"
            )
        
        await consumable.delete()
        
        # Auditoría
        if request:
            await AuditService.log(
                user_id=current_user.username,
                action=ActionType.DELETE,
                resource_type="consumable",
                resource_id=consumable_id,
                details=f"Deleted consumable: {consumable.name}",
                ip_address=request.client.host if request.client else None,
                user_agent=request.headers.get("user-agent"),
                level=LogLevel.WARNING
            )
        
        return {"message": "Consumible eliminado exitosamente"}
    
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al eliminar consumible: {str(e)}"
        )

@router.post("/{consumable_id}/movement", response_model=dict)
async def create_stock_movement(
    consumable_id: str,
    movement: StockMovementCreate,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Registrar movimiento de stock
    """
    try:
        consumable = await ITConsumable.get(PydanticObjectId(consumable_id))
        if not consumable:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Consumible no encontrado"
            )
        
        # Validar movimiento
        previous_stock = consumable.current_stock
        
        if movement.movement_type == MovementType.EXIT and abs(movement.quantity) > previous_stock:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Stock insuficiente para el movimiento de salida"
            )
        
        # Calcular nuevo stock
        if movement.movement_type == MovementType.ENTRY:
            new_stock = previous_stock + abs(movement.quantity)
        elif movement.movement_type == MovementType.EXIT:
            new_stock = previous_stock - abs(movement.quantity)
        else:  # ADJUSTMENT
            new_stock = abs(movement.quantity)
        
        # Crear movimiento
        stock_movement = StockMovement(
            consumable_id=consumable_id,
            movement_type=movement.movement_type,
            quantity=movement.quantity,
            previous_stock=previous_stock,
            new_stock=new_stock,
            reason=movement.reason,
            reference_document=movement.reference_document,
            cost_per_unit=movement.cost_per_unit,
            created_by=current_user.username
        )
        
        await stock_movement.save()
        
        # Actualizar stock del consumible
        consumable.current_stock = new_stock
        
        # Actualizar estado
        if new_stock == 0:
            consumable.status = ConsumableStatus.OUT_OF_STOCK
        elif new_stock <= consumable.minimum_stock:
            consumable.status = ConsumableStatus.LOW_STOCK
        else:
            consumable.status = ConsumableStatus.IN_STOCK
        
        consumable.updated_at = datetime.utcnow()
        await consumable.save()
        
        # Auditoría
        if request:
            await AuditService.log(
                user_id=current_user.username,
                action=ActionType.UPDATE,
                resource_type="consumable_stock",
                resource_id=consumable_id,
                details=f"Stock movement: {movement.movement_type} {movement.quantity} units",
                ip_address=request.client.host if request.client else None,
                user_agent=request.headers.get("user-agent"),
                level=LogLevel.INFO
            )
        
        result = stock_movement.dict()
        result["id"] = str(stock_movement.id)
        return result
    
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al registrar movimiento: {str(e)}"
        )

@router.get("/{consumable_id}/movements", response_model=List[dict])
async def get_stock_movements(
    consumable_id: str,
    skip: int = 0,
    limit: int = 50,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Obtener movimientos de stock para un consumible
    """
    try:
        movements = await StockMovement.find(
            {"consumable_id": consumable_id}
        ).sort([("created_at", -1)]).skip(skip).limit(limit).to_list()
        
        result = []
        for movement in movements:
            movement_dict = movement.dict()
            movement_dict["id"] = str(movement.id)
            result.append(movement_dict)
        
        return result
    
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener movimientos: {str(e)}"
        )

@router.get("/low-stock", response_model=List[dict])
async def get_low_stock_consumables(
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Obtener consumibles con stock bajo
    """
    try:
        consumables = await ITConsumable.find(
            {"$expr": {"$lte": ["$current_stock", "$minimum_stock"]}}
        ).to_list()
        
        result = []
        for consumable in consumables:
            consumable_dict = consumable.dict()
            consumable_dict["id"] = str(consumable.id)
            consumable_dict["stock_status"] = "low"
            result.append(consumable_dict)
        
        return result
    
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener consumibles con stock bajo: {str(e)}"
        )

@router.get("/categories", response_model=List[str])
async def get_consumable_categories(
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Obtener lista de categorías de consumibles
    """
    return [category.value for category in ConsumableCategory]

@router.get("/stats", response_model=dict)
async def get_consumables_stats(
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Obtener estadísticas de consumibles
    """
    try:
        total_consumables = await ITConsumable.count()
        low_stock = await ITConsumable.count({"$expr": {"$lte": ["$current_stock", "$minimum_stock"]}})
        out_of_stock = await ITConsumable.count({"current_stock": 0})
        
        # Estadísticas por categoría
        categories = {}
        for category in ConsumableCategory:
            count = await ITConsumable.count({"category": category})
            categories[category.value] = count
        
        return {
            "total_consumables": total_consumables,
            "low_stock_count": low_stock,
            "out_of_stock_count": out_of_stock,
            "categories": categories
        }
    
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener estadísticas: {str(e)}"
        )
