from beanie import Document
from pydantic import Field
from typing import Optional
from datetime import datetime
from enum import Enum

class LoanStatus(str, Enum):
    ACTIVE = "activo"
    RETURNED = "devuelto"
    OVERDUE = "vencido"

class ToolLoan(Document):
    loan_id: str = Field(..., description="ID único del préstamo")
    asset_id: str = Field(..., description="ID del activo prestado")
    employee_id: str = Field(..., description="ID del empleado solicitante")
    
    # Detalles del préstamo
    project_name: str = Field(..., description="Proyecto para el que se usa")
    purpose: str = Field(..., description="Propósito específico del préstamo")
    loan_date: datetime = Field(default_factory=datetime.utcnow)
    expected_return_date: datetime
    actual_return_date: Optional[datetime] = None
    
    # Estado
    status: LoanStatus = LoanStatus.ACTIVE
    notes: Optional[str] = None
    
    # Autorización
    authorized_by: Optional[str] = Field(None, description="ID del usuario que autorizó")
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "tool_loans"
        indexes = [
            "asset_id",
            "employee_id",
            "status",
            "loan_date",
        ]
