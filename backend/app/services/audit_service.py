"""
Servicio para manejo de logs de auditoría
"""
from typing import Optional, Dict, Any
from fastapi import Request
from app.models.audit_log import AuditLog, ActionType, LogLevel
from app.models.user import User
import uuid
from datetime import datetime

class AuditService:
    
    @staticmethod
    async def log_action(
        action_type: ActionType,
        description: str,
        user: Optional[User] = None,
        request: Optional[Request] = None,
        resource_type: Optional[str] = None,
        resource_id: Optional[str] = None,
        resource_name: Optional[str] = None,
        old_values: Optional[Dict[str, Any]] = None,
        new_values: Optional[Dict[str, Any]] = None,
        metadata: Optional[Dict[str, Any]] = None,
        level: LogLevel = LogLevel.INFO,
        success: bool = True,
        error_message: Optional[str] = None
    ) -> AuditLog:
        """
        Crear un registro de auditoría
        """
        # Información del usuario
        user_id = str(user.id) if user else None
        user_email = user.email if user else None
        user_name = getattr(user, 'full_name', user.email) if user else None
        
        # Información de la petición
        ip_address = None
        user_agent = None
        if request:
            ip_address = request.client.host if request.client else None
            user_agent = request.headers.get("user-agent")
        
        # Crear el log
        audit_log = AuditLog(
            action_type=action_type,
            action_description=description,
            level=level,
            user_id=user_id,
            user_email=user_email,
            user_name=user_name,
            ip_address=ip_address,
            user_agent=user_agent,
            resource_type=resource_type,
            resource_id=resource_id,
            resource_name=resource_name,
            old_values=old_values,
            new_values=new_values,
            metadata=metadata,
            success=success,
            error_message=error_message,
            timestamp=datetime.utcnow()
        )
        
        await audit_log.insert()
        return audit_log
    
    @staticmethod
    async def log_login(
        user: User,
        request: Optional[Request] = None,
        success: bool = True,
        error_message: Optional[str] = None
    ):
        """Log de inicio de sesión"""
        action_type = ActionType.LOGIN if success else ActionType.LOGIN_FAILED
        description = f"Usuario {user.email} {'inició sesión exitosamente' if success else 'falló al iniciar sesión'}"
        level = LogLevel.INFO if success else LogLevel.WARNING
        
        return await AuditService.log_action(
            action_type=action_type,
            description=description,
            user=user if success else None,
            request=request,
            level=level,
            success=success,
            error_message=error_message
        )
    
    @staticmethod
    async def log_logout(user: User, request: Optional[Request] = None):
        """Log de cierre de sesión"""
        return await AuditService.log_action(
            action_type=ActionType.LOGOUT,
            description=f"Usuario {user.email} cerró sesión",
            user=user,
            request=request
        )
    
    @staticmethod
    async def log_employee_action(
        action_type: ActionType,
        employee_id: str,
        employee_name: str,
        user: User,
        request: Optional[Request] = None,
        old_values: Optional[Dict[str, Any]] = None,
        new_values: Optional[Dict[str, Any]] = None
    ):
        """Log de acciones sobre empleados"""
        action_descriptions = {
            ActionType.EMPLOYEE_CREATE: f"Empleado '{employee_name}' creado",
            ActionType.EMPLOYEE_UPDATE: f"Empleado '{employee_name}' actualizado",
            ActionType.EMPLOYEE_DELETE: f"Empleado '{employee_name}' eliminado",
            ActionType.EMPLOYEE_VIEW: f"Empleado '{employee_name}' consultado"
        }
        
        return await AuditService.log_action(
            action_type=action_type,
            description=action_descriptions.get(action_type, f"Acción {action_type} en empleado"),
            user=user,
            request=request,
            resource_type="employee",
            resource_id=employee_id,
            resource_name=employee_name,
            old_values=old_values,
            new_values=new_values
        )
    
    @staticmethod
    async def log_asset_action(
        action_type: ActionType,
        asset_code: str,
        asset_name: str,
        user: User,
        request: Optional[Request] = None,
        old_values: Optional[Dict[str, Any]] = None,
        new_values: Optional[Dict[str, Any]] = None
    ):
        """Log de acciones sobre activos"""
        action_descriptions = {
            ActionType.ASSET_CREATE: f"Activo '{asset_name}' ({asset_code}) creado",
            ActionType.ASSET_UPDATE: f"Activo '{asset_name}' ({asset_code}) actualizado",
            ActionType.ASSET_DELETE: f"Activo '{asset_name}' ({asset_code}) eliminado",
            ActionType.ASSET_VIEW: f"Activo '{asset_name}' ({asset_code}) consultado"
        }
        
        return await AuditService.log_action(
            action_type=action_type,
            description=action_descriptions.get(action_type, f"Acción {action_type} en activo"),
            user=user,
            request=request,
            resource_type="asset",
            resource_id=asset_code,
            resource_name=asset_name,
            old_values=old_values,
            new_values=new_values
        )
    
    @staticmethod
    async def log_custody_action(
        action_type: ActionType,
        custody_id: str,
        employee_name: str,
        user: User,
        request: Optional[Request] = None,
        asset_codes: Optional[list] = None,
        metadata: Optional[Dict[str, Any]] = None
    ):
        """Log de acciones sobre resguardos"""
        action_descriptions = {
            ActionType.CUSTODY_CREATE: f"Resguardo {custody_id} creado para {employee_name}",
            ActionType.CUSTODY_RETURN: f"Resguardo {custody_id} devuelto por {employee_name}",
            ActionType.CUSTODY_PARTIAL_RETURN: f"Devolución parcial del resguardo {custody_id} de {employee_name}",
            ActionType.CUSTODY_VIEW: f"Resguardo {custody_id} consultado"
        }
        
        return await AuditService.log_action(
            action_type=action_type,
            description=action_descriptions.get(action_type, f"Acción {action_type} en resguardo"),
            user=user,
            request=request,
            resource_type="custody",
            resource_id=custody_id,
            resource_name=f"Resguardo de {employee_name}",
            metadata={
                "asset_codes": asset_codes,
                **(metadata or {})
            }
        )
    
    @staticmethod
    async def log_file_action(
        action_type: ActionType,
        filename: str,
        employee_id: str,
        user: User,
        request: Optional[Request] = None,
        metadata: Optional[Dict[str, Any]] = None
    ):
        """Log de acciones sobre archivos"""
        action_descriptions = {
            ActionType.FILE_UPLOAD: f"Archivo '{filename}' subido al expediente del empleado {employee_id}",
            ActionType.FILE_DOWNLOAD: f"Archivo '{filename}' descargado del expediente del empleado {employee_id}",
            ActionType.FILE_DELETE: f"Archivo '{filename}' eliminado del expediente del empleado {employee_id}",
            ActionType.FILE_UPDATE: f"Archivo '{filename}' actualizado en el expediente del empleado {employee_id}"
        }
        
        return await AuditService.log_action(
            action_type=action_type,
            description=action_descriptions.get(action_type, f"Acción {action_type} en archivo"),
            user=user,
            request=request,
            resource_type="file",
            resource_id=f"{employee_id}/{filename}",
            resource_name=filename,
            metadata=metadata
        )
