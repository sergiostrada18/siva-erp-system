"""
Modelos para gestión de activos de TI
"""
from beanie import Document
from pydantic import Field, BaseModel
from typing import Optional, List, Dict, Any
from datetime import datetime
from enum import Enum

class AssetStatus(str, Enum):
    ACTIVE = "activo"
    INACTIVE = "inactivo"
    MAINTENANCE = "mantenimiento"
    DAMAGED = "dañado"
    RETIRED = "retirado"
    OFFLINE = "desconectado"

class AssetType(str, Enum):
    CAMERA = "camara"
    PRINTER = "impresora"
    COMPUTER = "computadora"
    LAPTOP = "laptop"
    IP_PHONE = "telefono_ip"
    ROUTER = "router"
    SWITCH = "switch"
    FIREWALL = "firewall"
    ACCESS_POINT = "access_point"
    MONITOR = "monitor"
    TV = "tv"
    KEYBOARD = "teclado"
    MOUSE = "mouse"
    STORAGE = "almacenamiento"
    RAM = "memoria_ram"
    PROCESSOR = "procesador"
    POWER_SUPPLY = "fuente_poder"
    CHARGER = "cargador"
    USB_DEVICE = "dispositivo_usb"
    CONSUMABLE = "consumible"
    OTHER = "otro"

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
    
    # Información de ubicación y asignación
    location: str
    department: Optional[str] = None
    assigned_to: Optional[str] = None  # Employee ID
    
    # Información del fabricante y modelo
    manufacturer: str
    model: str
    purchase_date: Optional[datetime] = None
    warranty_expiry: Optional[datetime] = None
    purchase_price: Optional[float] = None
    
    # Especificaciones específicas según el tipo
    camera_specs: Optional[CameraSpecs] = None
    printer_specs: Optional[PrinterSpecs] = None
    computer_specs: Optional[ComputerSpecs] = None
    network_specs: Optional[NetworkSpecs] = None
    
    # Información adicional
    notes: Optional[str] = None
    last_maintenance: Optional[datetime] = None
    next_maintenance: Optional[datetime] = None
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    created_by: str
    
    class Settings:
        name = "it_assets"
        indexes = [
            "asset_code",
            "asset_type",
            "status",
            "assigned_to",
            "location"
        ]
