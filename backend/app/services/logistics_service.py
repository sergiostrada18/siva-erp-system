"""
Servicio para el módulo de Logística y Mantenimiento
"""
from typing import List, Optional, Dict, Any
from datetime import datetime, timedelta
from beanie import PydanticObjectId

from app.models.logistics_asset import (
    LogisticsAsset, MaintenanceRecord, FuelRecord, TireRecord, LogisticsDocument,
    LogisticsAssetType, LogisticsAssetStatus, MaintenanceType, MaintenanceStatus, Priority
)
from app.schemas.logistics_schemas import (
    LogisticsStats, MaintenanceAlert, FuelEfficiency
)

class LogisticsService:
    """Servicio para operaciones de logística y mantenimiento"""
    
    @staticmethod
    async def get_assets_by_type(asset_type: LogisticsAssetType) -> List[LogisticsAsset]:
        """Obtener activos por tipo"""
        return await LogisticsAsset.find({"asset_type": asset_type}).to_list()
    
    @staticmethod
    async def get_assets_by_status(status: LogisticsAssetStatus) -> List[LogisticsAsset]:
        """Obtener activos por estado"""
        return await LogisticsAsset.find({"status": status}).to_list()
    
    @staticmethod
    async def get_assets_by_location(location: str) -> List[LogisticsAsset]:
        """Obtener activos por ubicación"""
        return await LogisticsAsset.find({"location": {"$regex": location, "$options": "i"}}).to_list()
    
    @staticmethod
    async def get_overdue_maintenance() -> List[LogisticsAsset]:
        """Obtener activos con mantenimiento vencido"""
        today = datetime.utcnow()
        return await LogisticsAsset.find({
            "next_maintenance": {"$lt": today},
            "status": {"$ne": LogisticsAssetStatus.DECOMMISSIONED}
        }).to_list()
    
    @staticmethod
    async def get_upcoming_maintenance(days: int = 30) -> List[LogisticsAsset]:
        """Obtener activos con mantenimiento próximo"""
        today = datetime.utcnow()
        future_date = today + timedelta(days=days)
        return await LogisticsAsset.find({
            "next_maintenance": {"$gte": today, "$lte": future_date}
        }).to_list()
    
    @staticmethod
    async def get_maintenance_by_asset(asset_id: str) -> List[MaintenanceRecord]:
        """Obtener historial de mantenimiento de un activo"""
        return await MaintenanceRecord.find({"asset_id": asset_id}).sort("-scheduled_date").to_list()
    
    @staticmethod
    async def get_maintenance_by_status(status: MaintenanceStatus) -> List[MaintenanceRecord]:
        """Obtener mantenimientos por estado"""
        return await MaintenanceRecord.find({"status": status}).to_list()
    
    @staticmethod
    async def get_maintenance_by_type(maintenance_type: MaintenanceType) -> List[MaintenanceRecord]:
        """Obtener mantenimientos por tipo"""
        return await MaintenanceRecord.find({"maintenance_type": maintenance_type}).to_list()
    
    @staticmethod
    async def get_fuel_records_by_asset(asset_id: str, start_date: Optional[datetime] = None, 
                                       end_date: Optional[datetime] = None) -> List[FuelRecord]:
        """Obtener registros de combustible por activo"""
        query = {"asset_id": asset_id}
        
        if start_date or end_date:
            date_filter = {}
            if start_date:
                date_filter["$gte"] = start_date
            if end_date:
                date_filter["$lte"] = end_date
            query["fuel_date"] = date_filter
        
        return await FuelRecord.find(query).sort("-fuel_date").to_list()
    
    @staticmethod
    async def get_fuel_consumption_by_period(start_date: datetime, end_date: datetime) -> Dict[str, float]:
        """Obtener consumo de combustible por período"""
        records = await FuelRecord.find({
            "fuel_date": {"$gte": start_date, "$lte": end_date}
        }).to_list()
        
        consumption_by_type = {}
        for record in records:
            fuel_type = record.fuel_type.value
            if fuel_type not in consumption_by_type:
                consumption_by_type[fuel_type] = 0
            consumption_by_type[fuel_type] += record.quantity
        
        return consumption_by_type
    
    @staticmethod
    async def calculate_fuel_efficiency(asset_id: str, start_date: datetime, end_date: datetime) -> Optional[FuelEfficiency]:
        """Calcular eficiencia de combustible para un activo"""
        asset = await LogisticsAsset.get(asset_id)
        if not asset:
            return None
        
        fuel_records = await FuelRecord.find({
            "asset_id": asset_id,
            "fuel_date": {"$gte": start_date, "$lte": end_date}
        }).sort("fuel_date").to_list()
        
        if not fuel_records:
            return None
        
        total_fuel = sum(record.quantity for record in fuel_records)
        
        # Calcular distancia recorrida basada en kilometraje
        mileage_records = [record for record in fuel_records if record.mileage is not None]
        if len(mileage_records) < 2:
            return None
        
        mileage_records.sort(key=lambda x: x.fuel_date)
        total_distance = mileage_records[-1].mileage - mileage_records[0].mileage
        
        if total_distance <= 0 or total_fuel <= 0:
            return None
        
        efficiency = total_distance / total_fuel  # km/L
        
        return FuelEfficiency(
            asset_id=asset_id,
            asset_code=asset.asset_code,
            asset_name=asset.name,
            fuel_type=asset.fuel_type,
            total_fuel=total_fuel,
            total_distance=total_distance,
            efficiency=efficiency,
            period_start=start_date,
            period_end=end_date
        )
    
    @staticmethod
    async def get_tire_history_by_asset(asset_id: str) -> List[TireRecord]:
        """Obtener historial de llantas por activo"""
        return await TireRecord.find({"asset_id": asset_id}).sort("-installation_date").to_list()
    
    @staticmethod
    async def get_documents_by_asset(asset_id: str) -> List[LogisticsDocument]:
        """Obtener documentos por activo"""
        return await LogisticsDocument.find({"asset_id": asset_id}).to_list()
    
    @staticmethod
    async def get_expiring_documents(days: int = 30) -> List[LogisticsDocument]:
        """Obtener documentos que vencen pronto"""
        future_date = datetime.utcnow() + timedelta(days=days)
        return await LogisticsDocument.find({
            "expiry_date": {"$lte": future_date}
        }).to_list()
    
    @staticmethod
    async def get_expired_documents() -> List[LogisticsDocument]:
        """Obtener documentos vencidos"""
        today = datetime.utcnow()
        return await LogisticsDocument.find({
            "expiry_date": {"$lt": today}
        }).to_list()
    
    @staticmethod
    async def calculate_maintenance_costs(start_date: datetime, end_date: datetime) -> Dict[str, float]:
        """Calcular costos de mantenimiento por período"""
        records = await MaintenanceRecord.find({
            "completed_date": {"$gte": start_date, "$lte": end_date}
        }).to_list()
        
        costs_by_type = {}
        total_cost = 0
        
        for record in records:
            maintenance_type = record.maintenance_type.value
            cost = record.actual_cost or record.estimated_cost or 0
            
            if maintenance_type not in costs_by_type:
                costs_by_type[maintenance_type] = 0
            costs_by_type[maintenance_type] += cost
            total_cost += cost
        
        costs_by_type["total"] = total_cost
        return costs_by_type
    
    @staticmethod
    async def get_maintenance_alerts() -> List[MaintenanceAlert]:
        """Obtener alertas de mantenimiento"""
        alerts = []
        today = datetime.utcnow()
        
        # Mantenimientos vencidos
        overdue_assets = await LogisticsService.get_overdue_maintenance()
        for asset in overdue_assets:
            days_overdue = (today - asset.next_maintenance).days
            alerts.append(MaintenanceAlert(
                asset_id=str(asset.id),
                asset_code=asset.asset_code,
                asset_name=asset.name,
                alert_type="mantenimiento_vencido",
                message=f"Mantenimiento vencido hace {days_overdue} días",
                priority=Priority.HIGH if days_overdue > 7 else Priority.MEDIUM,
                due_date=asset.next_maintenance,
                days_overdue=days_overdue
            ))
        
        # Próximos mantenimientos
        upcoming_assets = await LogisticsService.get_upcoming_maintenance(7)
        for asset in upcoming_assets:
            days_until = (asset.next_maintenance - today).days
            alerts.append(MaintenanceAlert(
                asset_id=str(asset.id),
                asset_code=asset.asset_code,
                asset_name=asset.name,
                alert_type="mantenimiento_proximo",
                message=f"Mantenimiento programado en {days_until} días",
                priority=Priority.MEDIUM if days_until <= 3 else Priority.LOW,
                due_date=asset.next_maintenance
            ))
        
        return alerts
    
    @staticmethod
    async def get_logistics_stats() -> LogisticsStats:
        """Obtener estadísticas del módulo de logística"""
        # Contar activos por estado
        total_assets = await LogisticsAsset.count()
        active_assets = await LogisticsAsset.find({"status": LogisticsAssetStatus.ACTIVE}).count()
        in_maintenance = await LogisticsAsset.find({"status": LogisticsAssetStatus.IN_MAINTENANCE}).count()
        
        # Mantenimientos vencidos y próximos
        overdue_maintenance = len(await LogisticsService.get_overdue_maintenance())
        upcoming_maintenance = len(await LogisticsService.get_upcoming_maintenance(30))
        
        # Consumo de combustible del mes
        first_day_month = datetime.utcnow().replace(day=1, hour=0, minute=0, second=0, microsecond=0)
        fuel_consumption = await LogisticsService.get_fuel_consumption_by_period(
            first_day_month, datetime.utcnow()
        )
        fuel_consumption_month = sum(fuel_consumption.values())
        
        # Costo de mantenimiento del mes
        maintenance_costs = await LogisticsService.calculate_maintenance_costs(
            first_day_month, datetime.utcnow()
        )
        maintenance_cost_month = maintenance_costs.get("total", 0)
        
        # Activos por tipo
        assets_by_type = {}
        for asset_type in LogisticsAssetType:
            count = await LogisticsAsset.find({"asset_type": asset_type}).count()
            assets_by_type[asset_type.value] = count
        
        # Mantenimientos por tipo
        maintenance_by_type = {}
        for maintenance_type in MaintenanceType:
            count = await MaintenanceRecord.find({"maintenance_type": maintenance_type}).count()
            maintenance_by_type[maintenance_type.value] = count
        
        return LogisticsStats(
            total_assets=total_assets,
            active_assets=active_assets,
            in_maintenance=in_maintenance,
            overdue_maintenance=overdue_maintenance,
            upcoming_maintenance=upcoming_maintenance,
            fuel_consumption_month=fuel_consumption_month,
            maintenance_cost_month=maintenance_cost_month,
            assets_by_type=assets_by_type,
            maintenance_by_type=maintenance_by_type
        )
    
    @staticmethod
    async def update_asset_mileage(asset_id: str, new_mileage: float) -> bool:
        """Actualizar kilometraje de un activo"""
        asset = await LogisticsAsset.get(asset_id)
        if not asset:
            return False
        
        await asset.update({"$set": {"current_mileage": new_mileage, "updated_at": datetime.utcnow()}})
        return True
    
    @staticmethod
    async def schedule_maintenance(asset_id: str, maintenance_type: MaintenanceType, 
                                 scheduled_date: datetime, description: str) -> Optional[MaintenanceRecord]:
        """Programar mantenimiento para un activo"""
        asset = await LogisticsAsset.get(asset_id)
        if not asset:
            return None
        
        # Generar ID único para el mantenimiento
        maintenance_count = await MaintenanceRecord.find({"asset_id": asset_id}).count()
        maintenance_id = f"MNT-{asset.asset_code}-{maintenance_count + 1:03d}"
        
        maintenance_record = MaintenanceRecord(
            maintenance_id=maintenance_id,
            asset_id=asset_id,
            asset_code=asset.asset_code,
            maintenance_type=maintenance_type,
            status=MaintenanceStatus.SCHEDULED,
            scheduled_date=scheduled_date,
            description=description
        )
        
        await maintenance_record.insert()
        return maintenance_record
    
    @staticmethod
    async def complete_maintenance(maintenance_id: str, work_performed: str, 
                                 actual_cost: float, parts_used: List[Dict[str, Any]]) -> bool:
        """Completar un mantenimiento"""
        maintenance = await MaintenanceRecord.find_one({"maintenance_id": maintenance_id})
        if not maintenance:
            return False
        
        # Actualizar el registro de mantenimiento
        await maintenance.update({
            "$set": {
                "status": MaintenanceStatus.COMPLETED,
                "completed_date": datetime.utcnow(),
                "work_performed": work_performed,
                "actual_cost": actual_cost,
                "parts_used": parts_used,
                "updated_at": datetime.utcnow()
            }
        })
        
        # Actualizar la fecha de último mantenimiento del activo
        asset = await LogisticsAsset.get(maintenance.asset_id)
        if asset:
            next_maintenance = None
            if asset.maintenance_frequency:
                next_maintenance = datetime.utcnow() + timedelta(days=asset.maintenance_frequency)
            
            await asset.update({
                "$set": {
                    "last_maintenance": datetime.utcnow(),
                    "next_maintenance": next_maintenance,
                    "updated_at": datetime.utcnow()
                }
            })
        
        return True
