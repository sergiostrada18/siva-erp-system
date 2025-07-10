"""
Esquemas para el módulo de Logística y Mantenimiento
"""
from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any
from datetime import datetime
from ..models.logistics_asset import (
    LogisticsAssetType, LogisticsAssetStatus, FuelType, 
    MaintenanceType, MaintenanceStatus, Priority, FuelRequestStatus
)

# Esquemas para LogisticsAsset
class LogisticsAssetBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=200)
    description: Optional[str] = Field(None, max_length=1000)
    asset_type: LogisticsAssetType
    status: LogisticsAssetStatus = LogisticsAssetStatus.ACTIVE
    manufacturer: Optional[str] = Field(None, max_length=100)
    model: Optional[str] = Field(None, max_length=100)
    serial_number: Optional[str] = Field(None, max_length=100)
    year: Optional[int] = Field(None, ge=1900, le=2100)
    location: Optional[str] = Field(None, max_length=200)
    department: Optional[str] = Field(None, max_length=100)
    assigned_to: Optional[str] = None
    purchase_price: Optional[float] = Field(None, ge=0)
    purchase_date: Optional[datetime] = None
    supplier: Optional[str] = Field(None, max_length=200)
    vehicle_info: Optional[Dict[str, Any]] = None
    vessel_info: Optional[Dict[str, Any]] = None
    ac_info: Optional[Dict[str, Any]] = None
    welding_info: Optional[Dict[str, Any]] = None
    equipment_info: Optional[Dict[str, Any]] = None
    last_maintenance: Optional[datetime] = None
    next_maintenance: Optional[datetime] = None
    maintenance_frequency: Optional[int] = Field(None, ge=1)
    fuel_type: Optional[FuelType] = None
    current_mileage: Optional[float] = Field(None, ge=0)
    fuel_capacity: Optional[float] = Field(None, ge=0)
    documents: List[str] = Field(default_factory=list)
    notes: Optional[str] = Field(None, max_length=2000)

class LogisticsAssetCreate(LogisticsAssetBase):
    asset_code: str = Field(..., min_length=1, max_length=50)

class LogisticsAssetUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=200)
    description: Optional[str] = Field(None, max_length=1000)
    status: Optional[LogisticsAssetStatus] = None
    manufacturer: Optional[str] = Field(None, max_length=100)
    model: Optional[str] = Field(None, max_length=100)
    serial_number: Optional[str] = Field(None, max_length=100)
    year: Optional[int] = Field(None, ge=1900, le=2100)
    location: Optional[str] = Field(None, max_length=200)
    department: Optional[str] = Field(None, max_length=100)
    assigned_to: Optional[str] = None
    purchase_price: Optional[float] = Field(None, ge=0)
    purchase_date: Optional[datetime] = None
    supplier: Optional[str] = Field(None, max_length=200)
    vehicle_info: Optional[Dict[str, Any]] = None
    vessel_info: Optional[Dict[str, Any]] = None
    ac_info: Optional[Dict[str, Any]] = None
    welding_info: Optional[Dict[str, Any]] = None
    equipment_info: Optional[Dict[str, Any]] = None
    last_maintenance: Optional[datetime] = None
    next_maintenance: Optional[datetime] = None
    maintenance_frequency: Optional[int] = Field(None, ge=1)
    fuel_type: Optional[FuelType] = None
    current_mileage: Optional[float] = Field(None, ge=0)
    fuel_capacity: Optional[float] = Field(None, ge=0)
    documents: Optional[List[str]] = None
    notes: Optional[str] = Field(None, max_length=2000)

class LogisticsAssetResponse(LogisticsAssetBase):
    id: str
    asset_code: str
    created_at: datetime
    updated_at: datetime
    created_by: Optional[str] = None
    updated_by: Optional[str] = None

# Esquemas para MaintenanceRecord
class MaintenanceRecordBase(BaseModel):
    asset_id: str = Field(..., min_length=1)
    asset_code: str = Field(..., min_length=1)
    maintenance_type: MaintenanceType
    status: MaintenanceStatus = MaintenanceStatus.SCHEDULED
    priority: Priority = Priority.MEDIUM
    scheduled_date: datetime
    started_date: Optional[datetime] = None
    completed_date: Optional[datetime] = None
    technician_id: Optional[str] = None
    technician_name: Optional[str] = Field(None, max_length=200)
    supervisor_id: Optional[str] = None
    description: str = Field(..., min_length=1, max_length=1000)
    work_performed: Optional[str] = Field(None, max_length=2000)
    estimated_cost: Optional[float] = Field(None, ge=0)
    actual_cost: Optional[float] = Field(None, ge=0)
    parts_used: List[Dict[str, Any]] = Field(default_factory=list)
    mileage_at_maintenance: Optional[float] = Field(None, ge=0)
    next_maintenance_date: Optional[datetime] = None
    next_maintenance_mileage: Optional[float] = Field(None, ge=0)
    documents: List[str] = Field(default_factory=list)
    photos: List[str] = Field(default_factory=list)
    notes: Optional[str] = Field(None, max_length=2000)

class MaintenanceRecordCreate(MaintenanceRecordBase):
    maintenance_id: str = Field(..., min_length=1, max_length=50)

class MaintenanceRecordUpdate(BaseModel):
    status: Optional[MaintenanceStatus] = None
    priority: Optional[Priority] = None
    scheduled_date: Optional[datetime] = None
    started_date: Optional[datetime] = None
    completed_date: Optional[datetime] = None
    technician_id: Optional[str] = None
    technician_name: Optional[str] = Field(None, max_length=200)
    supervisor_id: Optional[str] = None
    description: Optional[str] = Field(None, min_length=1, max_length=1000)
    work_performed: Optional[str] = Field(None, max_length=2000)
    estimated_cost: Optional[float] = Field(None, ge=0)
    actual_cost: Optional[float] = Field(None, ge=0)
    parts_used: Optional[List[Dict[str, Any]]] = None
    mileage_at_maintenance: Optional[float] = Field(None, ge=0)
    next_maintenance_date: Optional[datetime] = None
    next_maintenance_mileage: Optional[float] = Field(None, ge=0)
    documents: Optional[List[str]] = None
    photos: Optional[List[str]] = None
    notes: Optional[str] = Field(None, max_length=2000)

class MaintenanceRecordResponse(MaintenanceRecordBase):
    id: str
    maintenance_id: str
    created_at: datetime
    updated_at: datetime
    created_by: Optional[str] = None
    updated_by: Optional[str] = None

# Esquemas para FuelRecord
class FuelRecordBase(BaseModel):
    asset_id: str = Field(..., min_length=1)
    asset_code: str = Field(..., min_length=1)
    fuel_type: FuelType
    quantity: float = Field(..., gt=0)
    unit: str = Field(default="litros", max_length=20)
    cost_per_unit: Optional[float] = Field(None, ge=0)
    total_cost: Optional[float] = Field(None, ge=0)
    mileage: Optional[float] = Field(None, ge=0)
    gas_station: Optional[str] = Field(None, max_length=200)
    location: Optional[str] = Field(None, max_length=200)
    supplier: Optional[str] = Field(None, max_length=200)
    driver_id: Optional[str] = None
    driver_name: Optional[str] = Field(None, max_length=200)
    fuel_date: datetime = Field(default_factory=datetime.utcnow)
    receipt_id: Optional[str] = None
    documents: List[str] = Field(default_factory=list)
    notes: Optional[str] = Field(None, max_length=1000)

class FuelRecordCreate(FuelRecordBase):
    fuel_id: str = Field(..., min_length=1, max_length=50)

class FuelRecordUpdate(BaseModel):
    fuel_type: Optional[FuelType] = None
    quantity: Optional[float] = Field(None, gt=0)
    unit: Optional[str] = Field(None, max_length=20)
    cost_per_unit: Optional[float] = Field(None, ge=0)
    total_cost: Optional[float] = Field(None, ge=0)
    mileage: Optional[float] = Field(None, ge=0)
    gas_station: Optional[str] = Field(None, max_length=200)
    location: Optional[str] = Field(None, max_length=200)
    supplier: Optional[str] = Field(None, max_length=200)
    driver_id: Optional[str] = None
    driver_name: Optional[str] = Field(None, max_length=200)
    fuel_date: Optional[datetime] = None
    receipt_id: Optional[str] = None
    documents: Optional[List[str]] = None
    notes: Optional[str] = Field(None, max_length=1000)

class FuelRecordResponse(FuelRecordBase):
    id: str
    fuel_id: str
    created_at: datetime
    updated_at: datetime
    created_by: Optional[str] = None

# Esquemas para TireRecord
class TireRecordBase(BaseModel):
    asset_id: str = Field(..., min_length=1)
    asset_code: str = Field(..., min_length=1)
    tire_position: str = Field(..., min_length=1, max_length=50)
    tire_size: str = Field(..., min_length=1, max_length=50)
    tire_brand: Optional[str] = Field(None, max_length=100)
    tire_model: Optional[str] = Field(None, max_length=100)
    installation_date: datetime
    removal_date: Optional[datetime] = None
    installation_mileage: Optional[float] = Field(None, ge=0)
    removal_mileage: Optional[float] = Field(None, ge=0)
    cost: Optional[float] = Field(None, ge=0)
    supplier: Optional[str] = Field(None, max_length=200)
    condition: Optional[str] = Field(None, max_length=200)
    reason_for_change: Optional[str] = Field(None, max_length=500)
    documents: List[str] = Field(default_factory=list)
    notes: Optional[str] = Field(None, max_length=1000)

class TireRecordCreate(TireRecordBase):
    tire_id: str = Field(..., min_length=1, max_length=50)

class TireRecordUpdate(BaseModel):
    tire_position: Optional[str] = Field(None, min_length=1, max_length=50)
    tire_size: Optional[str] = Field(None, min_length=1, max_length=50)
    tire_brand: Optional[str] = Field(None, max_length=100)
    tire_model: Optional[str] = Field(None, max_length=100)
    installation_date: Optional[datetime] = None
    removal_date: Optional[datetime] = None
    installation_mileage: Optional[float] = Field(None, ge=0)
    removal_mileage: Optional[float] = Field(None, ge=0)
    cost: Optional[float] = Field(None, ge=0)
    supplier: Optional[str] = Field(None, max_length=200)
    condition: Optional[str] = Field(None, max_length=200)
    reason_for_change: Optional[str] = Field(None, max_length=500)
    documents: Optional[List[str]] = None
    notes: Optional[str] = Field(None, max_length=1000)

class TireRecordResponse(TireRecordBase):
    id: str
    tire_id: str
    created_at: datetime
    updated_at: datetime
    created_by: Optional[str] = None

# Esquemas para LogisticsDocument
class LogisticsDocumentBase(BaseModel):
    asset_id: str = Field(..., min_length=1)
    asset_code: str = Field(..., min_length=1)
    document_type: str = Field(..., min_length=1, max_length=100)
    document_name: str = Field(..., min_length=1, max_length=200)
    file_path: str = Field(..., min_length=1, max_length=500)
    file_name: str = Field(..., min_length=1, max_length=200)
    file_size: Optional[int] = Field(None, ge=0)
    file_type: Optional[str] = Field(None, max_length=50)
    issue_date: Optional[datetime] = None
    expiry_date: Optional[datetime] = None
    issuer: Optional[str] = Field(None, max_length=200)
    document_number: Optional[str] = Field(None, max_length=100)
    notes: Optional[str] = Field(None, max_length=1000)

class LogisticsDocumentCreate(LogisticsDocumentBase):
    document_id: str = Field(..., min_length=1, max_length=50)

class LogisticsDocumentUpdate(BaseModel):
    document_type: Optional[str] = Field(None, min_length=1, max_length=100)
    document_name: Optional[str] = Field(None, min_length=1, max_length=200)
    file_path: Optional[str] = Field(None, min_length=1, max_length=500)
    file_name: Optional[str] = Field(None, min_length=1, max_length=200)
    file_size: Optional[int] = Field(None, ge=0)
    file_type: Optional[str] = Field(None, max_length=50)
    issue_date: Optional[datetime] = None
    expiry_date: Optional[datetime] = None
    issuer: Optional[str] = Field(None, max_length=200)
    document_number: Optional[str] = Field(None, max_length=100)
    notes: Optional[str] = Field(None, max_length=1000)

class LogisticsDocumentResponse(LogisticsDocumentBase):
    id: str
    document_id: str
    created_at: datetime
    updated_at: datetime
    created_by: Optional[str] = None

# Esquemas para estadísticas y dashboards
class LogisticsStats(BaseModel):
    total_assets: int
    active_assets: int
    in_maintenance: int
    overdue_maintenance: int
    upcoming_maintenance: int
    fuel_consumption_month: float
    maintenance_cost_month: float
    assets_by_type: Dict[str, int]
    maintenance_by_type: Dict[str, int]

class MaintenanceAlert(BaseModel):
    asset_id: str
    asset_code: str
    asset_name: str
    alert_type: str
    message: str
    priority: Priority
    due_date: Optional[datetime] = None
    days_overdue: Optional[int] = None

class FuelEfficiency(BaseModel):
    asset_id: str
    asset_code: str
    asset_name: str
    fuel_type: FuelType
    total_fuel: float
    total_distance: float
    efficiency: float
    period_start: datetime
    period_end: datetime

# Esquemas para FuelRequest
class FuelRequestItemBase(BaseModel):
    asset_id: str = Field(..., min_length=1)
    asset_name: str = Field(..., min_length=1, max_length=200)
    asset_code: str = Field(..., min_length=1, max_length=50)
    operator_id: str = Field(..., min_length=1)
    operator_name: str = Field(..., min_length=1, max_length=100)
    quantity: float = Field(..., gt=0)
    fuel_type: FuelType
    purpose: str = Field(..., min_length=1, max_length=500)
    estimated_cost: Optional[float] = Field(None, ge=0)
    notes: Optional[str] = Field(None, max_length=1000)

class FuelRequestItemCreate(FuelRequestItemBase):
    pass

class FuelRequestItemUpdate(BaseModel):
    asset_id: Optional[str] = Field(None, min_length=1)
    asset_name: Optional[str] = Field(None, min_length=1, max_length=200)
    asset_code: Optional[str] = Field(None, min_length=1, max_length=50)
    operator_id: Optional[str] = Field(None, min_length=1)
    operator_name: Optional[str] = Field(None, min_length=1, max_length=100)
    quantity: Optional[float] = Field(None, gt=0)
    fuel_type: Optional[FuelType] = None
    purpose: Optional[str] = Field(None, min_length=1, max_length=500)
    estimated_cost: Optional[float] = Field(None, ge=0)
    notes: Optional[str] = Field(None, max_length=1000)

class FuelRequestItemResponse(FuelRequestItemBase):
    id: str
    created_at: datetime

class FuelRequestBase(BaseModel):
    requested_by_name: str = Field(..., min_length=1, max_length=100)
    department: str = Field(..., min_length=1, max_length=100)
    notes: Optional[str] = Field(None, max_length=2000)

class FuelRequestCreate(FuelRequestBase):
    items: List[FuelRequestItemCreate] = Field(..., min_items=1)

class FuelRequestUpdate(BaseModel):
    department: Optional[str] = Field(None, min_length=1, max_length=100)
    notes: Optional[str] = Field(None, max_length=2000)
    items: Optional[List[FuelRequestItemUpdate]] = None

class FuelRequestResponse(FuelRequestBase):
    id: str
    request_number: str
    requested_by: str
    status: str
    request_date: datetime
    approved_date: Optional[datetime] = None
    approved_by: Optional[str] = None
    approved_by_name: Optional[str] = None
    delivered_date: Optional[datetime] = None
    delivered_by: Optional[str] = None
    total_quantity: float
    total_cost: float
    items: List[FuelRequestItemResponse]
    rejection_reason: Optional[str] = None
    created_at: datetime
    updated_at: datetime

class FuelRequestApproval(BaseModel):
    notes: Optional[str] = Field(None, max_length=1000)

class FuelRequestRejection(BaseModel):
    reason: str = Field(..., min_length=1, max_length=1000)

class FuelRequestDelivery(BaseModel):
    notes: Optional[str] = Field(None, max_length=1000)
