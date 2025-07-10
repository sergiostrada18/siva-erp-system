from beanie import Document
from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime
from enum import Enum


class SupplierStatus(str, Enum):
    ACTIVE = "active"
    INACTIVE = "inactive"
    BLOCKED = "blocked"


class ContactInfo(BaseModel):
    name: str
    position: Optional[str] = None
    phone: Optional[str] = None
    email: Optional[str] = None
    is_primary: bool = False


class BankAccount(BaseModel):
    bank_name: str
    account_number: str
    account_type: str
    clabe: Optional[str] = None
    swift_code: Optional[str] = None


class Supplier(Document):
    supplier_id: str = Field(..., description="ID único del proveedor")
    company_name: str = Field(..., description="Nombre de la empresa")
    commercial_name: Optional[str] = Field(None, description="Nombre comercial")
    rfc: Optional[str] = Field(None, description="RFC del proveedor")
    tax_id: Optional[str] = Field(None, description="Identificación fiscal")
    
    # Información de contacto
    address: Optional[str] = None
    city: Optional[str] = None
    state: Optional[str] = None
    postal_code: Optional[str] = None
    country: str = "México"
    phone: Optional[str] = None
    email: Optional[str] = None
    website: Optional[str] = None
    
    # Contactos
    contacts: List[ContactInfo] = []
    
    # Información bancaria
    bank_accounts: List[BankAccount] = []
    
    # Clasificación
    category: Optional[str] = None
    subcategory: Optional[str] = None
    tags: List[str] = []
    
    # Estado y configuración
    status: SupplierStatus = SupplierStatus.ACTIVE
    credit_limit: Optional[float] = None
    payment_terms: Optional[str] = None  # "30 días", "15 días", "Contado"
    currency: str = "MXN"
    
    # Calificación
    rating: Optional[float] = Field(None, ge=1, le=5)
    
    # Fechas
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: Optional[datetime] = None
    last_purchase_date: Optional[datetime] = None
    
    # Notas
    notes: Optional[str] = None
    
    class Settings:
        name = "suppliers"
        indexes = [
            "supplier_id",
            "company_name",
            "rfc",
            "status",
            "category"
        ]
