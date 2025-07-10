from beanie import Document
from pydantic import BaseModel, Field
from typing import Optional, List
from datetime import datetime
from enum import Enum


class RequisitionStatus(str, Enum):
    DRAFT = "draft"
    PENDING_APPROVAL = "pending_approval"
    APPROVED = "approved"
    REJECTED = "rejected"
    IN_PURCHASE = "in_purchase"
    COMPLETED = "completed"
    CANCELLED = "cancelled"


class RequisitionItem(BaseModel):
    item_id: str
    description: str
    quantity: float
    unit: str
    estimated_price: Optional[float] = None
    urgency_level: str = "normal"  # low, normal, high, urgent
    notes: Optional[str] = None
    supplier_suggestion: Optional[str] = None


class ApprovalLevel(BaseModel):
    level: int
    approver_role: str
    approver_user_id: Optional[str] = None
    approval_date: Optional[datetime] = None
    status: str = "pending"  # pending, approved, rejected
    comments: Optional[str] = None


class Requisition(Document):
    requisition_id: str = Field(..., description="ID único de la requisición")
    requisition_number: str = Field(..., description="Número de requisición")
    
    # Información general
    title: str = Field(..., description="Título de la requisición")
    description: Optional[str] = None
    department: str = Field(..., description="Departamento solicitante")
    project_code: Optional[str] = None
    cost_center: Optional[str] = None
    
    # Items solicitados
    items: List[RequisitionItem] = []
    
    # Justificación
    justification: str = Field(..., description="Justificación de la compra")
    urgency_level: str = "normal"
    
    # Presupuesto
    estimated_total: Optional[float] = None
    budget_available: Optional[float] = None
    budget_code: Optional[str] = None
    
    # Estado y aprobaciones
    status: RequisitionStatus = RequisitionStatus.DRAFT
    approval_levels: List[ApprovalLevel] = []
    current_approval_level: int = 0
    
    # Fechas
    required_date: Optional[datetime] = None
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: Optional[datetime] = None
    
    # Control
    requested_by: str = Field(..., description="Usuario que solicitó")
    created_by: str = Field(..., description="Usuario que creó la requisición")
    
    # Seguimiento
    quotations_requested: List[str] = []  # IDs de cotizaciones
    purchase_order_id: Optional[str] = None
    
    # Notas y comentarios
    notes: Optional[str] = None
    rejection_reason: Optional[str] = None
    
    class Settings:
        name = "requisitions"
        indexes = [
            "requisition_id",
            "requisition_number",
            "status",
            "department",
            "requested_by",
            "created_at"
        ]
