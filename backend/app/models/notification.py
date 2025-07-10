from beanie import Document
from pydantic import BaseModel, Field
from typing import Optional, List, Dict, Any
from datetime import datetime
from enum import Enum

class NotificationType(str, Enum):
    INFO = "info"
    WARNING = "warning"
    ERROR = "error"
    SUCCESS = "success"
    URGENT = "urgent"

class NotificationCategory(str, Enum):
    SYSTEM = "system"
    PROCUREMENT = "procurement"
    INVENTORY = "inventory"
    HR = "hr"
    IT = "it"
    FINANCE = "finance"
    GENERAL = "general"

class NotificationPriority(str, Enum):
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"
    URGENT = "urgent"

class NotificationStatus(str, Enum):
    UNREAD = "unread"
    READ = "read"
    ARCHIVED = "archived"

class NotificationAction(BaseModel):
    label: str
    action_type: str  # "navigate", "api_call", "external_link"
    action_data: Dict[str, Any]
    icon: Optional[str] = None

class Notification(Document):
    notification_id: str = Field(..., description="ID único de la notificación")
    
    # Información del destinatario
    user_id: str = Field(..., description="ID del usuario destinatario")
    user_email: str = Field(..., description="Email del usuario destinatario")
    
    # Contenido de la notificación
    title: str = Field(..., description="Título de la notificación")
    message: str = Field(..., description="Mensaje de la notificación")
    
    # Clasificación
    type: NotificationType = Field(default=NotificationType.INFO)
    category: NotificationCategory = Field(default=NotificationCategory.GENERAL)
    priority: NotificationPriority = Field(default=NotificationPriority.MEDIUM)
    
    # Estado
    status: NotificationStatus = Field(default=NotificationStatus.UNREAD)
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    read_at: Optional[datetime] = None
    archived_at: Optional[datetime] = None
    expires_at: Optional[datetime] = None
    
    # Contenido adicional
    icon: Optional[str] = None
    image_url: Optional[str] = None
    actions: List[NotificationAction] = []
    
    # Contexto
    context: Dict[str, Any] = {}
    source_module: Optional[str] = None
    source_action: Optional[str] = None
    
    class Settings:
        name = "notifications"
        indexes = [
            "user_id",
            "status",
            "category",
            "priority",
            "created_at",
            [("user_id", 1), ("status", 1)],
            [("user_id", 1), ("category", 1)],
            [("created_at", -1)],
        ]

# Modelo para configuración de notificaciones por usuario
class NotificationSettings(Document):
    user_id: str = Field(..., description="ID del usuario")
    user_email: str = Field(..., description="Email del usuario")
    
    # Configuración por categoría
    categories_enabled: Dict[str, bool] = Field(default={
        "system": True,
        "procurement": True,
        "inventory": True,
        "hr": True,
        "it": True,
        "finance": True,
        "general": True
    })
    
    # Configuración por tipo
    types_enabled: Dict[str, bool] = Field(default={
        "info": True,
        "warning": True,
        "error": True,
        "success": True,
        "urgent": True
    })
    
    # Configuración por prioridad
    priorities_enabled: Dict[str, bool] = Field(default={
        "low": True,
        "medium": True,
        "high": True,
        "urgent": True
    })
    
    # Configuración de entrega
    push_enabled: bool = Field(default=True)
    email_enabled: bool = Field(default=False)
    browser_enabled: bool = Field(default=True)
    
    # Horarios
    quiet_hours_enabled: bool = Field(default=False)
    quiet_hours_start: Optional[str] = None  # "22:00"
    quiet_hours_end: Optional[str] = None    # "08:00"
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "notification_settings"
        indexes = ["user_id", "user_email"]
