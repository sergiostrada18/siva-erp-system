from fastapi import APIRouter, Depends, HTTPException, Query, Path
from typing import List, Optional, Dict, Any
from datetime import datetime

from app.schemas.notification import (
    NotificationCreateRequest,
    NotificationBulkCreateRequest,
    NotificationUpdateRequest,
    NotificationMarkAsReadRequest,
    NotificationMarkAsArchivedRequest,
    NotificationResponse,
    NotificationListResponse,
    NotificationStatsResponse,
    NotificationSettingsUpdateRequest,
    NotificationSettingsResponse,
    NotificationFilters,
    NotificationType,
    NotificationCategory,
    NotificationPriority,
    NotificationStatus
)
from app.services.notification_service import NotificationService
from app.models.user import User
from app.core.security import get_current_user
import logging

logger = logging.getLogger(__name__)

router = APIRouter()

@router.post("/", response_model=NotificationResponse)
async def create_notification(
    request: NotificationCreateRequest,
    current_user: User = Depends(get_current_user)
):
    """Crear una nueva notificación"""
    
    try:
        notification = await NotificationService.create_notification(request)
        
        if not notification:
            raise HTTPException(
                status_code=400,
                detail="No se pudo crear la notificación (posible filtrado por configuración)"
            )
        
        return notification
        
    except ValueError as e:
        raise HTTPException(status_code=400, detail=str(e))
    except Exception as e:
        logger.error(f"Error creando notificación: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

@router.post("/bulk", response_model=List[NotificationResponse])
async def create_bulk_notifications(
    request: NotificationBulkCreateRequest,
    current_user: User = Depends(get_current_user)
):
    """Crear múltiples notificaciones"""
    
    try:
        notifications = await NotificationService.create_bulk_notifications(request)
        return notifications
        
    except Exception as e:
        logger.error(f"Error creando notificaciones masivas: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

@router.get("/", response_model=NotificationListResponse)
async def get_notifications(
    status: Optional[NotificationStatus] = Query(None),
    category: Optional[NotificationCategory] = Query(None),
    type: Optional[NotificationType] = Query(None),
    priority: Optional[NotificationPriority] = Query(None),
    date_from: Optional[datetime] = Query(None),
    date_to: Optional[datetime] = Query(None),
    source_module: Optional[str] = Query(None),
    page: int = Query(1, ge=1),
    per_page: int = Query(20, ge=1, le=100),
    include_archived: bool = Query(False),
    include_expired: bool = Query(False),
    current_user: User = Depends(get_current_user)
):
    """Obtener notificaciones del usuario actual"""
    
    try:
        filters = NotificationFilters(
            status=status,
            category=category,
            type=type,
            priority=priority,
            date_from=date_from,
            date_to=date_to,
            source_module=source_module,
            page=page,
            per_page=per_page,
            include_archived=include_archived,
            include_expired=include_expired
        )
        
        notifications, total = await NotificationService.get_user_notifications(
            str(current_user.id), 
            filters
        )
        
        # Contar no leídas
        unread_count = len([n for n in notifications if n.status == NotificationStatus.UNREAD])
        
        total_pages = (total + per_page - 1) // per_page
        
        return NotificationListResponse(
            notifications=notifications,
            total=total,
            unread_count=unread_count,
            page=page,
            per_page=per_page,
            total_pages=total_pages
        )
        
    except Exception as e:
        logger.error(f"Error obteniendo notificaciones: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

@router.get("/stats", response_model=NotificationStatsResponse)
async def get_notification_stats(
    current_user: User = Depends(get_current_user)
):
    """Obtener estadísticas de notificaciones del usuario"""
    
    try:
        stats = await NotificationService.get_notification_stats(str(current_user.id))
        return stats
        
    except Exception as e:
        logger.error(f"Error obteniendo estadísticas: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

@router.get("/{notification_id}", response_model=NotificationResponse)
async def get_notification(
    notification_id: str = Path(..., description="ID de la notificación"),
    current_user: User = Depends(get_current_user)
):
    """Obtener una notificación específica"""
    
    try:
        notification = await NotificationService.get_notification_by_id(notification_id)
        
        if not notification:
            raise HTTPException(status_code=404, detail="Notificación no encontrada")
        
        # Verificar que pertenece al usuario actual
        if notification.user_id != str(current_user.id):
            raise HTTPException(status_code=403, detail="No tienes permiso para ver esta notificación")
        
        return notification
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error obteniendo notificación: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

@router.put("/{notification_id}", response_model=NotificationResponse)
async def update_notification(
    notification_id: str = Path(..., description="ID de la notificación"),
    request: NotificationUpdateRequest = ...,
    current_user: User = Depends(get_current_user)
):
    """Actualizar una notificación"""
    
    try:
        # Verificar que la notificación existe y pertenece al usuario
        notification = await NotificationService.get_notification_by_id(notification_id)
        
        if not notification:
            raise HTTPException(status_code=404, detail="Notificación no encontrada")
        
        if notification.user_id != str(current_user.id):
            raise HTTPException(status_code=403, detail="No tienes permiso para actualizar esta notificación")
        
        # Actualizar notificación
        updated_notification = await NotificationService.update_notification(
            notification_id,
            request
        )
        
        return updated_notification
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error actualizando notificación: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

@router.delete("/{notification_id}")
async def delete_notification(
    notification_id: str = Path(..., description="ID de la notificación"),
    current_user: User = Depends(get_current_user)
):
    """Eliminar una notificación"""
    
    try:
        # Verificar que la notificación existe y pertenece al usuario
        notification = await NotificationService.get_notification_by_id(notification_id)
        
        if not notification:
            raise HTTPException(status_code=404, detail="Notificación no encontrada")
        
        if notification.user_id != str(current_user.id):
            raise HTTPException(status_code=403, detail="No tienes permiso para eliminar esta notificación")
        
        # Eliminar notificación
        deleted = await NotificationService.delete_notification(notification_id)
        
        if not deleted:
            raise HTTPException(status_code=404, detail="Notificación no encontrada")
        
        return {"message": "Notificación eliminada exitosamente"}
        
    except HTTPException:
        raise
    except Exception as e:
        logger.error(f"Error eliminando notificación: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

@router.post("/mark-as-read")
async def mark_notifications_as_read(
    request: NotificationMarkAsReadRequest,
    current_user: User = Depends(get_current_user)
):
    """Marcar notificaciones como leídas"""
    
    try:
        count = await NotificationService.mark_as_read(
            str(current_user.id),
            request.notification_ids
        )
        
        return {
            "message": f"{count} notificaciones marcadas como leídas",
            "count": count
        }
        
    except Exception as e:
        logger.error(f"Error marcando notificaciones como leídas: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

@router.post("/mark-as-archived")
async def mark_notifications_as_archived(
    request: NotificationMarkAsArchivedRequest,
    current_user: User = Depends(get_current_user)
):
    """Marcar notificaciones como archivadas"""
    
    try:
        count = await NotificationService.mark_as_archived(
            str(current_user.id),
            request.notification_ids
        )
        
        return {
            "message": f"{count} notificaciones archivadas",
            "count": count
        }
        
    except Exception as e:
        logger.error(f"Error archivando notificaciones: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

@router.get("/settings/", response_model=NotificationSettingsResponse)
async def get_notification_settings(
    current_user: User = Depends(get_current_user)
):
    """Obtener configuración de notificaciones del usuario"""
    
    try:
        settings = await NotificationService.get_user_settings(str(current_user.id))
        return settings
        
    except Exception as e:
        logger.error(f"Error obteniendo configuración: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

@router.put("/settings/", response_model=NotificationSettingsResponse)
async def update_notification_settings(
    request: NotificationSettingsUpdateRequest,
    current_user: User = Depends(get_current_user)
):
    """Actualizar configuración de notificaciones del usuario"""
    
    try:
        settings = await NotificationService.update_user_settings(
            str(current_user.id),
            request
        )
        
        return settings
        
    except Exception as e:
        logger.error(f"Error actualizando configuración: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

# Endpoints administrativos (requieren permisos especiales)
@router.post("/admin/cleanup-expired")
async def cleanup_expired_notifications(
    current_user: User = Depends(get_current_user)
):
    """Limpiar notificaciones expiradas (solo admin)"""
    
    # Verificar permisos de admin
    if current_user.role != "admin":
        raise HTTPException(status_code=403, detail="Se requieren permisos de administrador")
    
    try:
        count = await NotificationService.clean_expired_notifications()
        
        return {
            "message": f"{count} notificaciones expiradas eliminadas",
            "count": count
        }
        
    except Exception as e:
        logger.error(f"Error limpiando notificaciones expiradas: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

# Endpoints para módulos específicos
@router.post("/system")
async def create_system_notification(
    request: dict,
    current_user: User = Depends(get_current_user)
):
    """Crear notificación del sistema"""
    
    try:
        notification = await NotificationService.create_system_notification(
            user_id=request["user_id"],
            title=request["title"],
            message=request["message"],
            type=NotificationType(request.get("type", "info")),
            priority=NotificationPriority(request.get("priority", "medium"))
        )
        
        return notification
        
    except Exception as e:
        logger.error(f"Error creando notificación del sistema: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

@router.post("/procurement")
async def create_procurement_notification(
    request: dict,
    current_user: User = Depends(get_current_user)
):
    """Crear notificación de compras"""
    
    try:
        notification = await NotificationService.create_procurement_notification(
            user_id=request["user_id"],
            title=request["title"],
            message=request["message"],
            type=NotificationType(request.get("type", "info")),
            priority=NotificationPriority(request.get("priority", "medium")),
            context=request.get("context", {})
        )
        
        return notification
        
    except Exception as e:
        logger.error(f"Error creando notificación de compras: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")

@router.post("/inventory")
async def create_inventory_notification(
    request: dict,
    current_user: User = Depends(get_current_user)
):
    """Crear notificación de inventario"""
    
    try:
        notification = await NotificationService.create_inventory_notification(
            user_id=request["user_id"],
            title=request["title"],
            message=request["message"],
            type=NotificationType(request.get("type", "info")),
            priority=NotificationPriority(request.get("priority", "medium")),
            context=request.get("context", {})
        )
        
        return notification
        
    except Exception as e:
        logger.error(f"Error creando notificación de inventario: {str(e)}")
        raise HTTPException(status_code=500, detail="Error interno del servidor")
