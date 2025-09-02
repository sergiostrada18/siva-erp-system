"""
Endpoints para el módulo de Logística y Mantenimiento
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query, Request
from typing import Any, List, Optional
from beanie import PydanticObjectId
from datetime import datetime, timedelta

from app.models.logistics_asset import (
    LogisticsAsset, MaintenanceRecord, FuelRecord, TireRecord, LogisticsDocument,
    LogisticsAssetType, LogisticsAssetStatus, MaintenanceType, MaintenanceStatus, Priority,
    InsurancePolicy, InsuranceType, InsuranceStatus
)
from app.models.user import User
from app.schemas.logistics_schemas import (
    LogisticsAssetCreate, LogisticsAssetUpdate, LogisticsAssetResponse,
    MaintenanceRecordCreate, MaintenanceRecordUpdate, MaintenanceRecordResponse,
    FuelRecordCreate, FuelRecordUpdate, FuelRecordResponse,
    TireRecordCreate, TireRecordUpdate, TireRecordResponse,
    LogisticsDocumentCreate, LogisticsDocumentUpdate, LogisticsDocumentResponse,
    LogisticsStats, MaintenanceAlert, FuelEfficiency
)
from app.core.security import get_current_user
from app.services.audit_service import AuditService, ActionType, LogLevel

router = APIRouter()

# Endpoints para LogisticsAsset
@router.get("/assets/", response_model=List[LogisticsAssetResponse])
async def get_logistics_assets(
    skip: int = 0,
    limit: int = 100,
    asset_type: Optional[LogisticsAssetType] = Query(None, description="Filtrar por tipo de activo"),
    status: Optional[LogisticsAssetStatus] = Query(None, description="Filtrar por estado"),
    location: Optional[str] = Query(None, description="Filtrar por ubicación"),
    department: Optional[str] = Query(None, description="Filtrar por departamento"),
    assigned_to: Optional[str] = Query(None, description="Filtrar por empleado asignado"),
    search: Optional[str] = Query(None, description="Buscar por nombre o código"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener activos de logística con filtros avanzados
    """
    query_filters = {}
    
    if asset_type:
        query_filters["asset_type"] = asset_type
    if status:
        query_filters["status"] = status
    if location:
        query_filters["location"] = {"$regex": location, "$options": "i"}
    if department:
        query_filters["department"] = {"$regex": department, "$options": "i"}
    if assigned_to:
        query_filters["assigned_to"] = assigned_to
    
    # Búsqueda por texto
    if search:
        query_filters["$or"] = [
            {"name": {"$regex": search, "$options": "i"}},
            {"asset_code": {"$regex": search, "$options": "i"}},
            {"manufacturer": {"$regex": search, "$options": "i"}},
            {"model": {"$regex": search, "$options": "i"}}
        ]
    
    assets = await LogisticsAsset.find(query_filters).skip(skip).limit(limit).to_list()
    
    # Registrar auditoría
    if request:
        await AuditService.log_action(
            action_type=ActionType.VIEW,
            description=f"Consultó activos de logística con filtros: {query_filters}",
            user=current_user,
            request=request,
            resource_type="logistics_asset"
        )
    
    # Convertir ObjectId a string
    result = []
    for asset in assets:
        asset_dict = asset.model_dump()
        asset_dict["id"] = str(asset.id)  # Convertir ObjectId a string
        result.append(LogisticsAssetResponse(**asset_dict))
    
    return result

@router.post("/assets/", response_model=LogisticsAssetResponse)
async def create_logistics_asset(
    asset: LogisticsAssetCreate,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Crear un nuevo activo de logística
    """
    # Verificar que el código no exista
    existing_asset = await LogisticsAsset.find_one({"asset_code": asset.asset_code})
    if existing_asset:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Ya existe un activo con este código"
        )
    
    # Crear el activo
    asset_dict = asset.model_dump()
    asset_dict["created_by"] = str(current_user.id)
    asset_dict["updated_by"] = str(current_user.id)
    
    db_asset = LogisticsAsset(**asset_dict)
    await db_asset.insert()
    
    # Registrar auditoría
    if request:
        await AuditService.log_action(
            action_type=ActionType.CREATE,
            description=f"Creó activo de logística: {asset.name} ({asset.asset_code})",
            user=current_user,
            request=request,
            resource_type="logistics_asset",
            resource_id=str(db_asset.id)
        )
    
    return LogisticsAssetResponse(**db_asset.model_dump())

@router.get("/assets/{asset_id}", response_model=LogisticsAssetResponse)
async def get_logistics_asset(
    asset_id: str,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener un activo de logística específico
    """
    asset = await LogisticsAsset.get(asset_id)
    if not asset:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Activo no encontrado"
        )
    
    # Registrar auditoría
    if request:
        await AuditService.log_action(
            action_type=ActionType.VIEW,
            description=f"Consultó activo de logística: {asset.name}",
            user=current_user,
            request=request,
            resource_type="logistics_asset",
            resource_id=asset_id
        )
    
    # Convertir ObjectId a string
    asset_dict = asset.model_dump()
    asset_dict["id"] = str(asset.id)
    return LogisticsAssetResponse(**asset_dict)

@router.put("/assets/{asset_id}", response_model=LogisticsAssetResponse)
async def update_logistics_asset(
    asset_id: str,
    asset_update: LogisticsAssetUpdate,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Actualizar un activo de logística
    """
    asset = await LogisticsAsset.get(asset_id)
    if not asset:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Activo no encontrado"
        )
    
    # Actualizar campos
    update_data = asset_update.model_dump(exclude_unset=True)
    update_data["updated_by"] = str(current_user.id)
    update_data["updated_at"] = datetime.utcnow()
    
    await asset.update({"$set": update_data})
    
    # Registrar auditoría
    if request:
        await AuditService.log_action(
            action_type=ActionType.UPDATE,
            description=f"Actualizó activo de logística: {asset.name}",
            user=current_user,
            request=request,
            resource_type="logistics_asset",
            resource_id=asset_id
        )
    
    # Obtener el activo actualizado
    updated_asset = await LogisticsAsset.get(asset_id)
    return LogisticsAssetResponse(**updated_asset.model_dump())

@router.delete("/assets/{asset_id}")
async def delete_logistics_asset(
    asset_id: str,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Eliminar un activo de logística
    """
    asset = await LogisticsAsset.get(asset_id)
    if not asset:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Activo no encontrado"
        )
    
    await asset.delete()
    
    # Registrar auditoría
    if request:
        await AuditService.log_action(
            action_type=ActionType.DELETE,
            description=f"Eliminó activo de logística: {asset.name}",
            user=current_user,
            request=request,
            resource_type="logistics_asset",
            resource_id=asset_id
        )
    
    return {"message": "Activo eliminado exitosamente"}

# Endpoints para MaintenanceRecord
@router.get("/maintenance/", response_model=List[MaintenanceRecordResponse])
async def get_maintenance_records(
    skip: int = 0,
    limit: int = 100,
    asset_id: Optional[str] = Query(None, description="Filtrar por activo"),
    maintenance_type: Optional[MaintenanceType] = Query(None, description="Filtrar por tipo"),
    status: Optional[MaintenanceStatus] = Query(None, description="Filtrar por estado"),
    priority: Optional[Priority] = Query(None, description="Filtrar por prioridad"),
    technician_id: Optional[str] = Query(None, description="Filtrar por técnico"),
    start_date: Optional[datetime] = Query(None, description="Fecha de inicio"),
    end_date: Optional[datetime] = Query(None, description="Fecha de fin"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener registros de mantenimiento
    """
    query_filters = {}
    
    if asset_id:
        query_filters["asset_id"] = asset_id
    if maintenance_type:
        query_filters["maintenance_type"] = maintenance_type
    if status:
        query_filters["status"] = status
    if priority:
        query_filters["priority"] = priority
    if technician_id:
        query_filters["technician_id"] = technician_id
    
    # Filtro por fechas
    if start_date or end_date:
        date_filter = {}
        if start_date:
            date_filter["$gte"] = start_date
        if end_date:
            date_filter["$lte"] = end_date
        query_filters["scheduled_date"] = date_filter
    
    records = await MaintenanceRecord.find(query_filters).skip(skip).limit(limit).to_list()
    
    # Registrar auditoría
    if request:
        await AuditService.log_action(
            action_type=ActionType.VIEW,
            description=f"Consultó registros de mantenimiento con filtros: {query_filters}",
            user=current_user,
            request=request,
            resource_type="maintenance_record"
        )
    
    return [MaintenanceRecordResponse(**record.model_dump()) for record in records]

@router.post("/maintenance/", response_model=MaintenanceRecordResponse)
async def create_maintenance_record(
    record: MaintenanceRecordCreate,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Crear un nuevo registro de mantenimiento
    """
    # Verificar que el activo existe
    asset = await LogisticsAsset.get(record.asset_id)
    if not asset:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El activo especificado no existe"
        )
    
    # Crear el registro
    record_dict = record.model_dump()
    record_dict["created_by"] = str(current_user.id)
    record_dict["updated_by"] = str(current_user.id)
    
    db_record = MaintenanceRecord(**record_dict)
    await db_record.insert()
    
    # Registrar auditoría
    if request:
        await AuditService.log_action(
            action_type=ActionType.CREATE,
            description=f"Creó registro de mantenimiento para activo: {record.asset_code}",
            user=current_user,
            request=request,
            resource_type="maintenance_record",
            resource_id=str(db_record.id)
        )
    
    return MaintenanceRecordResponse(**db_record.model_dump())

@router.put("/maintenance/{record_id}", response_model=MaintenanceRecordResponse)
async def update_maintenance_record(
    record_id: str,
    record_update: MaintenanceRecordUpdate,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Actualizar un registro de mantenimiento
    """
    record = await MaintenanceRecord.get(record_id)
    if not record:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Registro de mantenimiento no encontrado"
        )
    
    # Actualizar campos
    update_data = record_update.model_dump(exclude_unset=True)
    update_data["updated_by"] = str(current_user.id)
    update_data["updated_at"] = datetime.utcnow()
    
    await record.update({"$set": update_data})
    
    # Registrar auditoría
    if request:
        await AuditService.log_action(
            action_type=ActionType.UPDATE,
            description=f"Actualizó registro de mantenimiento: {record.maintenance_id}",
            user=current_user,
            request=request,
            resource_type="maintenance_record",
            resource_id=record_id
        )
    
    # Obtener el registro actualizado
    updated_record = await MaintenanceRecord.get(record_id)
    return MaintenanceRecordResponse(**updated_record.model_dump())

# Endpoints para FuelRecord
@router.get("/fuel/", response_model=List[FuelRecordResponse])
async def get_fuel_records(
    skip: int = 0,
    limit: int = 100,
    asset_id: Optional[str] = Query(None, description="Filtrar por activo"),
    driver_id: Optional[str] = Query(None, description="Filtrar por conductor"),
    start_date: Optional[datetime] = Query(None, description="Fecha de inicio"),
    end_date: Optional[datetime] = Query(None, description="Fecha de fin"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener registros de combustible
    """
    query_filters = {}
    
    if asset_id:
        query_filters["asset_id"] = asset_id
    if driver_id:
        query_filters["driver_id"] = driver_id
    
    # Filtro por fechas
    if start_date or end_date:
        date_filter = {}
        if start_date:
            date_filter["$gte"] = start_date
        if end_date:
            date_filter["$lte"] = end_date
        query_filters["fuel_date"] = date_filter
    
    records = await FuelRecord.find(query_filters).skip(skip).limit(limit).to_list()
    
    # Registrar auditoría
    if request:
        await AuditService.log_action(
            action_type=ActionType.VIEW,
            description=f"Consultó registros de combustible con filtros: {query_filters}",
            user=current_user,
            request=request,
            resource_type="fuel_record"
        )
    
    return [FuelRecordResponse(**record.model_dump()) for record in records]

@router.post("/fuel/", response_model=FuelRecordResponse)
async def create_fuel_record(
    record: FuelRecordCreate,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Crear un nuevo registro de combustible
    """
    # Verificar que el activo existe
    asset = await LogisticsAsset.get(record.asset_id)
    if not asset:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El activo especificado no existe"
        )
    
    # Crear el registro
    record_dict = record.model_dump()
    record_dict["created_by"] = str(current_user.id)
    
    db_record = FuelRecord(**record_dict)
    await db_record.insert()
    
    # Registrar auditoría
    if request:
        await AuditService.log_action(
            action_type=ActionType.CREATE,
            description=f"Creó registro de combustible para activo: {record.asset_code}",
            user=current_user,
            request=request,
            resource_type="fuel_record",
            resource_id=str(db_record.id)
        )
    
    return FuelRecordResponse(**db_record.model_dump())

# Endpoints para estadísticas
@router.get("/stats/", response_model=LogisticsStats)
async def get_logistics_stats(
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener estadísticas del módulo de logística
    """
    # Contar activos por estado
    total_assets = await LogisticsAsset.count()
    active_assets = await LogisticsAsset.find({"status": LogisticsAssetStatus.ACTIVE}).count()
    in_maintenance = await LogisticsAsset.find({"status": LogisticsAssetStatus.IN_MAINTENANCE}).count()
    
    # Mantenimientos vencidos
    today = datetime.utcnow()
    overdue_maintenance = await LogisticsAsset.find({
        "next_maintenance": {"$lt": today},
        "status": {"$ne": LogisticsAssetStatus.DECOMMISSIONED}
    }).count()
    
    # Próximos mantenimientos (próximos 30 días)
    next_month = today + timedelta(days=30)
    upcoming_maintenance = await LogisticsAsset.find({
        "next_maintenance": {"$gte": today, "$lte": next_month}
    }).count()
    
    # Consumo de combustible del mes
    first_day_month = today.replace(day=1, hour=0, minute=0, second=0, microsecond=0)
    fuel_records = await FuelRecord.find({
        "fuel_date": {"$gte": first_day_month}
    }).to_list()
    
    fuel_consumption_month = sum(record.quantity for record in fuel_records)
    
    # Costo de mantenimiento del mes
    maintenance_records = await MaintenanceRecord.find({
        "completed_date": {"$gte": first_day_month}
    }).to_list()
    
    maintenance_cost_month = sum(record.actual_cost or 0 for record in maintenance_records)
    
    # Activos por tipo
    assets_by_type = {}
    for asset_type in LogisticsAssetType:
        count = await LogisticsAsset.find({"asset_type": asset_type}).count()
        assets_by_type[asset_type.value] = count
    
    # Mantenimientos por tipo
    maintenance_by_type = {}
    for maintenance_type in MaintenanceType:
        count = await MaintenanceRecord.find({"maintenance_type": maintenance_type}).count()
        maintenance_by_type[maintenance_type.value] = count
    
    # Registrar auditoría
    if request:
        await AuditService.log_action(
            action_type=ActionType.VIEW,
            description=f"Consultó estadísticas de logística",
            user=current_user,
            request=request,
            resource_type="logistics_stats"
        )
    
    return LogisticsStats(
        total_assets=total_assets,
        active_assets=active_assets,
        in_maintenance=in_maintenance,
        overdue_maintenance=overdue_maintenance,
        upcoming_maintenance=upcoming_maintenance,
        fuel_consumption_month=fuel_consumption_month,
        maintenance_cost_month=maintenance_cost_month,
        assets_by_type=assets_by_type,
        maintenance_by_type=maintenance_by_type
    )

@router.get("/alerts/", response_model=List[MaintenanceAlert])
async def get_maintenance_alerts(
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener alertas de mantenimiento
    """
    alerts = []
    today = datetime.utcnow()
    
    # Mantenimientos vencidos
    overdue_assets = await LogisticsAsset.find({
        "next_maintenance": {"$lt": today},
        "status": {"$ne": LogisticsAssetStatus.DECOMMISSIONED}
    }).to_list()
    
    for asset in overdue_assets:
        days_overdue = (today - asset.next_maintenance).days
        alerts.append(MaintenanceAlert(
            asset_id=str(asset.id),
            asset_code=asset.asset_code,
            asset_name=asset.name,
            alert_type="mantenimiento_vencido",
            message=f"Mantenimiento vencido hace {days_overdue} días",
            priority=Priority.HIGH if days_overdue > 7 else Priority.MEDIUM,
            due_date=asset.next_maintenance,
            days_overdue=days_overdue
        ))
    
    # Próximos mantenimientos
    next_week = today + timedelta(days=7)
    upcoming_assets = await LogisticsAsset.find({
        "next_maintenance": {"$gte": today, "$lte": next_week}
    }).to_list()
    
    for asset in upcoming_assets:
        days_until = (asset.next_maintenance - today).days
        alerts.append(MaintenanceAlert(
            asset_id=str(asset.id),
            asset_code=asset.asset_code,
            asset_name=asset.name,
            alert_type="mantenimiento_proximo",
            message=f"Mantenimiento programado en {days_until} días",
            priority=Priority.MEDIUM if days_until <= 3 else Priority.LOW,
            due_date=asset.next_maintenance
        ))
    
    # Registrar auditoría
    if request:
        await AuditService.log_action(
            action_type=ActionType.VIEW,
            description=f"Consultó alertas de mantenimiento",
            user=current_user,
            request=request,
            resource_type="maintenance_alert"
        )
    
    return alerts

# ========== FUEL REQUEST ENDPOINTS ==========

# Endpoints para solicitudes de combustible
@router.get("/fuel-requests/", response_model=List[dict])
async def get_fuel_requests(
    skip: int = 0,
    limit: int = 100,
    status: Optional[str] = Query(None, description="Filtrar por estado"),
    requested_by: Optional[str] = Query(None, description="Filtrar por solicitante"),
    department: Optional[str] = Query(None, description="Filtrar por departamento"),
    start_date: Optional[datetime] = Query(None, description="Fecha de inicio"),
    end_date: Optional[datetime] = Query(None, description="Fecha de fin"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener solicitudes de combustible con filtros
    """
    try:
        # TODO: Implementar consulta real a la base de datos
        # Por ahora retornamos datos mock
        mock_requests = [
            {
                "id": "req_001",
                "request_number": "FUEL-2024-001",
                "requested_by": str(current_user.id),
                "requested_by_name": current_user.full_name or "Usuario",
                "department": "Logística",
                "status": "pending",
                "request_date": datetime.now().isoformat(),
                "total_quantity": 50.0,
                "total_cost": 1000.0,
                "items": [
                    {
                        "id": "item_001",
                        "asset_id": "asset_001",
                        "asset_name": "Camión Volvo",
                        "asset_code": "VH-001",
                        "operator_id": "emp_001",
                        "operator_name": "Juan Pérez",
                        "quantity": 50.0,
                        "fuel_type": "diesel",
                        "purpose": "Entrega de materiales",
                        "estimated_cost": 1000.0
                    }
                ],
                "notes": "Solicitud urgente para entregas",
                "created_at": datetime.now().isoformat(),
                "updated_at": datetime.now().isoformat()
            }
        ]
        
        # Aplicar filtros
        filtered_requests = mock_requests
        if status:
            filtered_requests = [r for r in filtered_requests if r["status"] == status]
        if requested_by:
            filtered_requests = [r for r in filtered_requests if r["requested_by"] == requested_by]
        if department:
            filtered_requests = [r for r in filtered_requests if r["department"] == department]
        
        # Aplicar paginación
        start_idx = skip
        end_idx = skip + limit
        paginated_requests = filtered_requests[start_idx:end_idx]
        
        # Registrar auditoría
        if request:
            await AuditService.log_action(
                action_type=ActionType.VIEW,
                description=f"Consultó solicitudes de combustible con filtros",
                user=current_user,
                request=request,
                resource_type="fuel_request"
            )
        
        return paginated_requests
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener solicitudes de combustible: {str(e)}"
        )

@router.post("/fuel-requests/", response_model=dict)
async def create_fuel_request(
    request_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Crear una nueva solicitud de combustible
    """
    try:
        # Generar número de solicitud único
        request_number = f"FUEL-{datetime.now().year}-{datetime.now().strftime('%m%d')}-{datetime.now().strftime('%H%M')}"
        
        # Crear solicitud mock
        new_request = {
            "id": f"req_{datetime.now().timestamp()}",
            "request_number": request_number,
            "requested_by": str(current_user.id),
            "requested_by_name": current_user.full_name or "Usuario",
            "department": request_data.get("department", "Logística"),
            "status": "draft",
            "request_date": datetime.now().isoformat(),
            "total_quantity": sum(item.get("quantity", 0) for item in request_data.get("items", [])),
            "total_cost": sum(item.get("estimated_cost", 0) for item in request_data.get("items", [])),
            "items": request_data.get("items", []),
            "notes": request_data.get("notes"),
            "created_at": datetime.now().isoformat(),
            "updated_at": datetime.now().isoformat()
        }
        
        # TODO: Guardar en base de datos real
        
        # Registrar auditoría
        if request:
            await AuditService.log_action(
                action_type=ActionType.CREATE,
                description=f"Creó solicitud de combustible: {request_number}",
                user=current_user,
                request=request,
                resource_type="fuel_request",
                resource_id=new_request["id"]
            )
        
        return new_request
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al crear solicitud de combustible: {str(e)}"
        )

@router.get("/fuel-requests/{request_id}", response_model=dict)
async def get_fuel_request(
    request_id: str,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener una solicitud de combustible específica
    """
    try:
        # TODO: Implementar consulta real a la base de datos
        # Por ahora retornamos datos mock
        mock_request = {
            "id": request_id,
            "request_number": "FUEL-2024-001",
            "requested_by": str(current_user.id),
            "requested_by_name": current_user.full_name or "Usuario",
            "department": "Logística",
            "status": "pending",
            "request_date": datetime.now().isoformat(),
            "total_quantity": 50.0,
            "total_cost": 1000.0,
            "items": [
                {
                    "id": "item_001",
                    "asset_id": "asset_001",
                    "asset_name": "Camión Volvo",
                    "asset_code": "VH-001",
                    "operator_id": "emp_001",
                    "operator_name": "Juan Pérez",
                    "quantity": 50.0,
                    "fuel_type": "diesel",
                    "purpose": "Entrega de materiales",
                    "estimated_cost": 1000.0
                }
            ],
            "notes": "Solicitud urgente para entregas",
            "created_at": datetime.now().isoformat(),
            "updated_at": datetime.now().isoformat()
        }
        
        # Registrar auditoría
        if request:
            await AuditService.log_action(
                action_type=ActionType.VIEW,
                description=f"Consultó solicitud de combustible: {request_id}",
                user=current_user,
                request=request,
                resource_type="fuel_request",
                resource_id=request_id
            )
        
        return mock_request
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener solicitud de combustible: {str(e)}"
        )

@router.put("/fuel-requests/{request_id}", response_model=dict)
async def update_fuel_request(
    request_id: str,
    request_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Actualizar una solicitud de combustible
    """
    try:
        # TODO: Implementar actualización real en la base de datos
        updated_request = {
            "id": request_id,
            "request_number": "FUEL-2024-001",
            "requested_by": str(current_user.id),
            "requested_by_name": current_user.full_name or "Usuario",
            "department": request_data.get("department", "Logística"),
            "status": request_data.get("status", "draft"),
            "request_date": datetime.now().isoformat(),
            "total_quantity": sum(item.get("quantity", 0) for item in request_data.get("items", [])),
            "total_cost": sum(item.get("estimated_cost", 0) for item in request_data.get("items", [])),
            "items": request_data.get("items", []),
            "notes": request_data.get("notes"),
            "updated_at": datetime.now().isoformat()
        }
        
        # Registrar auditoría
        if request:
            await AuditService.log_action(
                action_type=ActionType.UPDATE,
                description=f"Actualizó solicitud de combustible: {request_id}",
                user=current_user,
                request=request,
                resource_type="fuel_request",
                resource_id=request_id
            )
        
        return updated_request
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al actualizar solicitud de combustible: {str(e)}"
        )

@router.post("/fuel-requests/{request_id}/submit", response_model=dict)
async def submit_fuel_request(
    request_id: str,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Enviar solicitud de combustible para aprobación
    """
    try:
        # TODO: Implementar lógica real
        updated_request = {
            "id": request_id,
            "status": "pending",
            "updated_at": datetime.now().isoformat()
        }
        
        # Registrar auditoría
        if request:
            await AuditService.log_action(
                action_type=ActionType.UPDATE,
                description=f"Envió solicitud de combustible para aprobación: {request_id}",
                user=current_user,
                request=request,
                resource_type="fuel_request",
                resource_id=request_id
            )
        
        return {"message": "Solicitud enviada para aprobación", "request": updated_request}
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al enviar solicitud: {str(e)}"
        )

@router.post("/fuel-requests/{request_id}/approve", response_model=dict)
async def approve_fuel_request(
    request_id: str,
    approval_data: dict = {},
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Aprobar solicitud de combustible
    """
    try:
        # TODO: Implementar lógica real de aprobación
        updated_request = {
            "id": request_id,
            "status": "approved",
            "approved_date": datetime.now().isoformat(),
            "approved_by": str(current_user.id),
            "approved_by_name": current_user.full_name or "Usuario",
            "approval_notes": approval_data.get("notes"),
            "updated_at": datetime.now().isoformat()
        }
        
        # Registrar auditoría
        if request:
            await AuditService.log_action(
                action_type=ActionType.UPDATE,
                description=f"Aprobó solicitud de combustible: {request_id}",
                user=current_user,
                request=request,
                resource_type="fuel_request",
                resource_id=request_id
            )
        
        return {"message": "Solicitud aprobada exitosamente", "request": updated_request}
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al aprobar solicitud: {str(e)}"
        )

@router.post("/fuel-requests/{request_id}/reject", response_model=dict)
async def reject_fuel_request(
    request_id: str,
    rejection_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Rechazar solicitud de combustible
    """
    try:
        # TODO: Implementar lógica real de rechazo
        updated_request = {
            "id": request_id,
            "status": "rejected",
            "rejected_date": datetime.now().isoformat(),
            "rejected_by": str(current_user.id),
            "rejected_by_name": current_user.full_name or "Usuario",
            "rejection_reason": rejection_data.get("reason", "No especificado"),
            "updated_at": datetime.now().isoformat()
        }
        
        # Registrar auditoría
        if request:
            await AuditService.log_action(
                action_type=ActionType.UPDATE,
                description=f"Rechazó solicitud de combustible: {request_id}",
                user=current_user,
                request=request,
                resource_type="fuel_request",
                resource_id=request_id
            )
        
        return {"message": "Solicitud rechazada", "request": updated_request}
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al rechazar solicitud: {str(e)}"
        )

@router.post("/fuel-requests/{request_id}/deliver", response_model=dict)
async def deliver_fuel_request(
    request_id: str,
    delivery_data: dict = {},
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Marcar solicitud de combustible como entregada
    """
    try:
        # TODO: Implementar lógica real de entrega
        updated_request = {
            "id": request_id,
            "status": "delivered",
            "delivered_date": datetime.now().isoformat(),
            "delivered_by": str(current_user.id),
            "delivery_notes": delivery_data.get("notes"),
            "updated_at": datetime.now().isoformat()
        }
        
        # Registrar auditoría
        if request:
            await AuditService.log_action(
                action_type=ActionType.UPDATE,
                description=f"Marcó como entregada solicitud de combustible: {request_id}",
                user=current_user,
                request=request,
                resource_type="fuel_request",
                resource_id=request_id
            )
        
        return {"message": "Solicitud marcada como entregada", "request": updated_request}
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al marcar como entregada: {str(e)}"
        )

# =========================================================================
# ENDPOINTS PARA SEGUROS
# ============================================================================

@router.get("/insurance/", response_model=List[dict])
async def get_insurance_policies(
    skip: int = 0,
    limit: int = 100,
    status: Optional[str] = Query(None, description="Filtrar por estado"),
    insurance_type: Optional[str] = Query(None, description="Filtrar por tipo"),
    request: Request = None
) -> Any:
    """
    Obtener pólizas de seguro (temporalmente sin autenticación para pruebas)
    """
    try:
        query_filters = {}
        
        if status:
            query_filters["status"] = status
        if insurance_type:
            query_filters["insurance_type"] = insurance_type
        
        policies = await InsurancePolicy.find(query_filters).skip(skip).limit(limit).to_list()
        
        # Convertir a dict para response
        result = []
        for policy in policies:
            policy_dict = policy.model_dump()
            policy_dict["id"] = str(policy.id)
            
            # Calcular días hasta vencimiento
            if policy.end_date:
                days_to_expiry = (policy.end_date - datetime.now()).days
                policy_dict["days_to_expiry"] = days_to_expiry
                policy_dict["is_expiring_soon"] = days_to_expiry <= 30
            
            result.append(policy_dict)
        
        # Registrar auditoría (comentado por ahora)
        # if request:
        #     await AuditService.log_action(
        #         action_type=ActionType.VIEW,
        #         description=f"Consultó pólizas de seguro",
        #         user=current_user,
        #         request=request,
        #         resource_type="insurance_policy"
        #     )
        
        return result
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener pólizas de seguro: {str(e)}"
        )

@router.get("/insurance/stats", response_model=dict)
async def get_insurance_stats(
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener estadísticas de seguros
    """
    try:
        # Estadísticas básicas
        total_policies = await InsurancePolicy.count()
        active_policies = await InsurancePolicy.find(InsurancePolicy.status == "activa").count()
        expired_policies = await InsurancePolicy.find(InsurancePolicy.status == "vencida").count()
        
        # Pólizas por vencer (próximos 30 días)
        expiring_soon_date = datetime.now() + timedelta(days=30)
        expiring_soon = await InsurancePolicy.find({
            "end_date": {"$lte": expiring_soon_date},
            "status": "activa"
        }).count()
        
        # Costo total de primas
        all_policies = await InsurancePolicy.find().to_list()
        total_premiums = sum(policy.premium_amount for policy in all_policies if policy.premium_amount)
        total_coverage = sum(policy.coverage_amount for policy in all_policies if policy.coverage_amount)
        
        stats = {
            "total_policies": total_policies,
            "active_policies": active_policies,
            "expired_policies": expired_policies,
            "expiring_soon": expiring_soon,
            "total_premiums": round(total_premiums, 2),
            "total_coverage": round(total_coverage, 2)
        }
        
        return stats
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener estadísticas de seguros: {str(e)}"
        )

@router.post("/insurance/", response_model=dict)
async def create_insurance_policy(
    policy_data: dict,
    request: Request = None
) -> Any:
    """
    Crear nueva póliza de seguro
    """
    try:
        # Validar datos básicos
        required_fields = ['policy_number', 'policy_name', 'insurance_company', 'insurance_type', 'start_date', 'end_date', 'premium_amount', 'coverage_amount']
        
        for field in required_fields:
            if field not in policy_data or not policy_data[field]:
                raise HTTPException(
                    status_code=status.HTTP_400_BAD_REQUEST,
                    detail=f"Campo requerido faltante: {field}"
                )
        
        # Verificar que no exista una póliza con el mismo número
        existing_policy = await InsurancePolicy.find_one(InsurancePolicy.policy_number == policy_data['policy_number'])
        if existing_policy:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Ya existe una póliza con el número {policy_data['policy_number']}"
            )
        
        # Crear nueva póliza
        new_policy = InsurancePolicy(
            policy_number=policy_data['policy_number'],
            policy_name=policy_data['policy_name'],
            insurance_company=policy_data['insurance_company'],
            insurance_type=policy_data['insurance_type'],
            status=policy_data.get('status', 'activa'),
            asset_id=policy_data.get('asset_id'),
            asset_code=policy_data.get('asset_code'),
            asset_name=policy_data.get('asset_name'),
            start_date=datetime.fromisoformat(policy_data['start_date'].replace('Z', '+00:00')),
            end_date=datetime.fromisoformat(policy_data['end_date'].replace('Z', '+00:00')),
            premium_amount=float(policy_data['premium_amount']),
            coverage_amount=float(policy_data['coverage_amount']),
            deductible=float(policy_data.get('deductible', 0)),
            coverages=policy_data.get('coverages', []),
            agent_name=policy_data.get('agent_name'),
            agent_phone=policy_data.get('agent_phone'),
            agent_email=policy_data.get('agent_email'),
            notes=policy_data.get('notes')
        )
        
        # Guardar en base de datos
        await new_policy.insert()
        
        # Convertir a dict para response
        policy_dict = new_policy.model_dump()
        policy_dict["id"] = str(new_policy.id)
        
        return {
            "message": "Póliza de seguro creada exitosamente",
            "policy": policy_dict
        }
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al crear póliza de seguro: {str(e)}"
        )

# =========================================================================
# ENDPOINTS PARA MANTENIMIENTO
# ============================================================================

@router.get("/maintenance/", response_model=List[dict])
async def get_maintenance_records(
    skip: int = 0,
    limit: int = 100,
    asset_code: Optional[str] = Query(None, description="Filtrar por código de activo"),
    status: Optional[str] = Query(None, description="Filtrar por estado"),
    maintenance_type: Optional[str] = Query(None, description="Filtrar por tipo"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener registros de mantenimiento
    """
    try:
        query_filters = {}
        
        if asset_code:
            query_filters["asset_code"] = asset_code
        if status:
            query_filters["status"] = status
        if maintenance_type:
            query_filters["maintenance_type"] = maintenance_type
        
        maintenance_records = await MaintenanceRecord.find(query_filters).skip(skip).limit(limit).to_list()
        
        # Convertir a dict y enriquecer con información del activo
        result = []
        for record in maintenance_records:
            record_dict = record.model_dump()
            record_dict["id"] = str(record.id)
            
            # Obtener información del activo
            asset = await LogisticsAsset.find_one(LogisticsAsset.asset_code == record.asset_code)
            if asset:
                record_dict["asset_name"] = asset.name
                record_dict["asset_type"] = asset.asset_type
                record_dict["asset_location"] = asset.location
            
            result.append(record_dict)
        
        # Registrar auditoría
        if request:
            await AuditService.log_action(
                action_type=ActionType.VIEW,
                description=f"Consultó registros de mantenimiento",
                user=current_user,
                request=request,
                resource_type="maintenance_record"
            )
        
        return result
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener registros de mantenimiento: {str(e)}"
        )

@router.get("/maintenance/stats", response_model=dict)
async def get_maintenance_stats(
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener estadísticas de mantenimiento
    """
    try:
        # Estadísticas básicas
        total_records = await MaintenanceRecord.count()
        completed_records = await MaintenanceRecord.find(MaintenanceRecord.status == "completado").count()
        scheduled_records = await MaintenanceRecord.find(MaintenanceRecord.status == "programado").count()
        in_progress_records = await MaintenanceRecord.find(MaintenanceRecord.status == "en_progreso").count()
        
        # Mantenimientos vencidos (próximos 7 días)
        upcoming_date = datetime.now() + timedelta(days=7)
        upcoming_maintenance = await MaintenanceRecord.find({
            "next_maintenance_date": {"$lte": upcoming_date},
            "status": "completado"
        }).count()
        
        # Costo total
        all_records = await MaintenanceRecord.find().to_list()
        total_cost = sum(record.actual_cost for record in all_records if record.actual_cost)
        estimated_cost = sum(record.estimated_cost for record in all_records if record.estimated_cost)
        
        stats = {
            "total_records": total_records,
            "completed_records": completed_records,
            "scheduled_records": scheduled_records,
            "in_progress_records": in_progress_records,
            "upcoming_maintenance": upcoming_maintenance,
            "total_cost": round(total_cost, 2),
            "estimated_cost": round(estimated_cost, 2)
        }
        
        return stats
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener estadísticas de mantenimiento: {str(e)}"
        )

# =========================================================================
# ENDPOINTS MEJORADOS PARA ACTIVOS
# ============================================================================

@router.get("/assets/stats", response_model=dict)
async def get_assets_stats(
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener estadísticas de activos de logística
    """
    try:
        # Estadísticas básicas
        total_assets = await LogisticsAsset.count()
        active_assets = await LogisticsAsset.find(LogisticsAsset.status == "activo").count()
        maintenance_assets = await LogisticsAsset.find(LogisticsAsset.status == "en_mantenimiento").count()
        damaged_assets = await LogisticsAsset.find(LogisticsAsset.status == "dañado").count()
        
        # Activos por tipo
        vehicles = await LogisticsAsset.find(LogisticsAsset.asset_type == "vehiculo").count()
        vessels = await LogisticsAsset.find(LogisticsAsset.asset_type == "embarcacion").count()
        equipment = await LogisticsAsset.find({
            "asset_type": {"$in": ["generador", "compresor", "grua", "montacargas"]}
        }).count()
        
        # Valor total de activos
        all_assets = await LogisticsAsset.find().to_list()
        total_value = sum(asset.purchase_price for asset in all_assets if asset.purchase_price)
        
        stats = {
            "total_assets": total_assets,
            "active_assets": active_assets,
            "maintenance_assets": maintenance_assets,
            "damaged_assets": damaged_assets,
            "vehicles": vehicles,
            "vessels": vessels,
            "equipment": equipment,
            "total_value": round(total_value, 2)
        }
        
        return stats
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener estadísticas de activos: {str(e)}"
        )

@router.get("/dashboard/overview", response_model=dict)
async def get_logistics_overview(
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener resumen general del módulo de logística
    """
    try:
        # Obtener todas las estadísticas
        assets_stats = await get_assets_stats(current_user, request)
        insurance_stats = await get_insurance_stats(current_user, request)
        maintenance_stats = await get_maintenance_stats(current_user, request)
        
        # Alertas y notificaciones
        alerts = []
        
        # Alertas de seguros por vencer
        if insurance_stats["expiring_soon"] > 0:
            alerts.append({
                "type": "warning",
                "title": "Pólizas por vencer",
                "message": f"{insurance_stats['expiring_soon']} pólizas vencen en los próximos 30 días",
                "action_url": "/logistics/insurance"
            })
        
        # Alertas de mantenimiento próximo
        if maintenance_stats["upcoming_maintenance"] > 0:
            alerts.append({
                "type": "info",
                "title": "Mantenimiento próximo",
                "message": f"{maintenance_stats['upcoming_maintenance']} activos requieren mantenimiento en 7 días",
                "action_url": "/logistics/maintenance"
            })
        
        # Alertas de activos en mantenimiento
        if assets_stats["maintenance_assets"] > 0:
            alerts.append({
                "type": "warning",
                "title": "Activos en mantenimiento",
                "message": f"{assets_stats['maintenance_assets']} activos actualmente en mantenimiento",
                "action_url": "/logistics/assets"
            })
        
        overview = {
            "summary": {
                "total_assets": assets_stats["total_assets"],
                "active_policies": insurance_stats["active_policies"],
                "maintenance_records": maintenance_stats["total_records"],
                "total_value": assets_stats["total_value"]
            },
            "assets": assets_stats,
            "insurance": insurance_stats,
            "maintenance": maintenance_stats,
            "alerts": alerts,
            "last_updated": datetime.now().isoformat()
        }
        
        return overview
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener resumen de logística: {str(e)}"
        )


