from fastapi import APIRouter, Depends, HTTPException, status, Query, Request, UploadFile, File, Form, UploadFile, File, Form
from typing import Any, List, Optional
from beanie import PydanticObjectId
from pathlib import Path

from app.models.asset import Asset
from app.models.tool_loan import ToolLoan
from app.models.consumable import Consumable
from app.models.vehicle_exit import VehicleExit
from app.models.user import User
from app.core.security import get_current_user
from app.services.audit_service import AuditService, ActionType, LogLevel

router = APIRouter()

@router.get("/assets", response_model=List[dict])
async def get_assets(
    skip: int = 0,
    limit: int = 100,
    asset_type: Optional[str] = Query(None, description="Filtrar por tipo de activo"),
    status: Optional[str] = Query(None, description="Filtrar por estado"),
    location: Optional[str] = Query(None, description="Filtrar por ubicación"),
    assigned_to: Optional[str] = Query(None, description="Filtrar por empleado asignado"),
    search: Optional[str] = Query(None, description="Buscar por nombre o código"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Retrieve assets with enhanced filters
    """
    query_filters = {}
    
    if asset_type:
        query_filters["asset_type"] = asset_type
    if status:
        query_filters["status"] = status
    if location:
        query_filters["location"] = {"$regex": location, "$options": "i"}
    if assigned_to:
        query_filters["assigned_to"] = assigned_to
    
    # Para búsqueda por texto
    if search:
        query_filters["$or"] = [
            {"name": {"$regex": search, "$options": "i"}},
            {"asset_code": {"$regex": search, "$options": "i"}},
            {"description": {"$regex": search, "$options": "i"}}
        ]
    
    assets = await Asset.find(query_filters).skip(skip).limit(limit).to_list()
    
    # Convert to dict for response and enrich with employee info
    assets_data = []
    for asset in assets:
        asset_dict = asset.dict()
        asset_dict["id"] = str(asset_dict.get("id", ""))
        
        # Si está asignado, obtener información del empleado
        if asset.assigned_to:
            from app.models.employee import Employee
            employee = await Employee.find_one(Employee.employee_id == asset.assigned_to)
            if employee:
                asset_dict["assigned_employee"] = {
                    "name": employee.full_name,
                    "department": employee.department,
                    "position": employee.position
                }
        
        assets_data.append(asset_dict)
    
    # Log audit
    await AuditService.log_asset_action(
        action_type=ActionType.ASSET_VIEW,
        asset_code='multiple',
        asset_name='Consulta de activos',
        user=current_user,
        request=request,
        old_values=None,
        new_values=None
    )
    
    return assets_data

@router.post("/assets", response_model=dict)
async def create_asset(
    asset_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Create new asset
    """
    try:
        # Check if asset_code already exists
        existing = await Asset.find_one(Asset.asset_code == asset_data.get("asset_code"))
        if existing:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="El código de activo ya existe"
            )
        
        # Create new asset
        asset = Asset(**asset_data)
        await asset.insert()
        
        result = asset.dict()
        result["id"] = str(result.get("id", ""))
        
        # Log audit
        await AuditService.log_action(
            action_type=ActionType.CREATE,
            description="Creación de activo",
            user=current_user,
            request=request,
            resource_type="assets",
            resource_id=str(asset.id),
            metadata=result
        )
        
        # Log de creación de activo
        await AuditService.log_asset_action(
            action_type=ActionType.ASSET_CREATE,
            asset_code=asset.asset_code,
            asset_name=asset.name,
            user=current_user,
            request=request,
            old_values=None,
            new_values=asset.dict()
        )
        
        return result
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Error al crear activo: {str(e)}"
        )

@router.get("/assets/{asset_id}", response_model=dict)
async def get_asset(
    asset_id: PydanticObjectId,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Get asset by ID
    """
    asset = await Asset.get(asset_id)
    if not asset:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Activo no encontrado"
        )
    
    result = asset.dict()
    result["id"] = str(result.get("id", ""))
    
    # Log audit
    await AuditService.log_action(
        action_type=ActionType.READ,
        resource_type="assets",
        user=current_user,
        metadata={
            "asset_id": str(asset_id)
        },
        request=request
    )
    
    # Log de consulta de activo individual
    await AuditService.log_asset_action(
        action_type=ActionType.ASSET_VIEW,
        asset_code=asset.asset_code,
        asset_name=asset.name,
        user=current_user,
        request=request,
        old_values=None,
        new_values=None
    )
    
    return result

@router.put("/assets/{asset_id}", response_model=dict)
async def update_asset(
    asset_id: PydanticObjectId,
    asset_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Update asset
    """
    asset = await Asset.get(asset_id)
    if not asset:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Activo no encontrado"
        )
    
    # Guardar valores anteriores para auditoría
    old_values = asset.dict()
    # Update fields
    for field, value in asset_data.items():
        if hasattr(asset, field):
            setattr(asset, field, value)
    await asset.save()
    
    result = asset.dict()
    result["id"] = str(result.get("id", ""))
    
    # Log de actualización de activo
    await AuditService.log_asset_action(
        action_type=ActionType.ASSET_UPDATE,
        asset_code=asset.asset_code,
        asset_name=asset.name,
        user=current_user,
        request=request,
        old_values=old_values,
        new_values=asset.dict()
    )
    
    return result

@router.get("/tool-loans", response_model=List[dict])
async def get_tool_loans(
    skip: int = 0,
    limit: int = 100,
    employee_id: Optional[str] = Query(None, description="Filtrar por empleado"),
    status: Optional[str] = Query(None, description="Filtrar por estado"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Get tool loans with filters
    """
    query = ToolLoan.find()
    
    if employee_id:
        query = query.find(ToolLoan.employee_id == employee_id)
    if status:
        query = query.find(ToolLoan.status == status)
    
    loans = await query.skip(skip).limit(limit).to_list()
    
    # Convert to dict for response
    loans_data = []
    for loan in loans:
        loan_dict = loan.dict()
        loan_dict["id"] = str(loan_dict.get("id", ""))
        loans_data.append(loan_dict)
    
    # Log audit
    await AuditService.log_action(
        action_type=ActionType.READ,
        resource_type="tool_loans",
        user=current_user,
        metadata={
            "filters": {
                "employee_id": employee_id,
                "status": status
            },
            "skip": skip,
            "limit": limit
        },
        request=request
    )
    
    # Log de consulta de préstamos de herramientas
    await AuditService.log_action(
        action_type=ActionType.SYSTEM_RESTORE,  # Puedes crear un ActionType específico si lo deseas
        description='Consulta de préstamos de herramientas',
        user=current_user,
        request=request,
        resource_type='tool_loan',
        resource_id='multiple',
        resource_name='Consulta de préstamos',
        level=LogLevel.INFO,
        success=True
    )
    
    return loans_data

@router.post("/tool-loans", response_model=dict)
async def create_tool_loan(
    loan_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Create new tool loan
    """
    try:
        # Create new tool loan
        loan = ToolLoan(**loan_data)
        await loan.insert()
        
        result = loan.dict()
        result["id"] = str(result.get("id", ""))
        
        # Log audit
        await AuditService.log_action(
            action_type=ActionType.CREATE,
            resource_type="tool_loans",
            user=current_user,
            metadata=result,
            request=request
        )
        
        # Log de creación de préstamo de herramienta
        await AuditService.log_action(
            action_type=ActionType.SYSTEM_BACKUP,  # Puedes crear un ActionType específico si lo deseas
            description='Creación de préstamo de herramienta',
            user=current_user,
            request=request,
            resource_type='tool_loan',
            resource_id=loan.id if hasattr(loan, 'id') else None,
            resource_name=loan_data.get('tool_name', ''),
            new_values=loan.dict(),
            level=LogLevel.INFO,
            success=True
        )
        
        return result
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Error al crear préstamo de herramienta: {str(e)}"
        )

@router.put("/tool-loans/{loan_id}/return", response_model=dict)
async def return_tool_loan(
    loan_id: PydanticObjectId,
    return_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Return a tool loan
    """
    loan = await ToolLoan.get(loan_id)
    if not loan:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Préstamo no encontrado"
        )
    
    # Update loan with return information
    loan.status = "returned"
    loan.return_date = return_data.get("return_date")
    loan.return_condition = return_data.get("return_condition")
    loan.notes = return_data.get("notes", loan.notes)
    
    await loan.save()
    
    result = loan.dict()
    result["id"] = str(result.get("id", ""))
    
    # Log audit
    await AuditService.log_action(
        action_type=ActionType.UPDATE,
        resource_type="tool_loans",
        user=current_user,
        metadata={
            "loan_id": str(loan_id),
            "return_data": return_data
        },
        request=request
    )
    
    # Log de devolución de préstamo de herramienta
    await AuditService.log_action(
        action_type=ActionType.SYSTEM_RESTORE,  # Puedes crear un ActionType específico si lo deseas
        description='Devolución de préstamo de herramienta',
        user=current_user,
        request=request,
        resource_type='tool_loan',
        resource_id=loan.id if hasattr(loan, 'id') else None,
        resource_name=loan.return_condition,
        old_values=None,
        new_values=loan.dict(),
        level=LogLevel.INFO,
        success=True
    )
    
    return result

@router.get("/consumables", response_model=List[dict])
async def get_consumables(
    skip: int = 0,
    limit: int = 100,
    category: Optional[str] = Query(None, description="Filtrar por categoría"),
    low_stock: Optional[bool] = Query(None, description="Solo elementos con stock bajo"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Get consumables with filters
    """
    query = Consumable.find()
    
    if category:
        query = query.find(Consumable.category == category)
    if low_stock:
        # Filter items where current_stock <= minimum_stock
        query = query.find(Consumable.current_stock <= Consumable.minimum_stock)
    
    consumables = await query.skip(skip).limit(limit).to_list()
    
    # Convert to dict for response
    consumables_data = []
    for consumable in consumables:
        consumable_dict = consumable.dict()
        consumable_dict["id"] = str(consumable_dict.get("id", ""))
        consumables_data.append(consumable_dict)
    
    # Log audit
    await AuditService.log_action(
        action_type=ActionType.READ,
        description="Consulta de consumibles",
        user=current_user,
        request=request,
        resource_type="consumables",
        metadata={
            "filters": {
                "category": category,
                "low_stock": low_stock
            },
            "skip": skip,
            "limit": limit
        }
    )
    
    # Log de consulta de consumibles
    await AuditService.log_action(
        action_type=ActionType.SYSTEM_RESTORE,  # Puedes crear un ActionType específico si lo deseas
        description='Consulta de consumibles',
        user=current_user,
        request=request,
        resource_type='consumable',
        resource_id='multiple',
        resource_name='Consulta de consumibles',
        level=LogLevel.INFO,
        success=True
    )
    
    return consumables_data

@router.post("/consumables", response_model=dict)
async def create_consumable(
    consumable_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Create new consumable item
    """
    try:
        # Create new consumable
        consumable = Consumable(**consumable_data)
        await consumable.insert()
        
        result = consumable.dict()
        result["id"] = str(result.get("id", ""))
        
        # Log audit
        await AuditService.log_action(
            action_type=ActionType.CREATE,
            resource_type="consumables",
            user=current_user,
            metadata=result,
            request=request
        )
        
        # Log de creación de consumible
        await AuditService.log_action(
            action_type=ActionType.SYSTEM_BACKUP,  # Puedes crear un ActionType específico si lo deseas
            description='Creación de consumible',
            user=current_user,
            request=request,
            resource_type='consumable',
            resource_id=consumable.id if hasattr(consumable, 'id') else None,
            resource_name=consumable_data.get('name', ''),
            new_values=consumable.dict(),
            level=LogLevel.INFO,
            success=True
        )
        
        return result
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Error al crear consumible: {str(e)}"
        )

@router.put("/consumables/{consumable_id}/stock", response_model=dict)
async def update_consumable_stock(
    consumable_id: PydanticObjectId,
    stock_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Update consumable stock (add/subtract)
    """
    consumable = await Consumable.get(consumable_id)
    if not consumable:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Consumible no encontrado"
        )
    
    # Update stock
    operation = stock_data.get("operation", "add")  # add or subtract
    quantity = stock_data.get("quantity", 0)
    
    if operation == "add":
        consumable.current_stock += quantity
    elif operation == "subtract":
        if consumable.current_stock >= quantity:
            consumable.current_stock -= quantity
        else:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail="Stock insuficiente"
            )
    
    await consumable.save()
    
    result = consumable.dict()
    result["id"] = str(result.get("id", ""))
    
    # Log audit
    await AuditService.log_action(
        action_type=ActionType.UPDATE,
        resource_type="consumables",
        user=current_user,
        metadata={
            "consumable_id": str(consumable_id),
            "stock_data": stock_data
        },
        request=request
    )
    
    # Log de actualización de stock de consumible
    await AuditService.log_action(
        action_type=ActionType.SYSTEM_RESTORE,  # Puedes crear un ActionType específico si lo deseas
        description=f'Actualización de stock de consumible ({operation})',
        user=current_user,
        request=request,
        resource_type='consumable',
        resource_id=consumable.id if hasattr(consumable, 'id') else None,
        resource_name=consumable.name,
        old_values=None,
        new_values=consumable.dict(),
        level=LogLevel.INFO,
        success=True
    )
    
    return result

@router.get("/vehicle-exits", response_model=List[dict])
async def get_vehicle_exits(
    skip: int = 0,
    limit: int = 100,
    vehicle_id: Optional[str] = Query(None, description="Filtrar por vehículo"),
    driver_id: Optional[str] = Query(None, description="Filtrar por conductor"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Get vehicle exits with filters
    """
    query = VehicleExit.find()
    
    if vehicle_id:
        query = query.find(VehicleExit.vehicle_id == vehicle_id)
    if driver_id:
        query = query.find(VehicleExit.driver_id == driver_id)
    
    exits = await query.skip(skip).limit(limit).to_list()
    
    # Convert to dict for response
    exits_data = []
    for exit in exits:
        exit_dict = exit.dict()
        exit_dict["id"] = str(exit_dict.get("id", ""))
        exits_data.append(exit_dict)
    
    # Log audit
    await AuditService.log_action(
        action_type=ActionType.READ,
        resource_type="vehicle_exits",
        user=current_user,
        metadata={
            "filters": {
                "vehicle_id": vehicle_id,
                "driver_id": driver_id
            },
            "skip": skip,
            "limit": limit
        },
        request=request
    )
    
    # Log de consulta de salidas de vehículos
    await AuditService.log_action(
        action_type=ActionType.SYSTEM_RESTORE,  # Puedes crear un ActionType específico si lo deseas
        description='Consulta de salidas de vehículos',
        user=current_user,
        request=request,
        resource_type='vehicle_exit',
        resource_id='multiple',
        resource_name='Consulta de salidas',
        level=LogLevel.INFO,
        success=True
    )
    
    return exits_data

@router.post("/vehicle-exits", response_model=dict)
async def create_vehicle_exit(
    exit_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Create new vehicle exit record
    """
    try:
        # Create new vehicle exit
        vehicle_exit = VehicleExit(**exit_data)
        await vehicle_exit.insert()
        
        result = vehicle_exit.dict()
        result["id"] = str(result.get("id", ""))
        
        # Log audit
        await AuditService.log_action(
            action_type=ActionType.CREATE,
            resource_type="vehicle_exits",
            user=current_user,
            metadata=result,
            request=request
        )
        
        # Log de creación de salida de vehículo
        await AuditService.log_action(
            action_type=ActionType.SYSTEM_BACKUP,  # Puedes crear un ActionType específico si lo deseas
            description='Creación de salida de vehículo',
            user=current_user,
            request=request,
            resource_type='vehicle_exit',
            resource_id=vehicle_exit.id if hasattr(vehicle_exit, 'id') else None,
            resource_name=exit_data.get('vehicle_id', ''),
            new_values=vehicle_exit.dict(),
            level=LogLevel.INFO,
            success=True
        )
        
        return result
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail=f"Error al crear salida de vehículo: {str(e)}"
        )

# ====== ENDPOINTS PARA FOTOS DE ACTIVOS ======

@router.post("/assets/{asset_id}/photos/upload", response_model=dict)
async def upload_asset_photo(
    asset_id: PydanticObjectId,
    file: UploadFile = File(...),
    description: Optional[str] = Form(None),
    category: Optional[str] = Form("general"),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Subir foto de activo
    """
    try:
        from app.services.asset_photo_service import AssetPhotoService
        from app.models.asset_photo import PhotoCategory
        
        photo_service = AssetPhotoService()
        
        # Convertir categoría string a enum
        try:
            photo_category = PhotoCategory(category)
        except ValueError:
            photo_category = PhotoCategory.GENERAL
        
        photo = await photo_service.upload_photo(
            asset_id=str(asset_id),
            file=file,
            description=description,
            category=photo_category,
            user=current_user
        )
        
        # Log audit
        await AuditService.log_asset_action(
            action_type=ActionType.ASSET_PHOTO_UPLOAD,
            asset_code=f"ASSET_{asset_id}",
            asset_name="Foto de activo",
            user=current_user,
            request=request,
            old_values=None,
            new_values={"photo_id": str(photo.id), "filename": photo.filename}
        )
        
        result = photo.dict()
        result["id"] = str(result.get("id", ""))
        result["asset_id"] = str(result.get("asset_id", ""))
        
        return result
        
    except HTTPException:
        raise
    except Exception as e:
        import traceback
        traceback.print_exc()
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al subir foto: {str(e)}"
        )

@router.get("/assets/{asset_id}/photos", response_model=List[dict])
async def get_asset_photos(
    asset_id: PydanticObjectId,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Obtener todas las fotos de un activo
    """
    try:
        from app.services.asset_photo_service import AssetPhotoService
        
        photo_service = AssetPhotoService()
        photos = await photo_service.get_asset_photos(str(asset_id))
        
        result = []
        for photo in photos:
            photo_dict = photo.dict()
            photo_dict["id"] = str(photo_dict.get("id", ""))
            photo_dict["asset_id"] = str(photo_dict.get("asset_id", ""))
            result.append(photo_dict)
        
        return result
        
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener fotos: {str(e)}"
        )

@router.get("/assets/{asset_id}/photos/{photo_id}")
async def get_asset_photo(
    asset_id: PydanticObjectId,
    photo_id: PydanticObjectId,
    current_user: User = Depends(get_current_user)
) -> Any:
    """
    Obtener foto específica
    """
    try:
        from app.services.asset_photo_service import AssetPhotoService
        
        photo_service = AssetPhotoService()
        photo = await photo_service.get_photo_by_id(str(asset_id), str(photo_id))
        
        if not photo:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Foto no encontrada"
            )
        
        result = photo.dict()
        result["id"] = str(result.get("id", ""))
        result["asset_id"] = str(result.get("asset_id", ""))
        
        return result
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener foto: {str(e)}"
        )

@router.get("/assets/{asset_id}/photos/{photo_id}/download")
async def download_asset_photo(
    asset_id: PydanticObjectId,
    photo_id: str,
    current_user: User = Depends(get_current_user)
):
    """
    Descargar foto de activo
    """
    try:
        from app.services.asset_photo_service import AssetPhotoService
        from fastapi.responses import FileResponse
        
        photo_service = AssetPhotoService()
        photo = await photo_service.get_photo(photo_id)
        
        if not photo:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Foto no encontrada"
            )
        
        file_path = Path(photo.file_path)
        
        if not file_path.exists():
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Archivo no encontrado"
            )
        
        return FileResponse(
            path=str(file_path),
            filename=photo.filename,
            media_type='application/octet-stream'
        )
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al descargar foto: {str(e)}"
        )

@router.get("/assets/{asset_id}/photos/thumbnails/{filename}")
async def get_asset_photo_thumbnail(
    asset_id: PydanticObjectId,
    filename: str,
    current_user: User = Depends(get_current_user)
):
    """
    Obtener miniatura de foto
    """
    try:
        from app.services.asset_photo_service import AssetPhotoService
        from fastapi.responses import FileResponse
        
        photo_service = AssetPhotoService()
        thumbnail_path = photo_service.get_thumbnail_path(filename)
        
        if not thumbnail_path.exists():
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Miniatura no encontrada"
            )
        
        return FileResponse(
            path=str(thumbnail_path),
            media_type='image/jpeg'
        )
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al obtener miniatura: {str(e)}"
        )

@router.delete("/assets/{asset_id}/photos/{photo_id}")
async def delete_asset_photo(
    asset_id: PydanticObjectId,
    photo_id: PydanticObjectId,
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Eliminar foto de activo
    """
    try:
        from app.services.asset_photo_service import AssetPhotoService
        
        photo_service = AssetPhotoService()
        success = await photo_service.delete_photo(str(asset_id), str(photo_id))
        
        if not success:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Foto no encontrada"
            )
        
        # Log audit
        await AuditService.log_asset_action(
            action_type=ActionType.ASSET_PHOTO_DELETE,
            asset_code=f"ASSET_{asset_id}",
            asset_name="Foto de activo",
            user=current_user,
            request=request,
            old_values={"photo_id": str(photo_id)},
            new_values=None
        )
        
        return {"message": "Foto eliminada exitosamente"}
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al eliminar foto: {str(e)}"
        )

@router.put("/assets/{asset_id}/photos/{photo_id}")
async def update_asset_photo(
    asset_id: PydanticObjectId,
    photo_id: PydanticObjectId,
    description: Optional[str] = Form(None),
    category: Optional[str] = Form(None),
    current_user: User = Depends(get_current_user),
    request: Request = None
) -> Any:
    """
    Actualizar información de foto
    """
    try:
        from app.services.asset_photo_service import AssetPhotoService
        from app.models.asset_photo import PhotoCategory
        
        photo_service = AssetPhotoService()
        
        # Convertir categoría string a enum
        photo_category = None
        if category:
            try:
                photo_category = PhotoCategory(category)
            except ValueError:
                photo_category = PhotoCategory.GENERAL
        
        photo = await photo_service.update_photo(
            asset_id=str(asset_id),
            photo_id=str(photo_id),
            description=description,
            category=photo_category
        )
        
        if not photo:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Foto no encontrada"
            )
        
        # Log audit
        await AuditService.log_asset_action(
            action_type=ActionType.ASSET_PHOTO_UPDATE,
            asset_code=f"ASSET_{asset_id}",
            asset_name="Foto de activo",
            user=current_user,
            request=request,
            old_values={"photo_id": str(photo_id)},
            new_values={"description": description, "category": category}
        )
        
        result = photo.dict()
        result["id"] = str(result.get("id", ""))
        result["asset_id"] = str(result.get("asset_id", ""))
        
        return result
        
    except HTTPException:
        raise
    except Exception as e:
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail=f"Error al actualizar foto: {str(e)}"
        )
