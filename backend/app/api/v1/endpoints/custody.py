from fastapi import APIRouter, Depends, HTTPException, status, Query, Request
from typing import List, Optional
from datetime import datetime
from beanie import PydanticObjectId

from app.models.asset_custody import AssetCustody, CustodyStatus, CustodyType
from app.models.asset import Asset
from app.models.employee import Employee
from app.models.user import User
from app.core.security import get_current_user
from app.services.audit_service import AuditService, ActionType

router = APIRouter()

@router.get("/", response_model=List[dict])
async def get_custody_records(
    skip: int = Query(0, ge=0),
    limit: int = Query(100, le=1000),
    employee_id: Optional[str] = Query(None),
    status: Optional[CustodyStatus] = Query(None),
    current_user: User = Depends(get_current_user),
    request: Request = None,
):
    """Obtener registros de resguardo"""
    query = {}
    if employee_id:
        query["employee_id"] = employee_id
    if status:
        query["status"] = status
    
    custody_records = await AssetCustody.find(query).skip(skip).limit(limit).to_list()
    
    # Enriquecer con información del empleado y activos
    result = []
    for record in custody_records:
        # Obtener empleado
        employee = await Employee.find_one(Employee.employee_id == record.employee_id)
        
        # Obtener activos (incluir registro detallado si existe)
        assets = []
        if hasattr(record, 'assets_detail') and record.assets_detail:
            # Usar el registro detallado si existe
            for asset_detail in record.assets_detail:
                assets.append({
                    "asset_code": asset_detail["asset_code"],
                    "name": asset_detail["asset_name"],
                    "asset_type": asset_detail["asset_type"],
                    "description": asset_detail.get("asset_description"),
                    "status": asset_detail.get("status", "activo"),
                    "returned_date": asset_detail.get("returned_date"),
                    "return_notes": asset_detail.get("return_notes")
                })
        else:
            # Fallback al método anterior para resguardos antiguos
            for asset_code in record.asset_codes:
                asset = await Asset.find_one(Asset.asset_code == asset_code)
                if asset:
                    assets.append({
                        "asset_code": asset.asset_code,
                        "name": asset.name,
                        "asset_type": asset.asset_type,
                        "description": asset.description,
                        "status": "activo",
                        "returned_date": None,
                        "return_notes": None
                    })
        
        # Convertir el record a dict y manejar ObjectIds
        record_dict = record.dict()
        record_dict["id"] = str(record_dict.get("id", ""))
        
        result.append({
            **record_dict,
            "employee_name": employee.full_name if employee else "No encontrado",
            "employee_department": employee.department if employee else "",
            "assets": assets
        })
    
    # Log de consulta de resguardos
    await AuditService.log_custody_action(
        action_type=ActionType.CUSTODY_VIEW,
        custody_id='multiple',
        employee_name=current_user.full_name,
        user=current_user,
        request=request,
        asset_codes=None,
        metadata={"filters": {"employee_id": employee_id, "status": status}}
    )
    
    return result

@router.post("/", response_model=dict)
async def create_custody(
    employee_id: str,
    asset_codes: List[str],
    custody_type: CustodyType = CustodyType.ASSIGNMENT,
    expected_return_date: Optional[datetime] = None,
    assignment_condition: Optional[str] = None,
    notes: Optional[str] = None,
    current_user: User = Depends(get_current_user),
    request: Request = None,
):
    """Crear un nuevo resguardo"""
    
    # Verificar que el empleado existe
    employee = await Employee.find_one(Employee.employee_id == employee_id)
    if not employee:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Empleado no encontrado"
        )
    
    # Verificar que los activos existen y están disponibles
    assets = []
    for asset_code in asset_codes:
        asset = await Asset.find_one(Asset.asset_code == asset_code)
        if not asset:
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail=f"Activo {asset_code} no encontrado"
            )
        if asset.status != "disponible" and asset.assigned_to and asset.assigned_to != employee_id:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"Activo {asset_code} no está disponible"
            )
        assets.append(asset)
    
    # Generar ID único para el resguardo
    custody_count = await AssetCustody.count()
    custody_id = f"RSG{custody_count + 1:06d}"
    
    # Crear registro detallado de activos
    assets_detail = []
    for asset in assets:
        assets_detail.append({
            "asset_code": asset.asset_code,
            "asset_name": asset.name,
            "asset_type": asset.asset_type,
            "asset_description": asset.description,
            "status": "activo",
            "returned_date": None,
            "return_notes": None
        })
    
    # Crear el resguardo
    custody = AssetCustody(
        custody_id=custody_id,
        employee_id=employee_id,
        asset_codes=asset_codes,
        assets_detail=assets_detail,
        custody_type=custody_type,
        expected_return_date=expected_return_date,
        assignment_condition=assignment_condition,
        assignment_notes=notes,
        assigned_by=current_user.email
    )
    
    await custody.insert()
    
    # Actualizar el estado de los activos
    for asset in assets:
        asset.status = "en_uso"
        asset.assigned_to = employee_id
        await asset.save()
    
    # Log de creación de resguardo
    await AuditService.log_custody_action(
        action_type=ActionType.CUSTODY_CREATE,
        custody_id=custody_id,
        employee_name=employee.full_name,
        user=current_user,
        request=request,
        asset_codes=asset_codes,
        metadata={"notes": notes}
    )
    
    return {
        "custody_id": custody_id,
        "message": "Resguardo creado exitosamente",
        "employee_name": employee.full_name,
        "assets_count": len(asset_codes)
    }

@router.post("/{custody_id}/return", response_model=dict)
async def return_custody(
    custody_id: str,
    return_condition: Optional[str] = None,
    return_notes: Optional[str] = None,
    current_user: User = Depends(get_current_user),
    request: Request = None,
):
    """Procesar devolución de resguardo"""
    
    custody = await AssetCustody.find_one(AssetCustody.custody_id == custody_id)
    if not custody:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Resguardo no encontrado"
        )
    
    if custody.status != CustodyStatus.ACTIVE:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="El resguardo no está activo"
        )
    
    # Actualizar el resguardo
    custody.status = CustodyStatus.RETURNED
    custody.actual_return_date = datetime.utcnow()
    custody.return_condition = return_condition
    custody.return_notes = return_notes
    custody.received_by = current_user.email
    custody.updated_at = datetime.utcnow()
    
    # Actualizar el registro detallado de todos los activos
    for asset_detail in custody.assets_detail:
        if asset_detail["status"] == "activo":
            asset_detail["status"] = "devuelto"
            asset_detail["returned_date"] = datetime.utcnow().isoformat()
            asset_detail["return_notes"] = return_notes
    
    # 📋 REF: CUSTODY_RETURN_DOCUMENTATION.md - Corregir orden de operaciones
    # ⚠️  CRÍTICO: Actualizar activos ANTES de limpiar custody.asset_codes
    asset_codes_to_update = custody.asset_codes.copy()  # Guardar códigos antes de limpiar
    
    # Actualizar el estado de los activos PRIMERO
    for asset_code in asset_codes_to_update:
        asset = await Asset.find_one(Asset.asset_code == asset_code)
        if asset:
            asset.status = "disponible"
            asset.assigned_to = None
            await asset.save()
    
    # DESPUÉS limpiar asset_codes ya que todos fueron devueltos
    custody.asset_codes = []
    
    await custody.save()
    
    # Log de devolución de resguardo
    await AuditService.log_custody_action(
        action_type=ActionType.CUSTODY_RETURN,
        custody_id=custody_id,
        employee_name=current_user.full_name,
        user=current_user,
        request=request,
        asset_codes=asset_codes_to_update,  # Usar la lista guardada
        metadata={"return_condition": return_condition, "return_notes": return_notes}
    )
    
    return {
        "custody_id": custody_id,
        "message": "Devolución procesada exitosamente",
        "returned_assets": len(asset_codes_to_update)  # Usar la lista guardada
    }

@router.get("/employee/{employee_id}", response_model=List[dict])
async def get_employee_custody(
    employee_id: str,
    include_history: bool = Query(False),
    current_user: User = Depends(get_current_user),
    request: Request = None,
):
    """Obtener resguardos de un empleado específico"""
    
    query = {"employee_id": employee_id}
    if not include_history:
        query["status"] = CustodyStatus.ACTIVE
    
    custody_records = await AssetCustody.find(query).to_list()
    
    result = []
    for record in custody_records:
        # Obtener información de los activos (usar assets_detail si existe)
        assets = []
        if hasattr(record, 'assets_detail') and record.assets_detail:
            # Usar el registro detallado si existe
            for asset_detail in record.assets_detail:
                assets.append({
                    "asset_code": asset_detail["asset_code"],
                    "name": asset_detail["asset_name"],
                    "asset_type": asset_detail["asset_type"],
                    "description": asset_detail.get("asset_description"),
                    "status": asset_detail.get("status", "activo"),
                    "returned_date": asset_detail.get("returned_date"),
                    "return_notes": asset_detail.get("return_notes"),
                    "purchase_price": None  # No tenemos este dato en assets_detail
                })
        else:
            # Fallback al método anterior para resguardos antiguos
            for asset_code in record.asset_codes:
                asset = await Asset.find_one(Asset.asset_code == asset_code)
                if asset:
                    assets.append({
                        "asset_code": asset.asset_code,
                        "name": asset.name,
                        "asset_type": asset.asset_type,
                        "description": asset.description,
                        "purchase_price": asset.purchase_price,
                        "status": "activo",
                        "returned_date": None,
                        "return_notes": None
                    })
        
        result.append({
            **record.dict(),
            "assets": assets,
            "days_in_custody": (datetime.utcnow() - record.assignment_date).days if record.status == CustodyStatus.ACTIVE else None
        })
    
    return result

@router.get("/{custody_id}/receipt")
async def generate_custody_receipt(
    custody_id: str,
    current_user: User = Depends(get_current_user),
    request: Request = None,
):
    """Generar comprobante digital de resguardo"""
    
    custody = await AssetCustody.find_one(AssetCustody.custody_id == custody_id)
    if not custody:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Resguardo no encontrado"
        )
    
    # Obtener empleado
    employee = await Employee.find_one(Employee.employee_id == custody.employee_id)
    
    # Obtener activos
    assets = []
    total_value = 0
    for asset_code in custody.asset_codes:
        asset = await Asset.find_one(Asset.asset_code == asset_code)
        if asset:
            assets.append({
                "code": asset.asset_code,
                "name": asset.name,
                "type": asset.asset_type,
                "value": asset.purchase_price or 0
            })
            total_value += asset.purchase_price or 0
    
    receipt = {
        "custody_id": custody_id,
        "employee": {
            "id": employee.employee_id,
            "name": employee.full_name,
            "department": employee.department,
            "position": employee.position
        },
        "assignment_date": custody.assignment_date.isoformat(),
        "assigned_by": custody.assigned_by,
        "custody_type": custody.custody_type,
        "assets": assets,
        "total_assets": len(assets),
        "total_value": total_value,
        "conditions": custody.assignment_condition,
        "notes": custody.assignment_notes,
        "generated_at": datetime.utcnow().isoformat()
    }
    
    return receipt

@router.post("/{custody_id}/partial-return")
async def partial_return_custody(
    custody_id: str,
    request_data: dict,
    current_user: User = Depends(get_current_user),
    request: Request = None,
):
    """Procesar devolución parcial de activos de un resguardo"""
    
    returned_asset_ids = request_data.get("returned_asset_ids", [])
    notes = request_data.get("notes")
    
    if not returned_asset_ids:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Debe especificar al menos un activo para devolver"
        )
    
    custody = await AssetCustody.find_one(AssetCustody.custody_id == custody_id)
    if not custody:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail="Resguardo no encontrado"
        )
    
    if custody.status != CustodyStatus.ACTIVE:
        raise HTTPException(
            status_code=status.HTTP_400_BAD_REQUEST,
            detail="Solo se pueden devolver activos de resguardos activos"
        )
    
    # Verificar que los asset_codes estén en el resguardo
    for asset_code in returned_asset_ids:
        if asset_code not in custody.asset_codes:
            raise HTTPException(
                status_code=status.HTTP_400_BAD_REQUEST,
                detail=f"El activo {asset_code} no está en este resguardo"
            )
    
    # Remover los activos devueltos del resguardo activo
    custody.asset_codes = [code for code in custody.asset_codes if code not in returned_asset_ids]
    
    # Actualizar el registro detallado de activos devueltos
    for asset_detail in custody.assets_detail:
        if asset_detail["asset_code"] in returned_asset_ids:
            asset_detail["status"] = "devuelto"
            asset_detail["returned_date"] = datetime.utcnow().isoformat()
            asset_detail["return_notes"] = notes
    
    # Si no quedan activos, marcar el resguardo como devuelto
    if not custody.asset_codes:
        custody.status = CustodyStatus.RETURNED
        custody.actual_return_date = datetime.utcnow()
        custody.received_by = str(current_user.id)
        custody.return_notes = notes
    
    # Actualizar los activos devueltos
    for asset_code in returned_asset_ids:
        asset = await Asset.find_one(Asset.asset_code == asset_code)
        if asset:
            asset.status = "disponible"
            asset.assigned_to = None
            await asset.save()
    
    # Guardar cambios del resguardo
    await custody.save()
    
    return {
        "message": "Devolución parcial procesada exitosamente",
        "custody_id": custody_id,
        "returned_assets_count": len(returned_asset_ids),
        "remaining_assets_count": len(custody.asset_codes),
        "custody_status": custody.status.value
    }
