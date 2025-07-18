"""
Modelos para gestión de activos de TI
"""
from beanie import Document
from pydantic import Field, BaseModel
from typing import Optional, List, Dict, Any
from datetime import datetime
from enum import Enum

class AssetStatus(str, Enum):
    ACTIVE = "active"
    INACTIVE = "inactive"
    MAINTENANCE = "maintenance"
    DAMAGED = "damaged"
    RETIRED = "retired"
    ASSIGNED = "assigned"
    AVAILABLE = "available"

class AssetType(str, Enum):
    COMPUTER = "computer"
    LAPTOP = "laptop"
    SERVER = "server"
    PRINTER = "printer"
    CAMERA = "camera"
    NETWORK = "network"
    MOBILE = "mobile"
    TABLET = "tablet"
    MONITOR = "monitor"
    UPS = "ups"
    OTHER = "other"

class Priority(str, Enum):
    LOW = "baja"
    MEDIUM = "media"
    HIGH = "alta"
    CRITICAL = "critica"

# Modelos específicos para cada tipo de activo
class CameraSpecs(BaseModel):
    camera_type: str = Field(..., description="Analoga o IP")
    ip_address: Optional[str] = None
    dvr_ip: Optional[str] = None  # Para cámaras análogas
    serial_number: str
    resolution: str
    has_microphone: bool = False
    has_two_way_audio: bool = False
    is_ptz: bool = False
    current_view: Optional[str] = None
    last_ping: Optional[datetime] = None
    ping_status: bool = True

class PrinterSpecs(BaseModel):
    printer_type: str = Field(..., description="Laser, Inkjet, Thermal, etc.")
    model: str
    serial_number: str
    ip_address: Optional[str] = None
    is_network_printer: bool = False
    consumables: List[Dict[str, Any]] = []  # Toners, cartuchos, etc.
    last_maintenance: Optional[datetime] = None
    maintenance_schedule: Optional[str] = None  # Cada X meses

class ComputerSpecs(BaseModel):
    computer_type: str = Field(..., description="Desktop, Laptop, Server, etc.")
    processor: str
    ram_gb: int
    storage_type: str  # SSD, HDD, NVMe
    storage_gb: int
    operating_system: str
    ip_address: Optional[str] = None
    mac_address: Optional[str] = None
    serial_number: str
    warranty_expiry: Optional[datetime] = None

class NetworkSpecs(BaseModel):
    device_type: str = Field(..., description="Router, Switch, Firewall, etc.")
    model: str
    serial_number: str
    ip_address: str
    mac_address: Optional[str] = None
    port_count: Optional[int] = None
    firmware_version: Optional[str] = None
    management_interface: Optional[str] = None

class ITAsset(Document):
    # Información básica
    asset_code: str = Field(..., unique=True)
    name: str
    asset_type: AssetType
    status: AssetStatus = AssetStatus.ACTIVE
    
    # Información del fabricante y modelo
    brand: str = Field(..., description="Marca del activo")  # antes manufacturer
    model: str
    serial_number: str = Field(..., description="Número de serie")
    
    # Información de ubicación y asignación
    location: Optional[str] = None
    department: Optional[str] = None
    assigned_to_employee_id: Optional[str] = None  # Employee ID
    assigned_to_employee_name: Optional[str] = None  # Nombre del empleado
    
    # Información de compra y garantía
    purchase_date: Optional[datetime] = None
    warranty_expiration: Optional[datetime] = None  # antes warranty_expiry
    purchase_price: Optional[float] = None
    supplier: Optional[str] = None
    invoice_number: Optional[str] = None
    
    # Especificaciones generales y específicas
    description: Optional[str] = None
    specifications: Dict[str, Any] = Field(default_factory=dict)
    image_urls: List[str] = Field(default_factory=list)
    
    # Configuraciones de red
    ip_address: Optional[str] = None
    mac_address: Optional[str] = None
    network_topology_position: Optional[str] = None
    
    # Configuraciones específicas de cámaras
    camera_settings: Dict[str, Any] = Field(default_factory=dict)
    camera_preview_url: Optional[str] = None
    
    # Protecciones eléctricas
    is_protected_by_ups: bool = False
    is_protected_by_regulator: bool = False
    
    # Especificaciones específicas por tipo (mantener compatibilidad)
    camera_specs: Optional[CameraSpecs] = None
    printer_specs: Optional[PrinterSpecs] = None
    computer_specs: Optional[ComputerSpecs] = None
    network_specs: Optional[NetworkSpecs] = None
    
    # Información de mantenimiento
    last_maintenance: Optional[datetime] = None
    next_maintenance: Optional[datetime] = None
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    created_by: str
    last_modified_by: Optional[str] = None
    
    class Settings:
        name = "it_assets"
        indexes = [
            "asset_code",
            "asset_type",
            "status",
            "assigned_to",
            "location"
        ]
