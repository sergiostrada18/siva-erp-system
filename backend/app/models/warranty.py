from beanie import Document
from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime
from enum import Enum


class WarrantyStatus(str, Enum):
    ACTIVE = "active"
    EXPIRED = "expired"
    CLAIMED = "claimed"
    COMPLETED = "completed"
    CANCELLED = "cancelled"


class WarrantyType(str, Enum):
    MANUFACTURER = "manufacturer"
    SUPPLIER = "supplier"
    EXTENDED = "extended"
    CUSTOM = "custom"


class WarrantyClaim(BaseModel):
    claim_id: str
    claim_date: datetime
    description: str
    status: str = "pending"  # pending, approved, rejected, completed
    resolution: Optional[str] = None
    resolved_date: Optional[datetime] = None
    cost: Optional[float] = None
    notes: Optional[str] = None


class Warranty(Document):
    warranty_id: str = Field(..., description="ID único de la garantía")
    warranty_number: str = Field(..., description="Número de garantía")
    
    # Relaciones
    supplier_id: str = Field(..., description="ID del proveedor")
    supplier_name: str = Field(..., description="Nombre del proveedor")
    purchase_order_id: Optional[str] = None
    asset_id: Optional[str] = None  # Si está relacionado con un activo
    
    # Información del producto/servicio
    product_name: str = Field(..., description="Nombre del producto/servicio")
    product_model: Optional[str] = None
    serial_number: Optional[str] = None
    description: Optional[str] = None
    
    # Detalles de la garantía
    warranty_type: WarrantyType = WarrantyType.MANUFACTURER
    coverage_description: str = Field(..., description="Descripción de la cobertura")
    terms_and_conditions: Optional[str] = None
    
    # Fechas
    start_date: datetime = Field(..., description="Fecha de inicio de garantía")
    end_date: datetime = Field(..., description="Fecha de fin de garantía")
    purchase_date: Optional[datetime] = None
    
    # Estado
    status: WarrantyStatus = WarrantyStatus.ACTIVE
    
    # Contacto para garantía
    warranty_contact_name: Optional[str] = None
    warranty_contact_phone: Optional[str] = None
    warranty_contact_email: Optional[str] = None
    
    # Reclamos
    claims: List[WarrantyClaim] = []
    
    # Documentos
    warranty_document_url: Optional[str] = None
    attachments: List[str] = []  # IDs de archivos
    
    # Control
    created_by: str = Field(..., description="Usuario que registró la garantía")
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: Optional[datetime] = None
    
    # Notas
    notes: Optional[str] = None
    
    @property
    def is_active(self) -> bool:
        """Verifica si la garantía está activa"""
        return (
            self.status == WarrantyStatus.ACTIVE and 
            datetime.utcnow() <= self.end_date
        )
    
    @property
    def days_remaining(self) -> int:
        """Días restantes de garantía"""
        if self.end_date:
            delta = self.end_date - datetime.utcnow()
            return max(0, delta.days)
        return 0
    
    class Settings:
        name = "warranties"
        indexes = [
            "warranty_id",
            "warranty_number",
            "supplier_id",
            "status",
            "end_date",
            "product_name"
        ]
