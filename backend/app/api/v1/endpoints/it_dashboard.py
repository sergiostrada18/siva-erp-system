"""
API endpoints para dashboard del módulo de TI
"""
from fastapi import APIRouter, Depends, HTTPException
from typing import Dict, List, Any
from datetime import datetime, timedelta
from beanie import PydanticObjectId

from ....core.security import get_current_active_user
from ....models.user import User
from ....models.it_asset import ITAsset, AssetType, AssetStatus
from ....models.it_ticket import ITTicket, TicketStatus
from ....models.it_maintenance import ITMaintenance, MaintenanceStatus
from ....models.it_consumable import ITConsumable
from ....schemas.it_schemas import ITDashboardStats

router = APIRouter()

@router.get("/stats", response_model=ITDashboardStats)
async def get_dashboard_stats(
    current_user: User = Depends(get_current_active_user)
):
    """
    Obtener estadísticas principales del módulo de TI
    """
    try:
        # Estadísticas de activos
        total_assets = await ITAsset.count()
        
        # Activos por tipo
        assets_by_type = {}
        for asset_type in AssetType:
            count = await ITAsset.find({"asset_type": asset_type}).count()
            if count > 0:
                assets_by_type[asset_type.value] = count
        
        # Activos por estado
        assets_by_status = {}
        for status in AssetStatus:
            count = await ITAsset.find({"status": status}).count()
            if count > 0:
                assets_by_status[status.value] = count
        
        # Tickets activos (no cerrados)
        active_tickets = await ITTicket.find({
            "status": {"$ne": TicketStatus.CLOSED}
        }).count()
        
        # Mantenimientos pendientes
        pending_maintenance = await ITMaintenance.find({
            "status": {"$in": [MaintenanceStatus.SCHEDULED, MaintenanceStatus.IN_PROGRESS]}
        }).count()
        
        # Consumibles con stock bajo
        low_stock_consumables = await ITConsumable.find({
            "$expr": {"$lte": ["$current_stock", "$reorder_point"]}
        }).count()
        
        # Cámaras offline
        offline_cameras = await ITAsset.find({
            "asset_type": AssetType.CAMERA,
            "camera_specs.ping_status": False,
            "camera_specs.ip_address": {"$exists": True, "$ne": None}
        }).count()
        
        # Actividades recientes (últimas 10)
        recent_activities = await get_recent_activities()
        
        return ITDashboardStats(
            total_assets=total_assets,
            assets_by_type=assets_by_type,
            assets_by_status=assets_by_status,
            active_tickets=active_tickets,
            pending_maintenance=pending_maintenance,
            low_stock_consumables=low_stock_consumables,
            offline_cameras=offline_cameras,
            recent_activities=recent_activities
        )
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.get("/overview")
async def get_dashboard_overview(
    current_user: User = Depends(get_current_active_user)
):
    """
    Vista general completa del dashboard de TI
    """
    try:
        now = datetime.utcnow()
        
        # === ACTIVOS ===
        total_assets = await ITAsset.find({}).count()
        active_assets = await ITAsset.find({"status": AssetStatus.ACTIVE}).count()
        maintenance_assets = await ITAsset.find({"status": AssetStatus.MAINTENANCE}).count()
        damaged_assets = await ITAsset.find({"status": AssetStatus.DAMAGED}).count()
        
        # Activos por categoría principal
        cameras_count = await ITAsset.find({"asset_type": AssetType.CAMERA}).count()
        computers_count = await ITAsset.find({
            "asset_type": {"$in": [AssetType.COMPUTER, AssetType.LAPTOP]}
        }).count()
        printers_count = await ITAsset.find({"asset_type": AssetType.PRINTER}).count()
        network_count = await ITAsset.find({
            "asset_type": {"$in": [AssetType.ROUTER, AssetType.SWITCH, AssetType.FIREWALL, AssetType.ACCESS_POINT]}
        }).count()
        
        # === TICKETS ===
        total_tickets = await ITTicket.find({}).count()
        open_tickets = await ITTicket.find({"status": TicketStatus.OPEN}).count()
        in_progress_tickets = await ITTicket.find({"status": TicketStatus.IN_PROGRESS}).count()
        pending_tickets = await ITTicket.find({"status": TicketStatus.PENDING}).count()
        
        # Tickets por prioridad
        critical_tickets = await ITTicket.find({
            "priority": "critica",
            "status": {"$ne": TicketStatus.CLOSED}
        })
        high_tickets = await ITTicket.find({
            "priority": "alta",
            "status": {"$ne": TicketStatus.CLOSED}
        })
        
        # === MANTENIMIENTOS ===
        total_maintenance = await ITMaintenance.find({}).count()
        scheduled_maintenance = await ITMaintenance.find({"status": MaintenanceStatus.SCHEDULED}).count()
        in_progress_maintenance = await ITMaintenance.find({"status": MaintenanceStatus.IN_PROGRESS}).count()
        
        # Mantenimientos vencidos
        overdue_maintenance = await ITMaintenance.find({
            "scheduled_date": {"$lt": now},
            "status": {"$in": [MaintenanceStatus.SCHEDULED, MaintenanceStatus.IN_PROGRESS]}
        })
        
        # Próximos mantenimientos (próximos 7 días)
        next_week = now + timedelta(days=7)
        upcoming_maintenance = await ITMaintenance.find({
            "scheduled_date": {"$gte": now, "$lte": next_week},
            "status": MaintenanceStatus.SCHEDULED
        })
        
        # === CONSUMIBLES ===
        total_consumables = await ITConsumable.find({}).count()
        low_stock_consumables = await ITConsumable.find({
            "$expr": {"$lte": ["$current_stock", "$reorder_point"]}
        })
        out_of_stock = await ITConsumable.find({"current_stock": 0}).count()
        
        # === MONITOREO ===
        # Cámaras
        total_cameras = cameras_count
        cameras_with_ip = await ITAsset.find({
            "asset_type": AssetType.CAMERA,
            "camera_specs.ip_address": {"$exists": True, "$ne": None}
        })
        online_cameras = await ITAsset.find({
            "asset_type": AssetType.CAMERA,
            "camera_specs.ping_status": True
        })
        offline_cameras = await ITAsset.find({
            "asset_type": AssetType.CAMERA,
            "camera_specs.ping_status": False,
            "camera_specs.ip_address": {"$exists": True, "$ne": None}
        })
        
        # Dispositivos de red
        network_devices_with_ip = await ITAsset.find({
            "asset_type": {"$in": [AssetType.ROUTER, AssetType.SWITCH, AssetType.FIREWALL]},
            "network_specs.ip_address": {"$exists": True, "$ne": None}
        })
        
        # === ALERTAS Y NOTIFICACIONES ===
        alerts = []
        
        # Alertas críticas
        if critical_tickets > 0:
            alerts.append({
                "type": "critical",
                "message": f"{critical_tickets} ticket(s) crítico(s) pendiente(s)",
                "count": critical_tickets,
                "action": "review_tickets"
            })
        
        if overdue_maintenance > 0:
            alerts.append({
                "type": "warning",
                "message": f"{overdue_maintenance} mantenimiento(s) vencido(s)",
                "count": overdue_maintenance,
                "action": "review_maintenance"
            })
        
        if out_of_stock > 0:
            alerts.append({
                "type": "warning",
                "message": f"{out_of_stock} consumible(s) agotado(s)",
                "count": out_of_stock,
                "action": "restock_consumables"
            })
        
        if offline_cameras > 0:
            alerts.append({
                "type": "info",
                "message": f"{offline_cameras} cámara(s) sin conexión",
                "count": offline_cameras,
                "action": "check_cameras"
            })
        
        # === TENDENCIAS (últimos 30 días) ===
        thirty_days_ago = now - timedelta(days=30)
        
        new_tickets_last_month = await ITTicket.find({
            "created_at": {"$gte": thirty_days_ago}
        })
        
        closed_tickets_last_month = await ITTicket.find({
            "closed_at": {"$gte": thirty_days_ago}
        })
        
        new_assets_last_month = await ITAsset.find({
            "created_at": {"$gte": thirty_days_ago}
        })
        
        completed_maintenance_last_month = await ITMaintenance.find({
            "completed_date": {"$gte": thirty_days_ago}
        })
        
        return {
            "summary": {
                "total_assets": total_assets,
                "active_assets": active_assets,
                "active_tickets": open_tickets + in_progress_tickets + pending_tickets,
                "pending_maintenance": scheduled_maintenance + in_progress_maintenance,
                "low_stock_items": low_stock_consumables,
                "alerts_count": len(alerts)
            },
            "assets": {
                "total": total_assets,
                "by_status": {
                    "active": active_assets,
                    "maintenance": maintenance_assets,
                    "damaged": damaged_assets
                },
                "by_category": {
                    "cameras": cameras_count,
                    "computers": computers_count,
                    "printers": printers_count,
                    "network": network_count
                }
            },
            "tickets": {
                "total": total_tickets,
                "open": open_tickets,
                "in_progress": in_progress_tickets,
                "pending": pending_tickets,
                "by_priority": {
                    "critical": critical_tickets,
                    "high": high_tickets
                }
            },
            "maintenance": {
                "total": total_maintenance,
                "scheduled": scheduled_maintenance,
                "in_progress": in_progress_maintenance,
                "overdue": overdue_maintenance,
                "upcoming": upcoming_maintenance
            },
            "consumables": {
                "total": total_consumables,
                "low_stock": low_stock_consumables,
                "out_of_stock": out_of_stock
            },
            "monitoring": {
                "cameras": {
                    "total": total_cameras,
                    "with_ip": cameras_with_ip,
                    "online": online_cameras,
                    "offline": offline_cameras
                },
                "network_devices": {
                    "total": network_count,
                    "with_ip": network_devices_with_ip
                }
            },
            "alerts": alerts,
            "trends": {
                "new_tickets_last_month": new_tickets_last_month,
                "closed_tickets_last_month": closed_tickets_last_month,
                "new_assets_last_month": new_assets_last_month,
                "completed_maintenance_last_month": completed_maintenance_last_month
            }
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

@router.get("/quick-actions")
async def get_quick_actions(
    current_user: User = Depends(get_current_active_user)
):
    """
    Acciones rápidas disponibles en el dashboard
    """
    try:
        now = datetime.utcnow()
        
        actions = []
        
        # Tickets críticos pendientes
        critical_tickets = await ITTicket.find({
            "priority": "critica",
            "status": {"$ne": TicketStatus.CLOSED}
        })
        if critical_tickets > 0:
            actions.append({
                "id": "review_critical_tickets",
                "title": "Revisar Tickets Críticos",
                "description": f"{critical_tickets} ticket(s) crítico(s) requieren atención",
                "priority": "high",
                "icon": "alert-triangle",
                "action_url": "/it/tickets?priority=critica&status=open,in_progress,pending"
            })
        
        # Mantenimientos vencidos
        overdue_maintenance = await ITMaintenance.find({
            "scheduled_date": {"$lt": now},
            "status": {"$in": [MaintenanceStatus.SCHEDULED, MaintenanceStatus.IN_PROGRESS]}
        })
        if overdue_maintenance > 0:
            actions.append({
                "id": "review_overdue_maintenance",
                "title": "Mantenimientos Vencidos",
                "description": f"{overdue_maintenance} mantenimiento(s) requieren atención",
                "priority": "medium",
                "icon": "wrench",
                "action_url": "/it/maintenance?status=overdue"
            })
        
        # Stock bajo de consumibles
        low_stock = await ITConsumable.find({
            "$expr": {"$lte": ["$current_stock", "$reorder_point"]}
        })
        if low_stock > 0:
            actions.append({
                "id": "restock_consumables",
                "title": "Reabastecer Consumibles",
                "description": f"{low_stock} consumible(s) con stock bajo",
                "priority": "medium",
                "icon": "package",
                "action_url": "/it/consumables?low_stock=true"
            })
        
        # Cámaras offline
        offline_cameras = await ITAsset.find({
            "asset_type": AssetType.CAMERA,
            "camera_specs.ping_status": False,
            "camera_specs.ip_address": {"$exists": True, "$ne": None}
        })
        if offline_cameras > 0:
            actions.append({
                "id": "check_offline_cameras",
                "title": "Verificar Cámaras",
                "description": f"{offline_cameras} cámara(s) sin conexión",
                "priority": "low",
                "icon": "camera",
                "action_url": "/it/monitoring/cameras?status=offline"
            })
        
        # Próximos mantenimientos (próximos 3 días)
        next_3_days = now + timedelta(days=3)
        upcoming_maintenance = await ITMaintenance.find({
            "scheduled_date": {"$gte": now, "$lte": next_3_days},
            "status": MaintenanceStatus.SCHEDULED
        })
        if upcoming_maintenance > 0:
            actions.append({
                "id": "upcoming_maintenance",
                "title": "Mantenimientos Próximos",
                "description": f"{upcoming_maintenance} mantenimiento(s) en los próximos 3 días",
                "priority": "low",
                "icon": "calendar",
                "action_url": "/it/maintenance?status=upcoming"
            })
        
        # Siempre disponibles
        actions.extend([
            {
                "id": "create_ticket",
                "title": "Crear Ticket",
                "description": "Crear nuevo ticket de soporte",
                "priority": "low",
                "icon": "plus",
                "action_url": "/it/tickets/new"
            },
            {
                "id": "add_asset",
                "title": "Registrar Activo",
                "description": "Agregar nuevo activo de TI",
                "priority": "low",
                "icon": "monitor",
                "action_url": "/it/assets/new"
            },
            {
                "id": "network_scan",
                "title": "Escanear Red",
                "description": "Buscar dispositivos en la red",
                "priority": "low",
                "icon": "wifi",
                "action_url": "/it/monitoring/network-scan"
            }
        ])
        
        return {"actions": actions}
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Error interno: {str(e)}")

async def get_recent_activities(limit: int = 10) -> List[Dict[str, Any]]:
    """
    Obtener actividades recientes del módulo de TI
    """
    activities = []
    
    try:
        # Tickets recientes
        recent_tickets = await ITTicket.find({}).sort([("created_at", -1)]).limit(5).to_list()
        for ticket in recent_tickets:
            activities.append({
                "type": "ticket_created",
                "title": f"Ticket creado: {ticket.title}",
                "description": f"Prioridad: {ticket.priority}",
                "timestamp": ticket.created_at,
                "entity_id": str(ticket.id),
                "entity_type": "ticket"
            })
        
        # Mantenimientos recientes
        recent_maintenance = await ITMaintenance.find({}).sort([("created_at", -1)]).limit(3).to_list()
        for maintenance in recent_maintenance:
            activities.append({
                "type": "maintenance_scheduled",
                "title": f"Mantenimiento programado: {maintenance.maintenance_type}",
                "description": f"Fecha: {maintenance.scheduled_date.strftime('%Y-%m-%d')}",
                "timestamp": maintenance.created_at,
                "entity_id": str(maintenance.id),
                "entity_type": "maintenance"
            })
        
        # Activos recientes
        recent_assets = await ITAsset.find({}).sort([("created_at", -1)]).limit(3).to_list()
        for asset in recent_assets:
            activities.append({
                "type": "asset_added",
                "title": f"Activo registrado: {asset.name}",
                "description": f"Tipo: {asset.asset_type}",
                "timestamp": asset.created_at,
                "entity_id": str(asset.id),
                "entity_type": "asset"
            })
        
        # Ordenar por timestamp y limitar
        activities.sort(key=lambda x: x["timestamp"], reverse=True)
        return activities[:limit]
        
    except Exception:
        return []
