from beanie import Document
from pydantic import Field
from typing import Optional, List, Dict, Any
from datetime import datetime, date
from enum import Enum

class IncidentSeverity(str, Enum):
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"
    CRITICAL = "critical"

class IncidentType(str, Enum):
    ACCIDENT = "accident"
    NEAR_MISS = "near_miss"
    UNSAFE_CONDITION = "unsafe_condition"
    ENVIRONMENTAL = "environmental"
    EQUIPMENT_FAILURE = "equipment_failure"
    PPE_VIOLATION = "ppe_violation"

class IncidentStatus(str, Enum):
    REPORTED = "reported"
    INVESTIGATING = "investigating"
    RESOLVED = "resolved"
    CLOSED = "closed"

class PPEType(str, Enum):
    HELMET = "helmet"
    SAFETY_GLASSES = "safety_glasses"
    GLOVES = "gloves"
    SAFETY_BOOTS = "safety_boots"
    VEST = "vest"
    RESPIRATOR = "respirator"
    HARNESS = "harness"
    EAR_PROTECTION = "ear_protection"

class PPECondition(str, Enum):
    EXCELLENT = "excellent"
    GOOD = "good"
    FAIR = "fair"
    POOR = "poor"
    DAMAGED = "damaged"

class CertificationStatus(str, Enum):
    ACTIVE = "active"
    EXPIRED = "expired"
    PENDING_RENEWAL = "pending_renewal"
    SUSPENDED = "suspended"

class RiskLevel(str, Enum):
    VERY_LOW = "very_low"
    LOW = "low"
    MEDIUM = "medium"
    HIGH = "high"
    VERY_HIGH = "very_high"

class WeatherCondition(str, Enum):
    SUNNY = "sunny"
    CLOUDY = "cloudy"
    RAINY = "rainy"
    WINDY = "windy"
    STORMY = "stormy"

class SafetyIncident(Document):
    incident_id: str = Field(..., description="Código único del incidente")
    
    # Información básica
    title: str = Field(..., min_length=1, max_length=200)
    description: str = Field(..., min_length=10)
    incident_type: IncidentType
    severity: IncidentSeverity
    
    # Ubicación y tiempo
    location: str = Field(..., description="Ubicación del incidente")
    incident_date: datetime = Field(..., description="Fecha y hora del incidente")
    
    # Personal involucrado
    reported_by: str = Field(..., description="ID del empleado que reporta")
    involved_personnel: List[str] = Field(default_factory=list, description="IDs de personal involucrado")
    witnesses: List[str] = Field(default_factory=list, description="IDs de testigos")
    
    # Investigación
    status: IncidentStatus = IncidentStatus.REPORTED
    assigned_investigator: Optional[str] = None
    investigation_notes: Optional[str] = None
    root_cause_analysis: Optional[str] = None
    
    # Acciones correctivas
    immediate_actions: List[str] = Field(default_factory=list)
    corrective_actions: List[Dict[str, Any]] = Field(default_factory=list)
    preventive_actions: List[str] = Field(default_factory=list)
    
    # Archivos adjuntos
    photos: List[str] = Field(default_factory=list)
    documents: List[str] = Field(default_factory=list)
    
    # Auditoría
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    closed_at: Optional[datetime] = None
    
    class Settings:
        name = "safety_incidents"
        indexes = [
            "incident_id",
            "incident_type",
            "severity",
            "status",
            "incident_date",
            "location"
        ]

class DailyFieldReport(Document):
    report_id: str = Field(..., description="Código único del reporte")
    
    # Información básica
    date: date = Field(..., description="Fecha del reporte")
    site_location: str = Field(..., description="Ubicación del sitio")
    shift: str = Field(..., description="Turno (mañana, tarde, noche)")
    
    # Personal presente
    supervisor: str = Field(..., description="ID del supervisor")
    crew_members: List[str] = Field(default_factory=list, description="IDs del personal presente")
    visitors: List[Dict[str, str]] = Field(default_factory=list, description="Visitantes")
    
    # Condiciones ambientales
    weather_condition: WeatherCondition
    temperature: Optional[float] = None
    humidity: Optional[float] = None
    wind_speed: Optional[float] = None
    
    # Actividades realizadas
    activities_performed: List[Dict[str, Any]] = Field(default_factory=list)
    equipment_used: List[str] = Field(default_factory=list)
    materials_used: List[Dict[str, Any]] = Field(default_factory=list)
    
    # Observaciones de seguridad
    safety_observations: List[str] = Field(default_factory=list)
    unsafe_conditions: List[str] = Field(default_factory=list)
    near_misses: List[str] = Field(default_factory=list)
    
    # Cumplimiento de PPE
    ppe_compliance_rate: float = Field(default=100.0, ge=0, le=100)
    ppe_violations: List[Dict[str, str]] = Field(default_factory=list)
    
    # Incidentes del día
    incidents_reported: List[str] = Field(default_factory=list, description="IDs de incidentes")
    
    # Notas adicionales
    notes: Optional[str] = None
    recommendations: List[str] = Field(default_factory=list)
    
    # Firma digital
    reported_by: str = Field(..., description="ID del empleado que reporta")
    supervisor_approval: bool = False
    approved_by: Optional[str] = None
    approval_date: Optional[datetime] = None
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "daily_field_reports"
        indexes = [
            "report_id",
            "date",
            "site_location",
            "supervisor"
        ]

class PPEManagement(Document):
    ppe_id: str = Field(..., description="Código único del PPE")
    
    # Información del equipo
    ppe_type: PPEType
    brand: Optional[str] = None
    model: Optional[str] = None
    serial_number: Optional[str] = None
    
    # Asignación
    assigned_to: str = Field(..., description="ID del empleado asignado")
    assignment_date: datetime = Field(default_factory=datetime.utcnow)
    
    # Estado y condición
    condition: PPECondition = PPECondition.EXCELLENT
    last_inspection_date: Optional[date] = None
    next_inspection_date: Optional[date] = None
    
    # Fechas importantes
    purchase_date: Optional[date] = None
    expiration_date: Optional[date] = None
    retirement_date: Optional[date] = None
    
    # Mantenimiento
    maintenance_history: List[Dict[str, Any]] = Field(default_factory=list)
    replacement_needed: bool = False
    replacement_reason: Optional[str] = None
    
    # Costo
    purchase_cost: Optional[float] = None
    supplier: Optional[str] = None
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "ppe_management"
        indexes = [
            "ppe_id",
            "ppe_type",
            "assigned_to",
            "condition"
        ]

class SafetyCertification(Document):
    certification_id: str = Field(..., description="Código único de la certificación")
    
    # Información básica
    employee_id: str = Field(..., description="ID del empleado")
    certification_name: str = Field(..., description="Nombre de la certificación")
    certification_type: str = Field(..., description="Tipo de certificación")
    
    # Fechas
    issue_date: date = Field(..., description="Fecha de emisión")
    expiration_date: date = Field(..., description="Fecha de vencimiento")
    
    # Estado
    status: CertificationStatus = CertificationStatus.ACTIVE
    
    # Proveedor de capacitación
    training_provider: str = Field(..., description="Proveedor de la capacitación")
    instructor: Optional[str] = None
    
    # Documentos
    certificate_file_path: Optional[str] = None
    
    # Renovación
    renewal_reminder_sent: bool = False
    renewal_date: Optional[date] = None
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "safety_certifications"
        indexes = [
            "certification_id",
            "employee_id",
            "certification_type",
            "status",
            "expiration_date"
        ]

class RiskAssessment(Document):
    assessment_id: str = Field(..., description="Código único de la evaluación")
    
    # Información básica
    activity_name: str = Field(..., description="Nombre de la actividad")
    location: str = Field(..., description="Ubicación")
    department: str = Field(..., description="Departamento")
    
    # Evaluación
    assessed_by: str = Field(..., description="ID del evaluador")
    assessment_date: date = Field(default_factory=date.today)
    
    # Riesgos identificados
    identified_risks: List[Dict[str, Any]] = Field(default_factory=list)
    overall_risk_level: RiskLevel
    
    # Medidas de control
    control_measures: List[str] = Field(default_factory=list)
    ppe_required: List[PPEType] = Field(default_factory=list)
    training_required: List[str] = Field(default_factory=list)
    
    # Seguimiento
    review_date: date
    approved_by: Optional[str] = None
    approval_date: Optional[date] = None
    
    # Archivos adjuntos
    attachments: List[str] = Field(default_factory=list)
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    updated_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "risk_assessments"
        indexes = [
            "assessment_id",
            "activity_name",
            "department",
            "overall_risk_level",
            "assessment_date"
        ]

class HSEMetrics(Document):
    date: date
    department: Optional[str] = None
    
    # Métricas de incidentes
    total_incidents: int = 0
    accidents: int = 0
    near_misses: int = 0
    days_without_incident: int = 0
    
    # Métricas de PPE
    ppe_compliance_rate: float = 0.0
    ppe_violations: int = 0
    ppe_inspections_completed: int = 0
    
    # Métricas de capacitación
    active_certifications: int = 0
    expired_certifications: int = 0
    pending_renewals: int = 0
    
    # Métricas de evaluación de riesgos
    risk_assessments_completed: int = 0
    high_risk_activities: int = 0
    
    created_at: datetime = Field(default_factory=datetime.utcnow)
    
    class Settings:
        name = "hse_metrics"
