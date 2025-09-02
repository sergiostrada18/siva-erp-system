from beanie import Document
from pydantic import Field
from typing import Optional, List, Dict, Any
from datetime import datetime, date
from enum import Enum

class TaskPriority(str, Enum):
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"
    CRITICAL = "critical"

class TaskStatus(str, Enum):
    PENDING = "pending"
    IN_PROGRESS = "in_progress"
    COMPLETED = "completed"
    CANCELLED = "cancelled"
    OVERDUE = "overdue"

class EscalationLevel(str, Enum):
    SUPERVISOR = "supervisor"
    MANAGEMENT = "management"
    EXECUTIVE = "executive"

class ApprovalStatus(str, Enum):
    PENDING = "pending"
    APPROVED = "approved"
    REJECTED = "rejected"

class Task(Document):
    task_id: str = Field(..., description="Código único de la tarea")
    title: str = Field(..., min_length=1, max_length=200)
    description: Optional[str] = None
    
    # Asignación y responsabilidad
    assigned_to: str = Field(..., description="ID del empleado asignado")
    created_by: str = Field(..., description="ID del empleado que creó la tarea")
    department: Optional[str] = None
    
    # Fechas y tiempo
    due_date: datetime = Field(..., description="Fecha límite")
    start_date: Optional[datetime] = None
    completion_date: Optional[datetime] = None
    
    # Estado y prioridad
    status: TaskStatus = TaskStatus.PENDING
    priority: TaskPriority = TaskPriority.MEDIUM
    progress_percentage: int = Field(default=0, ge=0, le=100)
    
    # Escalación
    escalation_level: EscalationLevel = EscalationLevel.SUPERVISOR
    escalated_at: Optional[datetime] = None
    escalated_to: Optional[str] = None
    
    # Aprobación
    requires_approval: bool = False
    approval_status: Optional[ApprovalStatus] = None
    approved_by: Optional[str] = None
    approval_date: Optional[datetime] = None
    
    # Metadatos adicionales
    tags: List[str] = Field(default_factory=list)
    attachments: List[str] = Field(default_factory=list)
    comments: List[Dict[str, Any]] = Field(default_factory=list)
    
    # Auditoría
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "tasks"
        indexes = [
            "task_id",
            "assigned_to",
            "status",
            "due_date",
            "priority",
            "escalation_level"
        ]

class TaskEscalation(Document):
    task_id: str
    from_level: EscalationLevel
    to_level: EscalationLevel
    escalated_by: str
    escalated_to: str
    reason: str
    escalation_date: datetime = Field(default_factory=datetime.utcnow)
    resolved: bool = False
    resolution_date: Optional[datetime] = None
    
    class Settings:
        name = "task_escalations"

class TaskTemplate(Document):
    template_id: str = Field(..., description="ID único del template")
    name: str
    description: Optional[str] = None
    default_priority: TaskPriority = TaskPriority.MEDIUM
    estimated_duration_hours: int = 8
    requires_approval: bool = False
    department: Optional[str] = None
    checklist_items: List[str] = Field(default_factory=list)
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "task_templates"

class ActivityDashboardMetrics(Document):
    date: date
    department: Optional[str] = None
    
    # Métricas de tareas
    total_tasks: int = 0
    pending_tasks: int = 0
    in_progress_tasks: int = 0
    completed_tasks: int = 0
    overdue_tasks: int = 0
    
    # Métricas de escalación
    escalated_tasks: int = 0
    resolved_escalations: int = 0
    
    # Métricas de aprobación
    pending_approvals: int = 0
    
    # Performance
    average_completion_time_hours: float = 0.0
    on_time_completion_rate: float = 0.0
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "activity_dashboard_metrics"
