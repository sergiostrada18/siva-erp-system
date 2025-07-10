"""
Esquemas de validación para el módulo de izaje
"""
from typing import Dict, List, Optional, Any
from datetime import datetime
from pydantic import BaseModel, Field, validator


# Esquemas base para equipos de izaje
class LiftingEquipmentBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=100)
    equipment_type: str = Field(..., regex="^(mobile_crane|tower_crane|overhead_crane|gantry_crane)$")
    manufacturer: Optional[str] = None
    model: Optional[str] = None
    serial_number: Optional[str] = None
    max_capacity: float = Field(..., gt=0)
    min_radius: float = Field(..., ge=0)
    max_radius: float = Field(..., gt=0)
    max_height: float = Field(..., gt=0)
    capacity_curve: Optional[Dict[str, float]] = None
    location: Optional[str] = None
    
    @validator('max_radius')
    def validate_radius(cls, v, values):
        if 'min_radius' in values and v <= values['min_radius']:
            raise ValueError('max_radius must be greater than min_radius')
        return v


class LiftingEquipmentCreate(LiftingEquipmentBase):
    certification_number: Optional[str] = None
    certification_expiry: Optional[datetime] = None
    last_inspection: Optional[datetime] = None
    next_inspection: Optional[datetime] = None


class LiftingEquipmentUpdate(BaseModel):
    name: Optional[str] = None
    status: Optional[str] = Field(None, regex="^(available|in_use|maintenance|out_of_service)$")
    location: Optional[str] = None
    capacity_curve: Optional[Dict[str, float]] = None
    last_inspection: Optional[datetime] = None
    next_inspection: Optional[datetime] = None


class LiftingEquipmentResponse(LiftingEquipmentBase):
    id: int
    status: str
    last_inspection: Optional[datetime]
    next_inspection: Optional[datetime]
    certification_number: Optional[str]
    certification_expiry: Optional[datetime]
    created_at: datetime
    updated_at: datetime
    is_active: bool
    
    class Config:
        orm_mode = True


# Esquemas para accesorios de izaje
class LiftingAccessoryBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=100)
    accessory_type: str = Field(..., regex="^(sling|hook|spreader|shackle|block)$")
    material: Optional[str] = Field(None, regex="^(steel|synthetic|chain|alloy)$")
    diameter: Optional[float] = Field(None, gt=0)
    length: Optional[float] = Field(None, gt=0)
    working_load_limit: float = Field(..., gt=0)
    breaking_strength: Optional[float] = Field(None, gt=0)
    weight: Optional[float] = Field(None, ge=0)
    
    @validator('breaking_strength')
    def validate_breaking_strength(cls, v, values):
        if v is not None and 'working_load_limit' in values:
            if v <= values['working_load_limit']:
                raise ValueError('breaking_strength must be greater than working_load_limit')
        return v


class LiftingAccessoryCreate(LiftingAccessoryBase):
    angle_factors: Optional[Dict[str, float]] = None


class LiftingAccessoryResponse(LiftingAccessoryBase):
    id: int
    status: str
    angle_factors: Optional[Dict[str, float]]
    last_inspection: Optional[datetime]
    next_inspection: Optional[datetime]
    created_at: datetime
    updated_at: datetime
    is_active: bool
    
    class Config:
        orm_mode = True


# Esquemas para cálculos de izaje
class SlingConfiguration(BaseModel):
    sling_type: str = Field(..., regex="^(steel|synthetic|chain)$")
    sling_diameter: float = Field(..., gt=0)
    sling_length: float = Field(..., gt=0)
    number_of_legs: int = Field(..., ge=1, le=8)
    sling_angle: float = Field(..., ge=30, le=90)
    working_load_limit: float = Field(..., gt=0)
    
    @validator('sling_angle')
    def validate_sling_angle(cls, v):
        if v < 30:
            raise ValueError('sling_angle must be at least 30 degrees for safety')
        return v


class LoadDimensions(BaseModel):
    length: float = Field(..., gt=0)
    width: float = Field(..., gt=0)
    height: float = Field(..., gt=0)


class CenterOfGravity(BaseModel):
    x: float = 0.0  # Offset longitudinal
    y: float = 0.0  # Offset lateral
    z: float = 0.0  # Offset vertical


class LiftingCalculationBase(BaseModel):
    name: str = Field(..., min_length=1, max_length=100)
    description: Optional[str] = None
    load_weight: float = Field(..., gt=0)
    load_dimensions: LoadDimensions
    center_of_gravity: CenterOfGravity
    lift_height: float = Field(..., gt=0)
    lift_radius: float = Field(..., gt=0)
    sling_configuration: SlingConfiguration
    safety_level: str = Field('general', regex="^(general|critical|personnel)$")


class LiftingCalculationCreate(LiftingCalculationBase):
    pass


class SlingTensionResult(BaseModel):
    tension_per_leg: float
    total_tension: float
    angle_factor: float
    effective_capacity: float


class CraneRecommendation(BaseModel):
    id: int
    name: str
    type: str
    capacity_at_radius: float
    required_capacity: float
    safety_margin: float
    location: Optional[str]
    next_inspection: Optional[datetime]


class LiftingCalculationResult(BaseModel):
    total_weight: float
    accessory_weight: float
    sling_tensions: SlingTensionResult
    safety_factor: float
    required_capacity: float
    overturning_moment: float
    is_safe: bool
    warnings: List[str]
    suitable_cranes: List[CraneRecommendation]


class LiftingCalculationResponse(LiftingCalculationBase):
    id: int
    total_weight: float
    sling_tension: float
    safety_factor: float
    recommended_capacity: float
    suitable_cranes: List[int]
    selected_crane_id: Optional[int]
    is_safe: bool
    safety_warnings: List[str]
    calculated_at: datetime
    
    class Config:
        orm_mode = True


# Esquemas para planes de izaje
class WeatherConditions(BaseModel):
    temperature: Optional[float] = None
    wind_speed: Optional[float] = None
    wind_direction: Optional[str] = None
    visibility: Optional[str] = None
    precipitation: Optional[str] = None


class PreLiftCheckItem(BaseModel):
    item: str
    checked: bool = False
    notes: Optional[str] = None


class LiftingPlanBase(BaseModel):
    title: str = Field(..., min_length=1, max_length=200)
    description: Optional[str] = None
    project_reference: Optional[str] = None
    lift_date: Optional[datetime] = None
    weather_conditions: Optional[WeatherConditions] = None
    ground_conditions: Optional[str] = None
    crane_operator: Optional[str] = None
    signal_person: Optional[str] = None
    lift_supervisor: Optional[str] = None


class LiftingPlanCreate(LiftingPlanBase):
    calculation_id: int
    equipment_id: int
    pre_lift_checklist: Optional[List[PreLiftCheckItem]] = None


class LiftingPlanUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    lift_date: Optional[datetime] = None
    weather_conditions: Optional[WeatherConditions] = None
    ground_conditions: Optional[str] = None
    crane_operator: Optional[str] = None
    signal_person: Optional[str] = None
    lift_supervisor: Optional[str] = None
    pre_lift_checklist: Optional[List[PreLiftCheckItem]] = None
    post_lift_checklist: Optional[List[PreLiftCheckItem]] = None


class LiftingPlanResponse(LiftingPlanBase):
    id: int
    plan_number: str
    calculation_id: int
    equipment_id: int
    pre_lift_checklist: Optional[List[PreLiftCheckItem]]
    post_lift_checklist: Optional[List[PreLiftCheckItem]]
    approved_by: Optional[int]
    approved_at: Optional[datetime]
    approval_status: str
    status: str
    execution_date: Optional[datetime]
    created_by: int
    created_at: datetime
    updated_at: datetime
    
    class Config:
        orm_mode = True


# Esquemas para registros de ejecución
class IncidentRecord(BaseModel):
    time: datetime
    type: str
    description: str
    severity: str = Field(..., regex="^(low|medium|high|critical)$")
    action_taken: str


class LiftingRecordBase(BaseModel):
    actual_start_time: datetime
    actual_end_time: datetime
    actual_weather: Optional[WeatherConditions] = None
    execution_status: str = Field(..., regex="^(successful|aborted|incident)$")
    incidents: Optional[List[IncidentRecord]] = None
    lessons_learned: Optional[str] = None
    equipment_condition: Optional[str] = None


class LiftingRecordCreate(LiftingRecordBase):
    plan_id: int
    post_execution_inspection: Optional[Dict[str, Any]] = None


class LiftingRecordResponse(LiftingRecordBase):
    id: int
    plan_id: int
    post_execution_inspection: Optional[Dict[str, Any]]
    recorded_by: int
    recorded_at: datetime
    
    class Config:
        orm_mode = True


# Esquemas para reportes y estadísticas
class LiftingStatistics(BaseModel):
    total_calculations: int
    total_plans: int
    total_executions: int
    success_rate: float
    equipment_utilization: Dict[str, float]
    common_warnings: List[Dict[str, Any]]
    average_safety_margin: float


class EquipmentUtilization(BaseModel):
    equipment_id: int
    equipment_name: str
    total_uses: int
    total_hours: float
    success_rate: float
    last_used: Optional[datetime]
    next_maintenance: Optional[datetime]
