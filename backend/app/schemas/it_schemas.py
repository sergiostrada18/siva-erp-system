"""
Schemas para el módulo de TI
"""
from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any
from datetime import datetime
from ..models.it_asset import AssetStatus, AssetType, Priority

# IT Asset Schemas
class ITAssetBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=200)
    asset_type: AssetType
    status: AssetStatus = AssetStatus.ACTIVE
    brand: str = Field(..., min_length=1, max_length=100)
    model: str = Field(..., min_length=1, max_length=100)
    serial_number: str = Field(..., min_length=1, max_length=100)
    description: Optional[str] = None
    location: Optional[str] = Field(None, max_length=200)
    department: Optional[str] = Field(None, max_length=100)
    assigned_to_employee_id: Optional[str] = None
    assigned_to_employee_name: Optional[str] = None
    purchase_date: Optional[datetime] = None
    warranty_expiration: Optional[datetime] = None
    purchase_price: Optional[float] = Field(None, ge=0)
    supplier: Optional[str] = Field(None, max_length=100)
    invoice_number: Optional[str] = Field(None, max_length=100)
    specifications: Dict[str, Any] = Field(default_factory=dict)
    image_urls: List[str] = Field(default_factory=list)
    ip_address: Optional[str] = None
    mac_address: Optional[str] = None
    network_topology_position: Optional[str] = None
    camera_settings: Dict[str, Any] = Field(default_factory=dict)
    camera_preview_url: Optional[str] = None
    is_protected_by_ups: bool = False
    is_protected_by_regulator: bool = False

class ITAssetCreate(ITAssetBase):
    asset_code: str = Field(..., min_length=1, max_length=50)
    # Especificaciones específicas por compatibilidad
    camera_specs: Optional[Dict[str, Any]] = None
    printer_specs: Optional[Dict[str, Any]] = None
    computer_specs: Optional[Dict[str, Any]] = None
    network_specs: Optional[Dict[str, Any]] = None

class ITAssetUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=200)
    status: Optional[AssetStatus] = None
    brand: Optional[str] = Field(None, min_length=1, max_length=100)
    model: Optional[str] = Field(None, min_length=1, max_length=100)
    serial_number: Optional[str] = Field(None, min_length=1, max_length=100)
    description: Optional[str] = None
    location: Optional[str] = Field(None, max_length=200)
    department: Optional[str] = Field(None, max_length=100)
    assigned_to_employee_id: Optional[str] = None
    assigned_to_employee_name: Optional[str] = None
    purchase_date: Optional[datetime] = None
    warranty_expiration: Optional[datetime] = None
    purchase_price: Optional[float] = Field(None, ge=0)
    supplier: Optional[str] = Field(None, max_length=100)
    invoice_number: Optional[str] = Field(None, max_length=100)
    specifications: Optional[Dict[str, Any]] = None
    image_urls: Optional[List[str]] = None
    ip_address: Optional[str] = None
    mac_address: Optional[str] = None
    network_topology_position: Optional[str] = None
    camera_settings: Optional[Dict[str, Any]] = None
    camera_preview_url: Optional[str] = None
    is_protected_by_ups: Optional[bool] = None
    is_protected_by_regulator: Optional[bool] = None
    # Especificaciones específicas por compatibilidad
    camera_specs: Optional[Dict[str, Any]] = None
    printer_specs: Optional[Dict[str, Any]] = None
    computer_specs: Optional[Dict[str, Any]] = None
    network_specs: Optional[Dict[str, Any]] = None

class ITAssetResponse(ITAssetBase):
    id: str
    asset_code: str
    specifications: Dict[str, Any] = Field(default_factory=dict)
    image_urls: List[str] = Field(default_factory=list)
    camera_settings: Dict[str, Any] = Field(default_factory=dict)
    # Especificaciones específicas por compatibilidad
    camera_specs: Optional[Dict[str, Any]] = None
    printer_specs: Optional[Dict[str, Any]] = None
    computer_specs: Optional[Dict[str, Any]] = None
    network_specs: Optional[Dict[str, Any]] = None
    last_maintenance: Optional[datetime] = None
    next_maintenance: Optional[datetime] = None
    created_at: datetime
    updated_at: datetime
    created_by: str
    last_modified_by: Optional[str] = None

# Assignment Schemas
class AssetAssignmentRequest(BaseModel):
    employee_id: str = Field(..., description="ID del empleado")

class AssetAssignmentResponse(BaseModel):
    message: str
    asset_id: str
    employee_id: str
    employee_name: str
    assigned_at: datetime

# IT Ticket Schemas
class ITTicketBase(BaseModel):
    title: str = Field(..., min_length=1, max_length=200)
    description: str = Field(..., min_length=1)
    priority: Priority = Priority.MEDIUM
    category: str = Field(..., min_length=1, max_length=100)
    subcategory: Optional[str] = Field(None, max_length=100)
    affected_asset_id: Optional[str] = None
    location: Optional[str] = Field(None, max_length=200)
    requester_info: Dict[str, Any] = Field(default_factory=dict)

class ITTicketCreate(ITTicketBase):
    pass

class ITTicketUpdate(BaseModel):
    title: Optional[str] = Field(None, min_length=1, max_length=200)
    description: Optional[str] = Field(None, min_length=1)
    priority: Optional[Priority] = None
    category: Optional[str] = Field(None, min_length=1, max_length=100)
    subcategory: Optional[str] = Field(None, max_length=100)
    status: Optional[str] = None
    assigned_to: Optional[str] = None
    affected_asset_id: Optional[str] = None
    location: Optional[str] = Field(None, max_length=200)
    resolution_notes: Optional[str] = None
    estimated_hours: Optional[float] = Field(None, ge=0)
    actual_hours: Optional[float] = Field(None, ge=0)

class ITTicketResponse(ITTicketBase):
    id: str
    ticket_number: str
    status: str
    assigned_to: Optional[str] = None
    resolution_notes: Optional[str] = None
    estimated_hours: Optional[float] = None
    actual_hours: Optional[float] = None
    created_at: datetime
    updated_at: datetime
    closed_at: Optional[datetime] = None
    created_by: str

# IT Maintenance Schemas
class ITMaintenanceBase(BaseModel):
    asset_id: str
    maintenance_type: str = Field(..., min_length=1, max_length=100)
    description: str = Field(..., min_length=1)
    scheduled_date: datetime
    estimated_hours: Optional[float] = Field(None, ge=0)
    priority: Priority = Priority.MEDIUM
    assigned_technician: Optional[str] = None
    parts_needed: Optional[List[str]] = Field(default_factory=list)
    cost_estimate: Optional[float] = Field(None, ge=0)

class ITMaintenanceCreate(ITMaintenanceBase):
    pass

class ITMaintenanceUpdate(BaseModel):
    maintenance_type: Optional[str] = Field(None, min_length=1, max_length=100)
    description: Optional[str] = Field(None, min_length=1)
    scheduled_date: Optional[datetime] = None
    estimated_hours: Optional[float] = Field(None, ge=0)
    priority: Optional[Priority] = None
    assigned_technician: Optional[str] = None
    status: Optional[str] = None
    completion_notes: Optional[str] = None
    actual_hours: Optional[float] = Field(None, ge=0)
    actual_cost: Optional[float] = Field(None, ge=0)
    parts_used: Optional[List[str]] = None
    completed_date: Optional[datetime] = None

class ITMaintenanceResponse(ITMaintenanceBase):
    id: str
    status: str
    completion_notes: Optional[str] = None
    actual_hours: Optional[float] = None
    actual_cost: Optional[float] = None
    parts_used: Optional[List[str]] = None
    completed_date: Optional[datetime] = None
    created_at: datetime
    updated_at: datetime
    created_by: str

# IT Consumable Schemas
class ITConsumableBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=200)
    category: str = Field(..., min_length=1, max_length=100)
    subcategory: Optional[str] = Field(None, max_length=100)
    brand: Optional[str] = Field(None, max_length=100)
    model: Optional[str] = Field(None, max_length=100)
    part_number: Optional[str] = Field(None, max_length=100)
    compatible_assets: Optional[List[str]] = Field(default_factory=list)
    unit_price: Optional[float] = Field(None, ge=0)
    supplier: Optional[str] = Field(None, max_length=200)
    minimum_stock: int = Field(5, ge=0)
    maximum_stock: int = Field(100, ge=1)
    reorder_point: int = Field(10, ge=0)
    storage_location: Optional[str] = Field(None, max_length=200)

class ITConsumableCreate(ITConsumableBase):
    current_stock: int = Field(0, ge=0)

class ITConsumableUpdate(BaseModel):
    name: Optional[str] = Field(None, min_length=1, max_length=200)
    category: Optional[str] = Field(None, min_length=1, max_length=100)
    subcategory: Optional[str] = Field(None, max_length=100)
    brand: Optional[str] = Field(None, max_length=100)
    model: Optional[str] = Field(None, max_length=100)
    part_number: Optional[str] = Field(None, max_length=100)
    compatible_assets: Optional[List[str]] = None
    current_stock: Optional[int] = Field(None, ge=0)
    unit_price: Optional[float] = Field(None, ge=0)
    supplier: Optional[str] = Field(None, max_length=200)
    minimum_stock: Optional[int] = Field(None, ge=0)
    maximum_stock: Optional[int] = Field(None, ge=1)
    reorder_point: Optional[int] = Field(None, ge=0)
    storage_location: Optional[str] = Field(None, max_length=200)

class ITConsumableResponse(ITConsumableBase):
    id: str
    current_stock: int
    stock_status: str  # "ok", "low", "critical", "out_of_stock"
    last_restocked: Optional[datetime] = None
    created_at: datetime
    updated_at: datetime
    created_by: str

# Stock Movement Schemas
class StockMovementCreate(BaseModel):
    consumable_id: str
    movement_type: str = Field(..., description="entrada, salida, ajuste")
    quantity: int = Field(..., description="Positivo para entrada, negativo para salida")
    reason: str = Field(..., min_length=1, max_length=500)
    reference_document: Optional[str] = Field(None, max_length=100)
    cost_per_unit: Optional[float] = Field(None, ge=0)

class StockMovementResponse(BaseModel):
    id: str
    consumable_id: str
    movement_type: str
    quantity: int
    reason: str
    reference_document: Optional[str] = None
    cost_per_unit: Optional[float] = None
    previous_stock: int
    new_stock: int
    created_at: datetime
    created_by: str

# Camera Monitoring Schemas
class CameraStatusResponse(BaseModel):
    asset_id: str
    asset_code: str
    name: str
    ip_address: Optional[str] = None
    last_ping: Optional[datetime] = None
    ping_status: bool
    response_time_ms: Optional[float] = None
    status_message: str

class NetworkScanResult(BaseModel):
    ip_address: str
    is_reachable: bool
    response_time_ms: Optional[float] = None
    asset_found: Optional[ITAssetResponse] = None

# Dashboard Schemas
class ITDashboardStats(BaseModel):
    total_assets: int
    assets_by_type: Dict[str, int]
    assets_by_status: Dict[str, int]
    active_tickets: int
    pending_maintenance: int
    low_stock_consumables: int
    offline_cameras: int
    recent_activities: List[Dict[str, Any]]

class MaintenanceSchedule(BaseModel):
    overdue: List[ITMaintenanceResponse]
    this_week: List[ITMaintenanceResponse]
    next_week: List[ITMaintenanceResponse]
    this_month: List[ITMaintenanceResponse]
