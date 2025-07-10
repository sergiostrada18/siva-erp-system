"""
Modelo para mantenimientos de activos de TI
"""
from beanie import Document
from pydantic import Field
from typing import Optional, List, Dict, Any
from datetime import datetime
from enum import Enum

class MaintenanceType(str, Enum):
    PREVENTIVE = "preventivo"
    CORRECTIVE = "correctivo"
    EMERGENCY = "emergencia"
    UPGRADE = "actualizacion"

class MaintenanceStatus(str, Enum):
    SCHEDULED = "programado"
    IN_PROGRESS = "en_progreso"
    COMPLETED = "completado"
    CANCELLED = "cancelado"
    POSTPONED = "pospuesto"

class ITMaintenance(Document):
    # Información básica
    maintenance_id: str = Field(..., unique=True)
    asset_code: str
    asset_name: str
    maintenance_type: MaintenanceType
    status: MaintenanceStatus = MaintenanceStatus.SCHEDULED
    
    # Descripción y detalles
    title: str
    description: str
    work_performed: Optional[str] = None
    
    # Fechas
    scheduled_date: datetime
    started_at: Optional[datetime] = None
    completed_at: Optional[datetime] = None
    estimated_duration_minutes: Optional[int] = None
    actual_duration_minutes: Optional[int] = None
    
    # Personal
    assigned_technician: str
    performed_by: Optional[str] = None
    
    # Costos y partes
    estimated_cost: Optional[float] = None
    actual_cost: Optional[float] = None
    parts_used: List[Dict[str, Any]] = []  # [{"part": "name", "quantity": 1, "cost": 100}]
    
    # Información adicional
    notes: Optional[str] = None
    next_maintenance_date: Optional[datetime] = None
    maintenance_interval_days: Optional[int] = None
    
    # Documentación
    attachments: List[str] = []  # Photos, reports, etc.
    checklist_completed: Dict[str, bool] = {}
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    created_by: str
    
    class Settings:
        name = "it_maintenance"
        indexes = [
            "asset_code",
            "scheduled_date",
            "status",
            "maintenance_type"
        ]
