from beanie import Document
from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime
from enum import Enum


class QuotationStatus(str, Enum):
    DRAFT = "draft"
    SENT = "sent"
    RECEIVED = "received"
    APPROVED = "approved"
    REJECTED = "rejected"
    EXPIRED = "expired"


class QuotationItem(BaseModel):
    item_id: str
    description: str
    quantity: float
    unit: str
    unit_price: float
    discount_percentage: Optional[float] = 0
    total: float
    notes: Optional[str] = None


class Quotation(Document):
    quotation_id: str = Field(..., description="ID único de la cotización")
    quotation_number: str = Field(..., description="Número de cotización")
    
    # Relaciones
    supplier_id: str = Field(..., description="ID del proveedor")
    supplier_name: str = Field(..., description="Nombre del proveedor")
    
    # Información general
    title: str = Field(..., description="Título de la cotización")
    description: Optional[str] = None
    
    # Items
    items: List[QuotationItem] = []
    
    # Totales
    subtotal: float = 0
    tax_percentage: float = 16  # IVA en México
    tax_amount: float = 0
    discount_amount: float = 0
    total_amount: float = 0
    
    # Fechas
    quotation_date: datetime = Field(default_factory=datetime.utcnow)
    valid_until: Optional[datetime] = None
    delivery_date: Optional[datetime] = None
    
    # Estado
    status: QuotationStatus = QuotationStatus.DRAFT
    
    # Términos y condiciones
    payment_terms: Optional[str] = None
    delivery_terms: Optional[str] = None
    warranty_terms: Optional[str] = None
    
    # Información adicional
    currency: str = "MXN"
    notes: Optional[str] = None
    
    # Control
    created_by: str = Field(..., description="Usuario que creó la cotización")
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: Optional[datetime] = None
    
    # Archivos adjuntos
    attachments: List[str] = []  # IDs de archivos
    
    class Settings:
        name = "quotations"
        indexes = [
            "quotation_id",
            "quotation_number",
            "supplier_id",
            "status",
            "quotation_date"
        ]
