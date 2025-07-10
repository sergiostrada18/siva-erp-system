"""
Modelo para tickets de TI (ITIL básico)
"""
from beanie import Document
from pydantic import Field
from typing import Optional, List, Dict, Any
from datetime import datetime
from enum import Enum

class TicketType(str, Enum):
    INCIDENT = "incidente"
    REQUEST = "solicitud"
    CHANGE = "cambio"
    PROBLEM = "problema"

class TicketStatus(str, Enum):
    NEW = "nuevo"
    ASSIGNED = "asignado"
    IN_PROGRESS = "en_progreso"
    PENDING = "pendiente"
    RESOLVED = "resuelto"
    CLOSED = "cerrado"
    CANCELLED = "cancelado"

class TicketPriority(str, Enum):
    LOW = "baja"
    MEDIUM = "media"
    HIGH = "alta"
    CRITICAL = "critica"

class TicketCategory(str, Enum):
    HARDWARE = "hardware"
    SOFTWARE = "software"
    NETWORK = "red"
    SECURITY = "seguridad"
    ACCESS = "acceso"
    EMAIL = "email"
    PHONE = "telefonia"
    PRINTER = "impresion"
    OTHER = "otro"

class TicketUpdate(Document):
    ticket_id: str
    update_type: str  # comment, status_change, assignment, etc.
    description: str
    created_by: str
    created_at: datetime = Field(default_factory=datetime.utcnow)
    attachments: List[str] = []  # File paths
    
    class Settings:
        name = "ticket_updates"

class ITTicket(Document):
    # Información básica del ticket
    ticket_number: str = Field(..., unique=True)
    title: str
    description: str
    ticket_type: TicketType
    category: TicketCategory
    priority: TicketPriority = TicketPriority.MEDIUM
    status: TicketStatus = TicketStatus.NEW
    
    # Información del solicitante
    requester_id: str  # Employee ID
    requester_name: str
    requester_email: str
    requester_phone: Optional[str] = None
    requester_department: str
    
    # Información de asignación
    assigned_to: Optional[str] = None  # IT Staff ID
    assigned_team: Optional[str] = None
    
    # Información de activos relacionados
    related_assets: List[str] = []  # Asset codes
    
    # Fechas importantes
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    due_date: Optional[datetime] = None
    resolved_at: Optional[datetime] = None
    closed_at: Optional[datetime] = None
    
    # Resolución
    resolution: Optional[str] = None
    resolution_time_minutes: Optional[int] = None
    customer_satisfaction: Optional[int] = None  # 1-5 rating
    
    # SLA y métricas
    sla_target_minutes: Optional[int] = None
    first_response_at: Optional[datetime] = None
    escalated: bool = False
    escalation_reason: Optional[str] = None
    
    # Archivos adjuntos
    attachments: List[str] = []
    
    # Información adicional
    tags: List[str] = []
    custom_fields: Dict[str, Any] = {}
    
    class Settings:
        name = "it_tickets"
        indexes = [
            "ticket_number",
            "status",
            "priority",
            "requester_id",
            "assigned_to",
            "created_at"
        ]
