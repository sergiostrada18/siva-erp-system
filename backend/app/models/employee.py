from beanie import Document
from pydantic import Field
from typing import Optional, List, Dict, Any
from datetime import datetime, date
from enum import Enum

class EmployeeStatus(str, Enum):
    ACTIVE = "activo"
    INACTIVE = "inactivo"
    VACATION = "vacaciones"
    SICK_LEAVE = "incapacidad"

class PaymentMethod(str, Enum):
    CASH = "efectivo"
    BANK_TRANSFER = "transferencia"
    CHECK = "cheque"

class Employee(Document):
    employee_id: str = Field(..., description="Número de empleado")
    full_name: str
    email: Optional[str] = None
    phone: Optional[str] = None
    address: Optional[str] = None
    
    # Información laboral
    position: str
    department: str
    hire_date: datetime
    salary: float
    payment_method: PaymentMethod
    status: EmployeeStatus = EmployeeStatus.ACTIVE
    
    # Documentos
    documents: List[str] = Field(default_factory=list, description="Lista de URLs de documentos")
    certificates: List[str] = Field(default_factory=list, description="Certificados de estudios")
    official_documents: List[str] = Field(default_factory=list, description="Documentos oficiales")
    contract_url: Optional[str] = None
    
    # Archivos del expediente
    files: Optional[List[Dict[str, Any]]] = Field(default_factory=list, description="Archivos del expediente del empleado")
    
    # Activos asignados
    assigned_assets: List[str] = Field(default_factory=list, description="IDs de activos asignados")
    
    # Información adicional
    emergency_contact: Optional[str] = None
    emergency_phone: Optional[str] = None
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "employees"
        indexes = [
            "employee_id",
            "department",
            "status",
        ]
