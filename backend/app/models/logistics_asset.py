"""
Modelos para el módulo de Logística y Mantenimiento
"""
from beanie import Document
from pydantic import Field
from typing import Optional, List, Dict, Any
from datetime import datetime
from enum import Enum

class LogisticsAssetType(str, Enum):
    VEHICLE = "vehiculo"
    VESSEL = "embarcacion"
    AIR_CONDITIONER = "aire_acondicionado"
    WELDING_MACHINE = "maquina_soldar"
    GENERATOR = "generador"
    COMPRESSOR = "compresor"
    CRANE = "grua"
    FORKLIFT = "montacargas"
    CONSTRUCTION_EQUIPMENT = "equipo_construccion"
    TOOL = "herramienta"
    OTHER = "otro"

class LogisticsAssetStatus(str, Enum):
    ACTIVE = "activo"
    IN_MAINTENANCE = "en_mantenimiento"
    OUT_OF_SERVICE = "fuera_servicio"
    DAMAGED = "dañado"
    DECOMMISSIONED = "dado_de_baja"

class FuelType(str, Enum):
    GASOLINE = "gasolina"
    DIESEL = "diesel"
    ELECTRIC = "electrico"
    HYBRID = "hibrido"
    GAS = "gas"
    OTHER = "otro"

class MaintenanceType(str, Enum):
    PREVENTIVE = "preventivo"
    CORRECTIVE = "correctivo"
    EMERGENCY = "emergencia"
    INSPECTION = "inspeccion"

class MaintenanceStatus(str, Enum):
    SCHEDULED = "programado"
    IN_PROGRESS = "en_progreso"
    COMPLETED = "completado"
    CANCELLED = "cancelado"

class Priority(str, Enum):
    LOW = "baja"
    MEDIUM = "media"
    HIGH = "alta"
    URGENT = "urgente"

class LogisticsAsset(Document):
    """Activo de logística y mantenimiento"""
    
    # Información básica
    asset_code: str = Field(..., description="Código único del activo")
    name: str = Field(..., description="Nombre del activo")
    description: Optional[str] = Field(None, description="Descripción del activo")
    asset_type: LogisticsAssetType
    status: LogisticsAssetStatus = LogisticsAssetStatus.ACTIVE
    
    # Información del fabricante
    manufacturer: Optional[str] = Field(None, description="Fabricante")
    model: Optional[str] = Field(None, description="Modelo")
    serial_number: Optional[str] = Field(None, description="Número de serie")
    year: Optional[int] = Field(None, description="Año de fabricación")
    
    # Información de ubicación y asignación
    location: Optional[str] = Field(None, description="Ubicación actual")
    department: Optional[str] = Field(None, description="Departamento")
    assigned_to: Optional[str] = Field(None, description="ID del empleado asignado")
    
    # Información financiera
    purchase_price: Optional[float] = Field(None, description="Precio de compra")
    purchase_date: Optional[datetime] = Field(None, description="Fecha de compra")
    supplier: Optional[str] = Field(None, description="Proveedor")
    
    # Información específica para vehículos
    vehicle_info: Optional[Dict[str, Any]] = Field(None, description="Información específica del vehículo")
    
    # Información específica para embarcaciones
    vessel_info: Optional[Dict[str, Any]] = Field(None, description="Información específica de embarcación")
    
    # Información específica para aires acondicionados
    ac_info: Optional[Dict[str, Any]] = Field(None, description="Información específica del A/C")
    
    # Información específica para máquinas de soldar
    welding_info: Optional[Dict[str, Any]] = Field(None, description="Información específica de soldadura")
    
    # Información específica para otros equipos
    equipment_info: Optional[Dict[str, Any]] = Field(None, description="Información específica del equipo")
    
    # Mantenimiento
    last_maintenance: Optional[datetime] = Field(None, description="Última fecha de mantenimiento")
    next_maintenance: Optional[datetime] = Field(None, description="Próxima fecha de mantenimiento")
    maintenance_frequency: Optional[int] = Field(None, description="Frecuencia de mantenimiento en días")
    
    # Combustible (para vehículos, embarcaciones, etc.)
    fuel_type: Optional[FuelType] = Field(None, description="Tipo de combustible")
    current_mileage: Optional[float] = Field(None, description="Kilometraje actual")
    fuel_capacity: Optional[float] = Field(None, description="Capacidad de combustible")
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    created_by: Optional[str] = Field(None, description="ID del usuario que creó el registro")
    updated_by: Optional[str] = Field(None, description="ID del usuario que actualizó el registro")
    
    # Documentos asociados
    documents: List[str] = Field(default_factory=list, description="IDs de documentos asociados")
    
    # Notas adicionales
    notes: Optional[str] = Field(None, description="Notas adicionales")
    
    class Settings:
        name = "logistics_assets"
        indexes = [
            "asset_code",
            "asset_type",
            "status",
            "location",
            "department",
            "assigned_to",
            "next_maintenance",
            "created_at"
        ]

class MaintenanceRecord(Document):
    """Registro de mantenimiento"""
    
    # Información básica
    maintenance_id: str = Field(..., description="ID único del mantenimiento")
    asset_id: str = Field(..., description="ID del activo")
    asset_code: str = Field(..., description="Código del activo")
    
    # Tipo y estado del mantenimiento
    maintenance_type: MaintenanceType
    status: MaintenanceStatus = MaintenanceStatus.SCHEDULED
    priority: Priority = Priority.MEDIUM
    
    # Fechas
    scheduled_date: datetime = Field(..., description="Fecha programada")
    started_date: Optional[datetime] = Field(None, description="Fecha de inicio")
    completed_date: Optional[datetime] = Field(None, description="Fecha de finalización")
    
    # Personal
    technician_id: Optional[str] = Field(None, description="ID del técnico asignado")
    technician_name: Optional[str] = Field(None, description="Nombre del técnico")
    supervisor_id: Optional[str] = Field(None, description="ID del supervisor")
    
    # Descripción del trabajo
    description: str = Field(..., description="Descripción del mantenimiento")
    work_performed: Optional[str] = Field(None, description="Trabajo realizado")
    
    # Costo y partes
    estimated_cost: Optional[float] = Field(None, description="Costo estimado")
    actual_cost: Optional[float] = Field(None, description="Costo real")
    parts_used: List[Dict[str, Any]] = Field(default_factory=list, description="Partes utilizadas")
    
    # Kilometraje (para vehículos)
    mileage_at_maintenance: Optional[float] = Field(None, description="Kilometraje al momento del mantenimiento")
    
    # Próximo mantenimiento
    next_maintenance_date: Optional[datetime] = Field(None, description="Próxima fecha de mantenimiento")
    next_maintenance_mileage: Optional[float] = Field(None, description="Próximo kilometraje de mantenimiento")
    
    # Documentos y fotos
    documents: List[str] = Field(default_factory=list, description="IDs de documentos")
    photos: List[str] = Field(default_factory=list, description="IDs de fotos")
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    created_by: Optional[str] = Field(None, description="ID del usuario que creó el registro")
    updated_by: Optional[str] = Field(None, description="ID del usuario que actualizó el registro")
    
    # Notas
    notes: Optional[str] = Field(None, description="Notas adicionales")
    
    class Settings:
        name = "maintenance_records"
        indexes = [
            "maintenance_id",
            "asset_id",
            "asset_code",
            "maintenance_type",
            "status",
            "priority",
            "scheduled_date",
            "technician_id",
            "created_at"
        ]

class FuelRecord(Document):
    """Registro de combustible"""
    
    # Información básica
    fuel_id: str = Field(..., description="ID único del registro de combustible")
    asset_id: str = Field(..., description="ID del activo")
    asset_code: str = Field(..., description="Código del activo")
    
    # Información del combustible
    fuel_type: FuelType
    quantity: float = Field(..., description="Cantidad de combustible")
    unit: str = Field(default="litros", description="Unidad de medida")
    cost_per_unit: Optional[float] = Field(None, description="Costo por unidad")
    total_cost: Optional[float] = Field(None, description="Costo total")
    
    # Kilometraje
    mileage: Optional[float] = Field(None, description="Kilometraje al momento del llenado")
    
    # Ubicación y proveedor
    gas_station: Optional[str] = Field(None, description="Gasolinera")
    location: Optional[str] = Field(None, description="Ubicación")
    supplier: Optional[str] = Field(None, description="Proveedor")
    
    # Información del conductor
    driver_id: Optional[str] = Field(None, description="ID del conductor")
    driver_name: Optional[str] = Field(None, description="Nombre del conductor")
    
    # Fecha y hora
    fuel_date: datetime = Field(default_factory=datetime.utcnow, description="Fecha y hora del llenado")
    
    # Documentos
    receipt_id: Optional[str] = Field(None, description="ID del recibo")
    documents: List[str] = Field(default_factory=list, description="IDs de documentos")
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    created_by: Optional[str] = Field(None, description="ID del usuario que creó el registro")
    
    # Notas
    notes: Optional[str] = Field(None, description="Notas adicionales")
    
    class Settings:
        name = "fuel_records"
        indexes = [
            "fuel_id",
            "asset_id",
            "asset_code",
            "fuel_date",
            "driver_id",
            "created_at"
        ]

class TireRecord(Document):
    """Registro de llantas"""
    
    # Información básica
    tire_id: str = Field(..., description="ID único del registro de llanta")
    asset_id: str = Field(..., description="ID del activo")
    asset_code: str = Field(..., description="Código del activo")
    
    # Información de la llanta
    tire_position: str = Field(..., description="Posición de la llanta (delantero izquierdo, etc.)")
    tire_size: str = Field(..., description="Tamaño de la llanta")
    tire_brand: Optional[str] = Field(None, description="Marca de la llanta")
    tire_model: Optional[str] = Field(None, description="Modelo de la llanta")
    
    # Fechas
    installation_date: datetime = Field(..., description="Fecha de instalación")
    removal_date: Optional[datetime] = Field(None, description="Fecha de remoción")
    
    # Kilometraje
    installation_mileage: Optional[float] = Field(None, description="Kilometraje de instalación")
    removal_mileage: Optional[float] = Field(None, description="Kilometraje de remoción")
    
    # Costo
    cost: Optional[float] = Field(None, description="Costo de la llanta")
    supplier: Optional[str] = Field(None, description="Proveedor")
    
    # Estado
    condition: Optional[str] = Field(None, description="Condición de la llanta")
    reason_for_change: Optional[str] = Field(None, description="Razón del cambio")
    
    # Documentos
    documents: List[str] = Field(default_factory=list, description="IDs de documentos")
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    created_by: Optional[str] = Field(None, description="ID del usuario que creó el registro")
    
    # Notas
    notes: Optional[str] = Field(None, description="Notas adicionales")
    
    class Settings:
        name = "tire_records"
        indexes = [
            "tire_id",
            "asset_id",
            "asset_code",
            "installation_date",
            "created_at"
        ]

class LogisticsDocument(Document):
    """Documento de logística"""
    
    # Información básica
    document_id: str = Field(..., description="ID único del documento")
    asset_id: str = Field(..., description="ID del activo")
    asset_code: str = Field(..., description="Código del activo")
    
    # Tipo de documento
    document_type: str = Field(..., description="Tipo de documento")
    document_name: str = Field(..., description="Nombre del documento")
    
    # Información del archivo
    file_path: str = Field(..., description="Ruta del archivo")
    file_name: str = Field(..., description="Nombre del archivo")
    file_size: Optional[int] = Field(None, description="Tamaño del archivo")
    file_type: Optional[str] = Field(None, description="Tipo de archivo")
    
    # Fechas importantes
    issue_date: Optional[datetime] = Field(None, description="Fecha de emisión")
    expiry_date: Optional[datetime] = Field(None, description="Fecha de vencimiento")
    
    # Información adicional
    issuer: Optional[str] = Field(None, description="Emisor del documento")
    document_number: Optional[str] = Field(None, description="Número del documento")
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    created_by: Optional[str] = Field(None, description="ID del usuario que creó el registro")
    
    # Notas
    notes: Optional[str] = Field(None, description="Notas adicionales")
    
    class Settings:
        name = "logistics_documents"
        indexes = [
            "document_id",
            "asset_id",
            "asset_code",
            "document_type",
            "expiry_date",
            "created_at"
        ]

class FuelRequestStatus(str, Enum):
    DRAFT = "draft"
    PENDING = "pending"
    APPROVED = "approved"
    REJECTED = "rejected"
    DELIVERED = "delivered"
    CANCELLED = "cancelled"

class FuelRequestItem(Document):
    """Item individual dentro de una solicitud de combustible"""
    
    # Información del activo
    asset_id: str = Field(..., description="ID del activo")
    asset_name: str = Field(..., description="Nombre del activo")
    asset_code: str = Field(..., description="Código del activo")
    
    # Información del operador
    operator_id: str = Field(..., description="ID del operador/conductor")
    operator_name: str = Field(..., description="Nombre del operador")
    
    # Información del combustible
    quantity: float = Field(..., description="Cantidad solicitada")
    fuel_type: FuelType = Field(..., description="Tipo de combustible")
    purpose: str = Field(..., description="Propósito de la solicitud")
    estimated_cost: Optional[float] = Field(None, description="Costo estimado")
    
    # Metadatos
    notes: Optional[str] = Field(None, description="Notas adicionales")
    created_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "fuel_request_items"

class FuelRequest(Document):
    """Solicitud de combustible"""
    
    # Información básica
    request_number: str = Field(..., description="Número de solicitud único")
    requested_by: str = Field(..., description="ID del usuario solicitante")
    requested_by_name: str = Field(..., description="Nombre del solicitante")
    department: str = Field(..., description="Departamento solicitante")
    
    # Estado y fechas
    status: FuelRequestStatus = Field(default=FuelRequestStatus.DRAFT)
    request_date: datetime = Field(default_factory=datetime.utcnow)
    approved_date: Optional[datetime] = Field(None, description="Fecha de aprobación")
    approved_by: Optional[str] = Field(None, description="ID del aprobador")
    approved_by_name: Optional[str] = Field(None, description="Nombre del aprobador")
    delivered_date: Optional[datetime] = Field(None, description="Fecha de entrega")
    delivered_by: Optional[str] = Field(None, description="ID del entregador")
    
    # Totales
    total_quantity: float = Field(default=0.0, description="Cantidad total solicitada")
    total_cost: float = Field(default=0.0, description="Costo total estimado")
    
    # Items de la solicitud
    items: List[str] = Field(default=[], description="IDs de los items de la solicitud")
    
    # Información adicional
    notes: Optional[str] = Field(None, description="Notas de la solicitud")
    rejection_reason: Optional[str] = Field(None, description="Razón de rechazo")
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "fuel_requests"
        indexes = [
            "request_number",
            "requested_by",
            "status",
            "request_date",
            "department",
            "created_at"
        ]

# ============================================================================
# MODELOS PARA SEGUROS
# ============================================================================

class InsuranceType(str, Enum):
    VEHICLE = "vehiculo"
    EQUIPMENT = "equipo"
    VESSEL = "embarcacion"
    LIABILITY = "responsabilidad_civil"
    COMPREHENSIVE = "todo_riesgo"

class InsuranceStatus(str, Enum):
    ACTIVE = "activa"
    EXPIRED = "vencida"
    CANCELLED = "cancelada"
    PENDING = "pendiente"

class InsurancePolicy(Document):
    """Póliza de seguro para activos de logística"""
    
    # Información básica
    policy_number: str = Field(..., description="Número de póliza")
    policy_name: str = Field(..., description="Nombre de la póliza")
    insurance_company: str = Field(..., description="Compañía aseguradora")
    insurance_type: InsuranceType
    status: InsuranceStatus = InsuranceStatus.ACTIVE
    
    # Activo asegurado
    asset_id: Optional[str] = Field(None, description="ID del activo asegurado")
    asset_code: Optional[str] = Field(None, description="Código del activo")
    asset_name: Optional[str] = Field(None, description="Nombre del activo")
    
    # Fechas
    start_date: datetime = Field(..., description="Fecha de inicio")
    end_date: datetime = Field(..., description="Fecha de vencimiento")
    renewal_date: Optional[datetime] = Field(None, description="Fecha de renovación")
    
    # Información financiera
    premium_amount: float = Field(..., description="Prima anual")
    coverage_amount: float = Field(..., description="Monto de cobertura")
    deductible: Optional[float] = Field(None, description="Deducible")
    
    # Coberturas
    coverages: List[str] = Field(default_factory=list, description="Tipos de cobertura")
    
    # Agente y contacto
    agent_name: Optional[str] = Field(None, description="Nombre del agente")
    agent_phone: Optional[str] = Field(None, description="Teléfono del agente")
    agent_email: Optional[str] = Field(None, description="Email del agente")
    
    # Documentos
    policy_document: Optional[str] = Field(None, description="ID del documento de póliza")
    attachments: List[str] = Field(default_factory=list, description="Documentos adjuntos")
    
    # Metadatos
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    created_by: Optional[str] = Field(None, description="Usuario que creó el registro")
    
    # Notas
    notes: Optional[str] = Field(None, description="Notas adicionales")
    
    class Settings:
        name = "insurance_policies"
        indexes = [
            "policy_number",
            "asset_id",
            "insurance_company",
            "status",
            "end_date",
            "created_at"
        ]
