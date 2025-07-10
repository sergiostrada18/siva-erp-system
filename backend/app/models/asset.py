from beanie import Document
from pydantic import Field
from typing import Optional
from datetime import datetime
from enum import Enum

class AssetType(str, Enum):
    TOOL = "herramienta"
    EQUIPMENT = "equipo"
    VEHICLE = "vehiculo"
    FURNITURE = "mobiliario"
    COMPUTER = "equipo_computo"
    OTHER = "otro"

class AssetStatus(str, Enum):
    AVAILABLE = "disponible"
    IN_USE = "en_uso"
    MAINTENANCE = "mantenimiento"
    DAMAGED = "dañado"
    LOST = "perdido"

class Asset(Document):
    asset_code: str = Field(..., description="Código único del activo")
    name: str
    description: Optional[str] = None
    asset_type: AssetType
    brand: Optional[str] = None
    model: Optional[str] = None
    serial_number: Optional[str] = None
    
    # Estado y ubicación
    status: AssetStatus = AssetStatus.AVAILABLE
    location: Optional[str] = None
    assigned_to: Optional[str] = Field(None, description="ID del empleado asignado")
    
    # Información financiera
    purchase_price: Optional[float] = None
    purchase_date: Optional[datetime] = None
    supplier: Optional[str] = None
    
    # Mantenimiento
    last_maintenance: Optional[datetime] = None
    next_maintenance: Optional[datetime] = None
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "assets"
        indexes = [
            "asset_code",
            "asset_type",
            "status",
            "assigned_to",
        ]
