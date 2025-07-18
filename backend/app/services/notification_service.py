from typing import List, Optional, Dict, Any
from datetime import datetime, timedelta

from app.models.notification import (
    Notification, 
    NotificationSettings, 
    NotificationType, 
    NotificationCategory, 
    NotificationPriority,
    NotificationStatus,
    NotificationAction
)
from app.schemas.notification import (
    NotificationCreateRequest,
    NotificationBulkCreateRequest,
    NotificationUpdateRequest,
    NotificationFilters,
    NotificationSettingsUpdateRequest,
    NotificationStatsResponse
)
from app.models.user import User
import uuid
import logging

logger = logging.getLogger(__name__)

class NotificationService:
    """Servicio para gestionar notificaciones"""
    
    @staticmethod
    async def create_notification(
        request: NotificationCreateRequest,
        user_email: Optional[str] = None
    ) -> Notification:
        """Crear una nueva notificación"""
        
        # Obtener email del usuario si no se proporciona
        if not user_email:
            user = await User.get(request.user_id)
            if not user:
                raise ValueError(f"Usuario no encontrado: {request.user_id}")
            user_email = user.email
        
        # Verificar configuración de notificaciones del usuario
        settings = await NotificationService.get_user_settings(request.user_id)
        if not NotificationService._should_send_notification(request, settings):
            logger.info(f"Notificación omitida por configuración del usuario: {request.user_id}")
            return None
        
        # Crear notificación
        notification = Notification(
            notification_id=str(uuid.uuid4()),
            user_id=request.user_id,
            user_email=user_email,
            title=request.title,
            message=request.message,
            type=request.type,
            category=request.category,
            priority=request.priority,
            icon=request.icon,
            image_url=request.image_url,
            actions=request.actions,
            context=request.context,
            source_module=request.source_module,
            source_action=request.source_action,
            expires_at=request.expires_at
        )
        
        await notification.save()
        
        # TODO: Enviar notificación push/email si está configurado
        await NotificationService._send_real_time_notification(notification)
        
        return notification
    
    @staticmethod
    async def create_bulk_notifications(
        request: NotificationBulkCreateRequest
    ) -> List[Notification]:
        """Crear múltiples notificaciones"""
        
        notifications = []
        
        for user_id in request.user_ids:
            try:
                # Obtener email del usuario
                user = await User.get(user_id)
                if not user:
                    logger.warning(f"Usuario no encontrado: {user_id}")
                    continue
                
                # Crear request individual
                individual_request = NotificationCreateRequest(
                    user_id=user_id,
                    title=request.title,
                    message=request.message,
                    type=request.type,
                    category=request.category,
                    priority=request.priority,
                    icon=request.icon,
                    image_url=request.image_url,
                    actions=request.actions,
                    context=request.context,
                    source_module=request.source_module,
                    source_action=request.source_action,
                    expires_at=request.expires_at
                )
                
                # Crear notificación individual
                notification = await NotificationService.create_notification(
                    individual_request, 
                    user.email
                )
                
                if notification:
                    notifications.append(notification)
                    
            except Exception as e:
                logger.error(f"Error creando notificación para usuario {user_id}: {str(e)}")
                continue
        
        return notifications
    
    @staticmethod
    async def get_user_notifications(
        user_id: str,
        filters: NotificationFilters
    ) -> tuple[List[Notification], int]:
        """Obtener notificaciones de un usuario con filtros"""
        
        query = {"user_id": user_id}
        
        # Aplicar filtros
        if filters.status:
            query["status"] = filters.status
        
        if filters.category:
            query["category"] = filters.category
        
        if filters.type:
            query["type"] = filters.type
        
        if filters.priority:
            query["priority"] = filters.priority
        
        if filters.source_module:
            query["source_module"] = filters.source_module
        
        if filters.date_from or filters.date_to:
            date_filter = {}
            if filters.date_from:
                date_filter["$gte"] = filters.date_from
            if filters.date_to:
                date_filter["$lte"] = filters.date_to
            query["created_at"] = date_filter
        
        # Excluir archivadas por defecto
        if not filters.include_archived:
            query["status"] = {"$ne": NotificationStatus.ARCHIVED}
        
        # Excluir expiradas por defecto
        if not filters.include_expired:
            query["$or"] = [
                {"expires_at": None},
                {"expires_at": {"$gt": datetime.utcnow()}}
            ]
        
        # Contar total
        total = await Notification.find(query).count()
        
        # Obtener notificaciones paginadas
        notifications = await Notification.find(query) \
            .sort([("created_at", -1)]) \
            .skip((filters.page - 1) * filters.per_page) \
            .limit(filters.per_page) \
            .to_list()
        
        return notifications, total
    
    @staticmethod
    async def get_notification_by_id(notification_id: str) -> Optional[Notification]:
        """Obtener notificación por ID"""
        return await Notification.find_one({"notification_id": notification_id})
    
    @staticmethod
    async def update_notification(
        notification_id: str,
        request: NotificationUpdateRequest
    ) -> Optional[Notification]:
        """Actualizar notificación"""
        
        notification = await NotificationService.get_notification_by_id(notification_id)
        if not notification:
            return None
        
        update_data = {}
        
        if request.status:
            update_data["status"] = request.status
            
            if request.status == NotificationStatus.READ and not notification.read_at:
                update_data["read_at"] = datetime.utcnow()
            
            if request.status == NotificationStatus.ARCHIVED and not notification.archived_at:
                update_data["archived_at"] = datetime.utcnow()
        
        if request.read_at:
            update_data["read_at"] = request.read_at
            if notification.status == NotificationStatus.UNREAD:
                update_data["status"] = NotificationStatus.READ
        
        if request.archived_at:
            update_data["archived_at"] = request.archived_at
            update_data["status"] = NotificationStatus.ARCHIVED
        
        if update_data:
            await notification.update({"$set": update_data})
        
        return notification
    
    @staticmethod
    async def mark_as_read(user_id: str, notification_ids: List[str]) -> int:
        """Marcar notificaciones como leídas"""
        
        result = await Notification.find({
            "user_id": user_id,
            "notification_id": {"$in": notification_ids},
            "status": NotificationStatus.UNREAD
        }).update_many({
            "$set": {
                "status": NotificationStatus.READ,
                "read_at": datetime.utcnow()
            }
        })
        
        return result.modified_count
    
    @staticmethod
    async def mark_as_archived(user_id: str, notification_ids: List[str]) -> int:
        """Marcar notificaciones como archivadas"""
        
        result = await Notification.find({
            "user_id": user_id,
            "notification_id": {"$in": notification_ids}
        }).update_many({
            "$set": {
                "status": NotificationStatus.ARCHIVED,
                "archived_at": datetime.utcnow()
            }
        })
        
        return result.modified_count
    
    @staticmethod
    async def delete_notification(notification_id: str) -> bool:
        """Eliminar notificación"""
        
        notification = await NotificationService.get_notification_by_id(notification_id)
        if not notification:
            return False
        
        await notification.delete()
        return True
    
    @staticmethod
    async def get_notification_stats(user_id: str) -> NotificationStatsResponse:
        """Obtener estadísticas de notificaciones del usuario"""
        
        # Contar por estado
        total_notifications = await Notification.find({"user_id": user_id}).count()
        unread_count = await Notification.find({
            "user_id": user_id,
            "status": NotificationStatus.UNREAD
        }).count()
        read_count = await Notification.find({
            "user_id": user_id,
            "status": NotificationStatus.READ
        }).count()
        archived_count = await Notification.find({
            "user_id": user_id,
            "status": NotificationStatus.ARCHIVED
        }).count()
        
        # Contar por categoría
        by_category = {}
        for category in NotificationCategory:
            count = await Notification.find({
                "user_id": user_id,
                "category": category
            }).count()
            by_category[category.value] = count
        
        # Contar por tipo
        by_type = {}
        for type in NotificationType:
            count = await Notification.find({
                "user_id": user_id,
                "type": type
            }).count()
            by_type[type.value] = count
        
        # Contar por prioridad
        by_priority = {}
        for priority in NotificationPriority:
            count = await Notification.find({
                "user_id": user_id,
                "priority": priority
            }).count()
            by_priority[priority.value] = count
        
        return NotificationStatsResponse(
            total_notifications=total_notifications,
            unread_count=unread_count,
            read_count=read_count,
            archived_count=archived_count,
            by_category=by_category,
            by_type=by_type,
            by_priority=by_priority
        )
    
    @staticmethod
    async def get_user_settings(user_id: str) -> NotificationSettings:
        """Obtener configuración de notificaciones del usuario"""
        
        settings = await NotificationSettings.find_one({"user_id": user_id})
        
        if not settings:
            # Crear configuración por defecto
            user = await User.get(user_id)
            if not user:
                raise ValueError(f"Usuario no encontrado: {user_id}")
            
            settings = NotificationSettings(
                user_id=user_id,
                user_email=user.email
            )
            await settings.save()
        
        return settings
    
    @staticmethod
    async def update_user_settings(
        user_id: str,
        request: NotificationSettingsUpdateRequest
    ) -> NotificationSettings:
        """Actualizar configuración de notificaciones del usuario"""
        
        settings = await NotificationService.get_user_settings(user_id)
        
        update_data = {"updated_at": datetime.utcnow()}
        
        if request.categories_enabled is not None:
            update_data["categories_enabled"] = request.categories_enabled
        
        if request.types_enabled is not None:
            update_data["types_enabled"] = request.types_enabled
        
        if request.priorities_enabled is not None:
            update_data["priorities_enabled"] = request.priorities_enabled
        
        if request.push_enabled is not None:
            update_data["push_enabled"] = request.push_enabled
        
        if request.email_enabled is not None:
            update_data["email_enabled"] = request.email_enabled
        
        if request.browser_enabled is not None:
            update_data["browser_enabled"] = request.browser_enabled
        
        if request.quiet_hours_enabled is not None:
            update_data["quiet_hours_enabled"] = request.quiet_hours_enabled
        
        if request.quiet_hours_start is not None:
            update_data["quiet_hours_start"] = request.quiet_hours_start
        
        if request.quiet_hours_end is not None:
            update_data["quiet_hours_end"] = request.quiet_hours_end
        
        await settings.update({"$set": update_data})
        
        return settings
    
    @staticmethod
    async def clean_expired_notifications() -> int:
        """Limpiar notificaciones expiradas"""
        
        result = await Notification.find({
            "expires_at": {"$lt": datetime.utcnow()}
        }).delete_many()
        
        return result.deleted_count
    
    @staticmethod
    def _should_send_notification(
        request: NotificationCreateRequest,
        settings: NotificationSettings
    ) -> bool:
        """Verificar si se debe enviar la notificación según configuración del usuario"""
        
        # Verificar categoría
        if not settings.categories_enabled.get(request.category.value, True):
            return False
        
        # Verificar tipo
        if not settings.types_enabled.get(request.type.value, True):
            return False
        
        # Verificar prioridad
        if not settings.priorities_enabled.get(request.priority.value, True):
            return False
        
        # Verificar horarios de silencio
        if settings.quiet_hours_enabled and settings.quiet_hours_start and settings.quiet_hours_end:
            current_time = datetime.utcnow().strftime("%H:%M")
            if settings.quiet_hours_start <= current_time <= settings.quiet_hours_end:
                return False
        
        return True
    
    @staticmethod
    async def _send_real_time_notification(notification: Notification):
        """Enviar notificación en tiempo real (WebSocket, push, etc.)"""
        
        # TODO: Implementar WebSocket para notificaciones en tiempo real
        # TODO: Implementar push notifications
        # TODO: Implementar email notifications
        
        logger.info(f"Notificación enviada: {notification.notification_id}")
        pass
    
    @staticmethod
    async def create_system_notification(
        user_id: str,
        title: str,
        message: str,
        type: NotificationType = NotificationType.INFO,
        priority: NotificationPriority = NotificationPriority.MEDIUM
    ) -> Notification:
        """Crear notificación del sistema"""
        
        request = NotificationCreateRequest(
            user_id=user_id,
            title=title,
            message=message,
            type=type,
            category=NotificationCategory.SYSTEM,
            priority=priority,
            source_module="system",
            source_action="system_notification"
        )
        
        return await NotificationService.create_notification(request)
    
    @staticmethod
    async def create_procurement_notification(
        user_id: str,
        title: str,
        message: str,
        type: NotificationType = NotificationType.INFO,
        priority: NotificationPriority = NotificationPriority.MEDIUM,
        context: Dict[str, Any] = None
    ) -> Notification:
        """Crear notificación de compras"""
        
        request = NotificationCreateRequest(
            user_id=user_id,
            title=title,
            message=message,
            type=type,
            category=NotificationCategory.PROCUREMENT,
            priority=priority,
            source_module="procurement",
            context=context or {}
        )
        
        return await NotificationService.create_notification(request)
    
    @staticmethod
    async def create_inventory_notification(
        user_id: str,
        title: str,
        message: str,
        type: NotificationType = NotificationType.INFO,
        priority: NotificationPriority = NotificationPriority.MEDIUM,
        context: Dict[str, Any] = None
    ) -> Notification:
        """Crear notificación de inventario"""
        
        request = NotificationCreateRequest(
            user_id=user_id,
            title=title,
            message=message,
            type=type,
            category=NotificationCategory.INVENTORY,
            priority=priority,
            source_module="inventory",
            context=context or {}
        )
        
        return await NotificationService.create_notification(request)
