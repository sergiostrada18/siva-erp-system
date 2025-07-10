"""
Modelo para inventario de consumibles de TI
"""
from beanie import Document
from pydantic import Field
from typing import Optional, List
from datetime import datetime
from enum import Enum

class ConsumableCategory(str, Enum):
    TONER = "toner"
    INK = "tinta"
    PAPER = "papel"
    CABLE = "cable"
    CONNECTOR = "conector"
    CLEANING = "limpieza"
    BATTERY = "bateria"
    STORAGE_MEDIA = "medio_almacenamiento"
    NETWORK = "red"
    MAINTENANCE = "mantenimiento"
    OTHER = "otro"

class ConsumableStatus(str, Enum):
    IN_STOCK = "en_stock"
    LOW_STOCK = "stock_bajo"
    OUT_OF_STOCK = "sin_stock"
    DISCONTINUED = "descontinuado"

class MovementType(str, Enum):
    ENTRY = "entrada"
    EXIT = "salida"
    ADJUSTMENT = "ajuste"
    RETURN = "devolucion"

class ITConsumable(Document):
    # Información básica
    item_code: str = Field(..., unique=True)
    name: str
    category: ConsumableCategory
    status: ConsumableStatus = ConsumableStatus.IN_STOCK
    
    # Inventario
    current_stock: int = 0
    minimum_stock: int = 5
    maximum_stock: int = 100
    reorder_point: int = 10
    
    # Información del producto
    manufacturer: str
    model: Optional[str] = None
    part_number: Optional[str] = None
    description: Optional[str] = None
    
    # Información de costos
    unit_cost: Optional[float] = None
    last_purchase_price: Optional[float] = None
    supplier: Optional[str] = None
    
    # Compatibilidad
    compatible_assets: List[str] = []  # Asset codes que usan este consumible
    
    # Ubicación
    storage_location: str
    bin_location: Optional[str] = None
    
    # Fechas
    last_restocked: Optional[datetime] = None
    expiry_date: Optional[datetime] = None
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    created_by: str
    
    class Settings:
        name = "it_consumables"
        indexes = [
            "item_code",
            "category",
            "status",
            "current_stock"
        ]

class ConsumableTransaction(Document):
    # Información de la transacción
    transaction_id: str = Field(..., unique=True)
    item_code: str
    transaction_type: str  # "entrada", "salida", "ajuste", "devolucion"
    quantity: int
    
    # Detalles
    reason: str
    reference: Optional[str] = None  # Ticket, maintenance, etc.
    cost_per_unit: Optional[float] = None
    total_cost: Optional[float] = None
    
    # Personal
    performed_by: str
    approved_by: Optional[str] = None
    
    # Fechas
    transaction_date: datetime = Field(default_factory=datetime.utcnow)
    
    # Información adicional
    notes: Optional[str] = None
    
    class Settings:
        name = "consumable_transactions"
        indexes = [
            "item_code",
            "transaction_date",
            "transaction_type"
        ]


class StockMovement(Document):
    # Información del movimiento
    consumable_id: str
    movement_type: MovementType
    quantity: int
    
    # Estado del stock
    previous_stock: int
    new_stock: int
    
    # Información adicional
    reason: str
    reference_document: Optional[str] = None
    cost_per_unit: Optional[float] = None
    
    # Auditoría
    created_at: datetime = Field(default_factory=datetime.utcnow)
    created_by: str
    
    class Settings:
        name = "stock_movements"
        indexes = [
            "consumable_id",
            "movement_type",
            "created_at"
        ]
