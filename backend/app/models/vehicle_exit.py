from beanie import Document
from pydantic import Field
from typing import Optional, List
from datetime import datetime

class VehicleInventory(Document):
    item_name: str
    description: Optional[str] = None
    quantity: int = 1
    condition: str = "bueno"

class VehicleExit(Document):
    exit_id: str = Field(..., description="ID único de la salida")
    vehicle_id: str = Field(..., description="ID del vehículo")
    vehicle_plates: str = Field(..., description="Placas del vehículo")
    vehicle_description: str = Field(..., description="Descripción del vehículo")
    
    # Conductor
    driver_id: str = Field(..., description="ID del conductor")
    driver_name: str = Field(..., description="Nombre del conductor")
    driver_license: Optional[str] = Field(None, description="Licencia de conducir")
    
    # Destino y propósito
    destination: str = Field(..., description="Destino del viaje")
    purpose: str = Field(..., description="Propósito del viaje")
    estimated_return: datetime
    actual_return: Optional[datetime] = None
    
    # Inventario del vehículo
    vehicle_inventory: List[VehicleInventory] = Field(default_factory=list)
    
    # Kilometraje
    initial_mileage: Optional[float] = None
    final_mileage: Optional[float] = None
    fuel_level_departure: Optional[str] = None
    fuel_level_return: Optional[str] = None
    
    # Autorización
    authorized_by: str = Field(..., description="ID del usuario que autorizó")
    departure_time: datetime = Field(default_factory=datetime.utcnow)
    return_time: Optional[datetime] = None
    
    notes: Optional[str] = None
    
    class Settings:
        name = "vehicle_exits"
        indexes = [
            "vehicle_id",
            "driver_id",
            "departure_time",
            "destination",
        ]
