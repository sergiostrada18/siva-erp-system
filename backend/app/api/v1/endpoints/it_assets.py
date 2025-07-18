"""
Endpoints para gestión de activos de TI
"""
from fastapi import APIRouter, Depends, HTTPException, status, Query, Request
from typing import Any, List, Optional
from beanie import PydanticObjectId
from datetime import datetime

from app.models.it_asset import ITAsset, AssetType, AssetStatus
from app.models.user import User
from app.core.security import get_current_user
from app.services.audit_service import AuditService, ActionType, LogLevel

router = APIRouter()

@router.get("/", response_model=List[dict])
async def get_it_assets(
    skip: int = 0,
    limit: int = 100,
    asset_type: Optional[AssetType] = Query(None, description="Filtrar por tipo de activo"),
    status: Optional[AssetStatus] = Query(None, description="Filtrar por estado"),
    location: Optional[str] = Query(None, description="Filtrar por ubicación"),
    assigned_to: Optional[str] = Query(None, description="Filtrar por empleado asignado"),
    search: Optional[str] = Query(None, description="Buscar por nombre o código"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener activos de TI con filtros avanzados
    """
    query_filters = {}
    
    if asset_type:
        query_filters["asset_type"] = asset_type
    if status:
        query_filters["status"] = status
    if location:
        query_filters["location"] = {"$regex": location, "$options": "i"}
    if assigned_to:
        query_filters["assigned_to_employee_id"] = assigned_to
    
    # Búsqueda por texto
    if search:
        query_filters["$or"] = [
            {"name": {"$regex": search, "$options": "i"}},
            {"asset_code": {"$regex": search, "$options": "i"}},
            {"brand": {"$regex": search, "$options": "i"}},
            {"model": {"$regex": search, "$options": "i"}},
            {"serial_number": {"$regex": search, "$options": "i"}}
        ]
    
    assets = await ITAsset.find(query_filters).skip(skip).limit(limit).to_list()
    
    # Convertir a dict para respuesta
    assets_data = []
    for asset in assets:
        asset_dict = asset.dict()
        asset_dict["id"] = str(asset_dict.get("id", ""))
        
        # Enriquecer con información del empleado si está asignado
        if asset.assigned_to_employee_id:
            from app.models.employee import Employee
            employee = await Employee.find_one(Employee.employee_id == asset.assigned_to_employee_id)
            if employee:
                asset_dict["assigned_employee"] = {
                    "name": employee.full_name,
                    "department": employee.department,
                    "position": employee.position
                }
                asset_dict["assigned_to_employee_name"] = employee.full_name
        
        assets_data.append(asset_dict)
    
    # Log de auditoría
    await AuditService.log_action(
        action_type=ActionType.ASSET_VIEW,
        description='Consulta de activos de TI',
        user=current_user,
        request=request,
        resource_type='it_asset',
        resource_id='multiple',
        resource_name='Consulta de activos de TI',
        metadata={"filters": query_filters},
        level=LogLevel.INFO,
        success=True
    )
    
    return assets_data

@router.post("/", response_model=dict)
async def create_it_asset(
    asset_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Crear nuevo activo de TI
    """
    try:
        # Verificar que el código no exista
        existing = await ITAsset.find_one({"asset_code": asset_data.get("asset_code")})
        if existing:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="El código de activo ya existe"
            )
        
        # Agregar información de auditoría
        asset_data["created_by"] = current_user.email
        asset_data["created_at"] = datetime.utcnow()
        asset_data["updated_at"] = datetime.utcnow()
        
        # Crear el activo
        asset = ITAsset(**asset_data)
        await asset.insert()
        
        result = asset.dict()
        result["id"] = str(result.get("id", ""))
        
        # Log de auditoría
        await AuditService.log_action(
            action_type=ActionType.ASSET_CREATE,
            description=f'Creación de activo de TI: {asset.name}',
            user=current_user,
            request=request,
            resource_type='it_asset',
            resource_id=asset.asset_code,
            resource_name=asset.name,
            new_values=asset.dict(),
            level=LogLevel.INFO,
            success=True
        )
        
        return result
    except Exception as e:
        await AuditService.log_action(
            action_type=ActionType.ASSET_CREATE,
            description=f'Error al crear activo de TI',
            user=current_user,
            request=request,
            resource_type='it_asset',
            level=LogLevel.ERROR,
            success=False,
            error_message=str(e)
        )
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Error al crear activo: {str(e)}"
        )

@router.get("/search", response_model=List[dict])
async def search_it_assets(
    query: str = Query(..., description="Término de búsqueda"),
    limit: int = Query(20, description="Límite de resultados"),
    asset_type: Optional[AssetType] = Query(None, description="Filtrar por tipo de activo"),
    status: Optional[AssetStatus] = Query(None, description="Filtrar por estado"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Búsqueda avanzada de activos de TI
    """
    search_filters = {
        "$or": [
            {"name": {"$regex": query, "$options": "i"}},
            {"asset_code": {"$regex": query, "$options": "i"}},
            {"brand": {"$regex": query, "$options": "i"}},
            {"model": {"$regex": query, "$options": "i"}},
            {"serial_number": {"$regex": query, "$options": "i"}},
            {"description": {"$regex": query, "$options": "i"}}
        ]
    }
    
    if asset_type:
        search_filters["asset_type"] = asset_type
    if status:
        search_filters["status"] = status
    
    assets = await ITAsset.find(search_filters).limit(limit).to_list()
    
    # Convertir a dict para respuesta
    assets_data = []
    for asset in assets:
        asset_dict = asset.dict()
        asset_dict["id"] = str(asset_dict.get("id", ""))
        
        # Enriquecer con información del empleado si está asignado
        if asset.assigned_to_employee_id:
            from app.models.employee import Employee
            employee = await Employee.find_one(Employee.employee_id == asset.assigned_to_employee_id)
            if employee:
                asset_dict["assigned_employee"] = {
                    "name": employee.full_name,
                    "department": employee.department,
                    "position": employee.position
                }
        
        assets_data.append(asset_dict)
    
    return assets_data

@router.get("/{asset_id}", response_model=dict)
async def get_it_asset(
    asset_id: PydanticObjectId,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener activo de TI por ID
    """
    asset = await ITAsset.get(asset_id)
    if not asset:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Activo no encontrado"
        )
    
    result = asset.dict()
    result["id"] = str(result.get("id", ""))
    
    # Log de auditoría
    await AuditService.log_action(
        action_type=ActionType.ASSET_VIEW,
        description=f'Consulta de activo de TI: {asset.name}',
        user=current_user,
        request=request,
        resource_type='it_asset',
        resource_id=asset.asset_code,
        resource_name=asset.name,
        level=LogLevel.INFO,
        success=True
    )
    
    return result

@router.put("/{asset_id}", response_model=dict)
async def update_it_asset(
    asset_id: PydanticObjectId,
    asset_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Actualizar activo de TI
    """
    asset = await ITAsset.get(asset_id)
    if not asset:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Activo no encontrado"
        )
    
    # Guardar valores anteriores para auditoría
    old_values = asset.dict()
    
    # Actualizar campos
    asset_data["updated_at"] = datetime.utcnow()
    for field, value in asset_data.items():
        if hasattr(asset, field):
            setattr(asset, field, value)
    
    await asset.save()
    
    result = asset.dict()
    result["id"] = str(result.get("id", ""))
    
    # Log de auditoría
    await AuditService.log_action(
        action_type=ActionType.ASSET_UPDATE,
        description=f'Actualización de activo de TI: {asset.name}',
        user=current_user,
        request=request,
        resource_type='it_asset',
        resource_id=asset.asset_code,
        resource_name=asset.name,
        old_values=old_values,
        new_values=asset.dict(),
        level=LogLevel.INFO,
        success=True
    )
    
    return result

@router.delete("/{asset_id}")
async def delete_it_asset(
    asset_id: PydanticObjectId,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Eliminar activo de TI (marcar como retirado)
    """
    asset = await ITAsset.get(asset_id)
    if not asset:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Activo no encontrado"
        )
    
    # En lugar de eliminar, marcamos como retirado
    old_status = asset.status
    asset.status = AssetStatus.RETIRED
    asset.updated_at = datetime.utcnow()
    await asset.save()
    
    # Log de auditoría
    await AuditService.log_action(
        action_type=ActionType.ASSET_DELETE,
        description=f'Retiro de activo de TI: {asset.name}',
        user=current_user,
        request=request,
        resource_type='it_asset',
        resource_id=asset.asset_code,
        resource_name=asset.name,
        old_values={"status": old_status},
        new_values={"status": asset.status},
        level=LogLevel.INFO,
        success=True
    )
    
    return {"message": "Activo marcado como retirado"}

@router.get("/cameras/ping-status")
async def get_cameras_ping_status(
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener estado de ping de todas las cámaras IP
    """
    cameras = await ITAsset.find(
        ITAsset.asset_type == AssetType.CAMERA,
        ITAsset.status == AssetStatus.ACTIVE
    ).to_list()
    
    ping_status = []
    for camera in cameras:
        if camera.camera_specs and camera.camera_specs.camera_type == "IP":
            ping_status.append({
                "asset_code": camera.asset_code,
                "name": camera.name,
                "ip_address": camera.camera_specs.ip_address,
                "last_ping": camera.camera_specs.last_ping,
                "ping_status": camera.camera_specs.ping_status,
                "location": camera.location
            })
    
    return {"cameras": ping_status}

@router.get("/dashboard/summary")
async def get_it_dashboard_summary(
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener resumen para el dashboard de TI
    """
    # Contar activos por tipo
    assets_by_type = {}
    for asset_type in AssetType:
        count = await ITAsset.count(ITAsset.asset_type == asset_type)
        assets_by_type[asset_type.value] = count
    
    # Contar activos por estado
    assets_by_status = {}
    for asset_status in AssetStatus:
        count = await ITAsset.count(ITAsset.status == asset_status)
        assets_by_status[asset_status.value] = count
    
    # Activos que requieren mantenimiento pronto
    maintenance_due = await ITAsset.find(
        ITAsset.next_maintenance != None,
        ITAsset.next_maintenance <= datetime.utcnow()
    ).count()
    
    # Activos fuera de línea (cámaras sin ping)
    offline_cameras = await ITAsset.find(
        ITAsset.asset_type == AssetType.CAMERA,
        ITAsset.status == AssetStatus.ACTIVE
    ).to_list()
    
    offline_count = sum(1 for camera in offline_cameras 
                      if camera.camera_specs and not camera.camera_specs.ping_status)
    
    summary = {
        "total_assets": sum(assets_by_type.values()),
        "assets_by_type": assets_by_type,
        "assets_by_status": assets_by_status,
        "maintenance_due": maintenance_due,
        "offline_cameras": offline_count,
        "active_assets": assets_by_status.get("activo", 0)
    }
    
    return summary

@router.post("/{asset_id}/assign", response_model=dict)
async def assign_asset_to_employee(
    asset_id: PydanticObjectId,
    assignment_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Asignar activo a un empleado
    """
    asset = await ITAsset.get(asset_id)
    if not asset:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Activo no encontrado"
        )
    
    employee_id = assignment_data.get("employee_id")
    if not employee_id:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="ID de empleado requerido"
        )
    
    # Verificar que el empleado existe
    from app.models.employee import Employee
    employee = await Employee.find_one(Employee.employee_id == employee_id)
    if not employee:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Empleado no encontrado"
        )
    
    # Guardar valores anteriores para auditoría
    old_values = asset.dict()
    
    # Asignar activo
    asset.assigned_to_employee_id = employee_id
    asset.assigned_to_employee_name = employee.full_name
    asset.status = AssetStatus.ASSIGNED
    asset.updated_at = datetime.utcnow()
    asset.last_modified_by = current_user.email
    
    await asset.save()
    
    result = asset.dict()
    result["id"] = str(result.get("id", ""))
    
    # Log de auditoría
    await AuditService.log_action(
        action_type=ActionType.ASSET_ASSIGN,
        description=f'Asignación de activo {asset.name} a {employee.full_name}',
        user=current_user,
        request=request,
        resource_type='it_asset',
        resource_id=asset.asset_code,
        resource_name=asset.name,
        old_values=old_values,
        new_values=asset.dict(),
        level=LogLevel.INFO,
        success=True
    )
    
    return result

@router.post("/{asset_id}/unassign", response_model=dict)
async def unassign_asset(
    asset_id: PydanticObjectId,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Desasignar activo de un empleado
    """
    asset = await ITAsset.get(asset_id)
    if not asset:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Activo no encontrado"
        )
    
    # Guardar valores anteriores para auditoría
    old_values = asset.dict()
    old_employee = asset.assigned_to_employee_name
    
    # Desasignar activo
    asset.assigned_to_employee_id = None
    asset.assigned_to_employee_name = None
    asset.status = AssetStatus.AVAILABLE
    asset.updated_at = datetime.utcnow()
    asset.last_modified_by = current_user.email
    
    await asset.save()
    
    result = asset.dict()
    result["id"] = str(result.get("id", ""))
    
    # Log de auditoría
    await AuditService.log_action(
        action_type=ActionType.ASSET_UNASSIGN,
        description=f'Desasignación de activo {asset.name} de {old_employee}',
        user=current_user,
        request=request,
        resource_type='it_asset',
        resource_id=asset.asset_code,
        resource_name=asset.name,
        old_values=old_values,
        new_values=asset.dict(),
        level=LogLevel.INFO,
        success=True
    )
    
    return result

@router.get("/search", response_model=List[dict])
async def search_it_assets(
    query: str = Query(..., description="Término de búsqueda"),
    limit: int = Query(20, description="Límite de resultados"),
    asset_type: Optional[AssetType] = Query(None, description="Filtrar por tipo de activo"),
    status: Optional[AssetStatus] = Query(None, description="Filtrar por estado"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Búsqueda avanzada de activos de TI
    """
    search_filters = {
        "$or": [
            {"name": {"$regex": query, "$options": "i"}},
            {"asset_code": {"$regex": query, "$options": "i"}},
            {"brand": {"$regex": query, "$options": "i"}},
            {"model": {"$regex": query, "$options": "i"}},
            {"serial_number": {"$regex": query, "$options": "i"}},
            {"description": {"$regex": query, "$options": "i"}}
        ]
    }
    
    if asset_type:
        search_filters["asset_type"] = asset_type
    if status:
        search_filters["status"] = status
    
    assets = await ITAsset.find(search_filters).limit(limit).to_list()
    
    # Convertir a dict para respuesta
    assets_data = []
    for asset in assets:
        asset_dict = asset.dict()
        asset_dict["id"] = str(asset_dict.get("id", ""))
        
        # Enriquecer con información del empleado si está asignado
        if asset.assigned_to_employee_id:
            from app.models.employee import Employee
            employee = await Employee.find_one(Employee.employee_id == asset.assigned_to_employee_id)
            if employee:
                asset_dict["assigned_employee"] = {
                    "name": employee.full_name,
                    "department": employee.department,
                    "position": employee.position
                }
        
        assets_data.append(asset_dict)
    
    return assets_data
