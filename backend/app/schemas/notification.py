from pydantic import BaseModel, Field, validator
from typing import Optional, List, Dict, Any
from datetime import datetime
from enum import Enum

# Importar enums del modelo
from app.models.notification import (
    NotificationType, 
    NotificationCategory, 
    NotificationPriority,
    NotificationStatus,
    NotificationAction
)

# Esquemas base para crear notificaciones
class NotificationCreateRequest(BaseModel):
    user_id: str = Field(..., description="ID del usuario destinatario")
    title: str = Field(..., min_length=1, max_length=200, description="Título de la notificación")
    message: str = Field(..., min_length=1, max_length=1000, description="Mensaje de la notificación")
    
    type: NotificationType = Field(default=NotificationType.INFO)
    category: NotificationCategory = Field(default=NotificationCategory.GENERAL)
    priority: NotificationPriority = Field(default=NotificationPriority.MEDIUM)
    
    icon: Optional[str] = None
    image_url: Optional[str] = None
    actions: List[NotificationAction] = []
    
    context: Dict[str, Any] = {}
    source_module: Optional[str] = None
    source_action: Optional[str] = None
    expires_at: Optional[datetime] = None

class NotificationBulkCreateRequest(BaseModel):
    user_ids: List[str] = Field(..., min_items=1, description="IDs de los usuarios destinatarios")
    title: str = Field(..., min_length=1, max_length=200, description="Título de la notificación")
    message: str = Field(..., min_length=1, max_length=1000, description="Mensaje de la notificación")
    
    type: NotificationType = Field(default=NotificationType.INFO)
    category: NotificationCategory = Field(default=NotificationCategory.GENERAL)
    priority: NotificationPriority = Field(default=NotificationPriority.MEDIUM)
    
    icon: Optional[str] = None
    image_url: Optional[str] = None
    actions: List[NotificationAction] = []
    
    context: Dict[str, Any] = {}
    source_module: Optional[str] = None
    source_action: Optional[str] = None
    expires_at: Optional[datetime] = None

# Esquemas para actualizar notificaciones
class NotificationUpdateRequest(BaseModel):
    status: Optional[NotificationStatus] = None
    read_at: Optional[datetime] = None
    archived_at: Optional[datetime] = None

class NotificationMarkAsReadRequest(BaseModel):
    notification_ids: List[str] = Field(..., min_items=1, description="IDs de las notificaciones a marcar como leídas")

class NotificationMarkAsArchivedRequest(BaseModel):
    notification_ids: List[str] = Field(..., min_items=1, description="IDs de las notificaciones a archivar")

# Esquemas de respuesta
class NotificationResponse(BaseModel):
    notification_id: str
    user_id: str
    user_email: str
    title: str
    message: str
    type: NotificationType
    category: NotificationCategory
    priority: NotificationPriority
    status: NotificationStatus
    created_at: datetime
    read_at: Optional[datetime] = None
    archived_at: Optional[datetime] = None
    expires_at: Optional[datetime] = None
    icon: Optional[str] = None
    image_url: Optional[str] = None
    actions: List[NotificationAction] = []
    context: Dict[str, Any] = {}
    source_module: Optional[str] = None
    source_action: Optional[str] = None

class NotificationListResponse(BaseModel):
    notifications: List[NotificationResponse]
    total: int
    unread_count: int
    page: int
    per_page: int
    total_pages: int

class NotificationStatsResponse(BaseModel):
    total_notifications: int
    unread_count: int
    read_count: int
    archived_count: int
    by_category: Dict[str, int]
    by_type: Dict[str, int]
    by_priority: Dict[str, int]

# Esquemas para configuración de notificaciones
class NotificationSettingsUpdateRequest(BaseModel):
    categories_enabled: Optional[Dict[str, bool]] = None
    types_enabled: Optional[Dict[str, bool]] = None
    priorities_enabled: Optional[Dict[str, bool]] = None
    push_enabled: Optional[bool] = None
    email_enabled: Optional[bool] = None
    browser_enabled: Optional[bool] = None
    quiet_hours_enabled: Optional[bool] = None
    quiet_hours_start: Optional[str] = None
    quiet_hours_end: Optional[str] = None
    
    @validator('quiet_hours_start', 'quiet_hours_end')
    def validate_time_format(cls, v):
        if v is not None:
            try:
                # Validar formato HH:MM
                hours, minutes = v.split(':')
                if not (0 <= int(hours) <= 23 and 0 <= int(minutes) <= 59):
                    raise ValueError("Invalid time format")
            except ValueError:
                raise ValueError("Time must be in HH:MM format")
        return v

class NotificationSettingsResponse(BaseModel):
    user_id: str
    user_email: str
    categories_enabled: Dict[str, bool]
    types_enabled: Dict[str, bool]
    priorities_enabled: Dict[str, bool]
    push_enabled: bool
    email_enabled: bool
    browser_enabled: bool
    quiet_hours_enabled: bool
    quiet_hours_start: Optional[str]
    quiet_hours_end: Optional[str]
    created_at: datetime
    updated_at: datetime

# Esquemas para filtros de consulta
class NotificationFilters(BaseModel):
    status: Optional[NotificationStatus] = None
    category: Optional[NotificationCategory] = None
    type: Optional[NotificationType] = None
    priority: Optional[NotificationPriority] = None
    date_from: Optional[datetime] = None
    date_to: Optional[datetime] = None
    source_module: Optional[str] = None
    page: int = Field(default=1, ge=1)
    per_page: int = Field(default=20, ge=1, le=100)
    include_archived: bool = Field(default=False)
    include_expired: bool = Field(default=False)
