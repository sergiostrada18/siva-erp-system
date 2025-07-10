from beanie import Document
from pydantic import Field
from typing import Optional
from datetime import datetime

class Consumable(Document):
    consumable_id: str = Field(..., description="ID único del consumible")
    name: str
    description: Optional[str] = None
    unit: str = Field(..., description="Unidad de medida (kg, litros, piezas, etc.)")
    
    # Uso
    quantity_used: float
    activity: str = Field(..., description="Actividad para la que se usó")
    project: Optional[str] = Field(None, description="Proyecto asociado")
    employee_id: str = Field(..., description="ID del empleado que lo utilizó")
    
    # Fecha y costo
    usage_date: datetime = Field(default_factory=datetime.utcnow)
    unit_cost: Optional[float] = None
    total_cost: Optional[float] = None
    
    # Autorización
    authorized_by: Optional[str] = Field(None, description="ID del usuario que autorizó")
    notes: Optional[str] = None
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "consumables"
        indexes = [
            "activity",
            "project",
            "employee_id",
            "usage_date",
        ]
