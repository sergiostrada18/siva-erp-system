from beanie import Document
from pydantic import Field
from typing import Optional, Dict, Any
from datetime import datetime
from enum import Enum

class ActionType(str, Enum):
    # Autenticación
    LOGIN = "login"
    LOGOUT = "logout"
    LOGIN_FAILED = "login_failed"
    
    # Empleados
    EMPLOYEE_CREATE = "employee_create"
    EMPLOYEE_UPDATE = "employee_update"
    EMPLOYEE_DELETE = "employee_delete"
    EMPLOYEE_VIEW = "employee_view"
    
    # Activos
    ASSET_CREATE = "asset_create"
    ASSET_UPDATE = "asset_update"
    ASSET_DELETE = "asset_delete"
    ASSET_VIEW = "asset_view"
    ASSET_ASSIGN = "asset_assign"
    ASSET_UNASSIGN = "asset_unassign"
    ASSET_PHOTO_UPLOAD = "asset_photo_upload"
    ASSET_PHOTO_DELETE = "asset_photo_delete"
    ASSET_PHOTO_UPDATE = "asset_photo_update"
    
    # Resguardos
    CUSTODY_CREATE = "custody_create"
    CUSTODY_UPDATE = "custody_update"
    CUSTODY_RETURN = "custody_return"
    CUSTODY_PARTIAL_RETURN = "custody_partial_return"
    CUSTODY_VIEW = "custody_view"
    
    # Archivos
    FILE_UPLOAD = "file_upload"
    FILE_DOWNLOAD = "file_download"
    FILE_DELETE = "file_delete"
    FILE_UPDATE = "file_update"
    
    # Compras (Procurement)
    SUPPLIER_CREATE = "supplier_create"
    SUPPLIER_UPDATE = "supplier_update"
    SUPPLIER_DELETE = "supplier_delete"
    SUPPLIER_VIEW = "supplier_view"
    
    QUOTATION_CREATE = "quotation_create"
    QUOTATION_UPDATE = "quotation_update"
    QUOTATION_DELETE = "quotation_delete"
    QUOTATION_VIEW = "quotation_view"
    
    REQUISITION_CREATE = "requisition_create"
    REQUISITION_UPDATE = "requisition_update"
    REQUISITION_DELETE = "requisition_delete"
    REQUISITION_VIEW = "requisition_view"
    REQUISITION_APPROVE = "requisition_approve"
    REQUISITION_REJECT = "requisition_reject"
    
    # Sistema
    SYSTEM_BACKUP = "system_backup"
    SYSTEM_RESTORE = "system_restore"
    SETTINGS_UPDATE = "settings_update"
    
    # Acciones genéricas
    CREATE = "create"
    UPDATE = "update"
    DELETE = "delete"
    VIEW = "view"

class LogLevel(str, Enum):
    INFO = "info"
    WARNING = "warning"
    ERROR = "error"
    CRITICAL = "critical"

class AuditLog(Document):
    # Información de la acción
    action_type: ActionType
    action_description: str
    level: LogLevel = LogLevel.INFO
    
    # Usuario que realizó la acción
    user_id: Optional[str] = None
    user_email: Optional[str] = None
    user_name: Optional[str] = None
    
    # Información de la sesión
    session_id: Optional[str] = None
    ip_address: Optional[str] = None
    user_agent: Optional[str] = None
    
    # Detalles del recurso afectado
    resource_type: Optional[str] = None  # "employee", "asset", "custody", etc.
    resource_id: Optional[str] = None    # ID del recurso afectado
    resource_name: Optional[str] = None  # Nombre/descripción del recurso
    
    # Datos adicionales
    old_values: Optional[Dict[str, Any]] = None  # Valores anteriores (para updates)
    new_values: Optional[Dict[str, Any]] = None  # Valores nuevos (para updates)
    metadata: Optional[Dict[str, Any]] = None    # Información adicional
    
    # Información temporal
    timestamp: datetime = Field(default_factory=datetime.utcnow)
    
    # Información de resultado
    success: bool = True
    error_message: Optional[str] = None
    
    class Settings:
        name = "audit_logs"
        indexes = [
            "timestamp",
            "action_type",
            "user_id",
            "resource_type",
            "level"
        ]
