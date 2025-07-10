"""
Modelos de datos para equipos de izaje
"""
from sqlalchemy import Column, Integer, String, Float, DateTime, Boolean, Text, ForeignKey, JSON
from sqlalchemy.orm import relationship
from sqlalchemy.sql import func
from ..db.database import Base


class LiftingEquipment(Base):
    """Modelo para equipos de izaje (grúas, etc.)"""
    __tablename__ = "lifting_equipment"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, nullable=False)
    equipment_type = Column(String, nullable=False)  # 'mobile_crane', 'tower_crane', 'overhead_crane'
    manufacturer = Column(String)
    model = Column(String)
    serial_number = Column(String, unique=True)
    max_capacity = Column(Float, nullable=False)  # Capacidad máxima en toneladas
    min_radius = Column(Float, nullable=False)  # Radio mínimo en metros
    max_radius = Column(Float, nullable=False)  # Radio máximo en metros
    max_height = Column(Float, nullable=False)  # Altura máxima en metros
    
    # Curva de capacidades (JSON con datos radio-capacidad)
    capacity_curve = Column(JSON)  # {radio: capacidad, ...}
    
    # Estado y disponibilidad
    status = Column(String, default='available')  # 'available', 'in_use', 'maintenance', 'out_of_service'
    location = Column(String)
    
    # Certificaciones y mantenimiento
    last_inspection = Column(DateTime)
    next_inspection = Column(DateTime)
    certification_number = Column(String)
    certification_expiry = Column(DateTime)
    
    # Metadatos
    created_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())
    is_active = Column(Boolean, default=True)
    
    # Relaciones
    lifting_plans = relationship("LiftingPlan", back_populates="equipment")


class LiftingAccessory(Base):
    """Accesorios de izaje (eslingas, ganchos, etc.)"""
    __tablename__ = "lifting_accessories"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, nullable=False)
    accessory_type = Column(String, nullable=False)  # 'sling', 'hook', 'spreader', 'shackle'
    material = Column(String)  # 'steel', 'synthetic', 'chain'
    diameter = Column(Float)  # Diámetro en mm
    length = Column(Float)  # Longitud en metros
    working_load_limit = Column(Float, nullable=False)  # Límite de carga de trabajo en toneladas
    breaking_strength = Column(Float)  # Resistencia a la ruptura en toneladas
    weight = Column(Float)  # Peso del accesorio en kg
    
    # Factores de reducción por ángulo (para eslingas)
    angle_factors = Column(JSON)  # {angulo: factor, ...}
    
    # Estado y certificación
    status = Column(String, default='available')
    last_inspection = Column(DateTime)
    next_inspection = Column(DateTime)
    
    # Metadatos
    created_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())
    is_active = Column(Boolean, default=True)


class LiftingCalculation(Base):
    """Cálculos de izaje realizados"""
    __tablename__ = "lifting_calculations"
    
    id = Column(Integer, primary_key=True, index=True)
    name = Column(String, nullable=False)
    description = Column(Text)
    
    # Datos de la carga
    load_weight = Column(Float, nullable=False)  # Peso en toneladas
    load_dimensions = Column(JSON)  # {length, width, height}
    center_of_gravity = Column(JSON)  # {x, y, z} desde el punto de izaje
    
    # Configuración de izaje
    lift_height = Column(Float, nullable=False)  # Altura de izaje en metros
    lift_radius = Column(Float, nullable=False)  # Radio de trabajo en metros
    sling_configuration = Column(JSON)  # Configuración de eslingas
    number_of_legs = Column(Integer, default=2)  # Número de ramales
    sling_angle = Column(Float)  # Ángulo entre ramales en grados
    
    # Resultados del cálculo
    total_weight = Column(Float)  # Peso total incluyendo accesorios
    sling_tension = Column(Float)  # Tensión por ramal
    safety_factor = Column(Float)  # Factor de seguridad aplicado
    recommended_capacity = Column(Float)  # Capacidad recomendada de grúa
    
    # Grúas recomendadas
    suitable_cranes = Column(JSON)  # Lista de IDs de grúas recomendadas
    selected_crane_id = Column(Integer, ForeignKey('lifting_equipment.id'))
    
    # Validación de seguridad
    is_safe = Column(Boolean, default=False)
    safety_warnings = Column(JSON)  # Lista de advertencias
    
    # Metadatos
    calculated_by = Column(Integer, ForeignKey('users.id'))
    calculated_at = Column(DateTime, default=func.now())
    
    # Relaciones
    selected_crane = relationship("LiftingEquipment")
    lifting_plan = relationship("LiftingPlan", back_populates="calculation", uselist=False)


class LiftingPlan(Base):
    """Plan de izaje documentado"""
    __tablename__ = "lifting_plans"
    
    id = Column(Integer, primary_key=True, index=True)
    plan_number = Column(String, unique=True, nullable=False)
    title = Column(String, nullable=False)
    description = Column(Text)
    
    # Referencias
    calculation_id = Column(Integer, ForeignKey('lifting_calculations.id'), nullable=False)
    equipment_id = Column(Integer, ForeignKey('lifting_equipment.id'), nullable=False)
    project_reference = Column(String)
    
    # Datos de la maniobra
    lift_date = Column(DateTime)
    weather_conditions = Column(JSON)  # Condiciones climáticas
    ground_conditions = Column(String)
    
    # Personal involucrado
    crane_operator = Column(String)
    signal_person = Column(String)
    lift_supervisor = Column(String)
    
    # Checklist de seguridad
    pre_lift_checklist = Column(JSON)  # Lista de verificaciones pre-izaje
    post_lift_checklist = Column(JSON)  # Lista de verificaciones post-izaje
    
    # Aprobaciones
    approved_by = Column(Integer, ForeignKey('users.id'))
    approved_at = Column(DateTime)
    approval_status = Column(String, default='pending')  # 'pending', 'approved', 'rejected'
    
    # Estado del plan
    status = Column(String, default='draft')  # 'draft', 'approved', 'executed', 'cancelled'
    execution_date = Column(DateTime)
    
    # Metadatos
    created_by = Column(Integer, ForeignKey('users.id'))
    created_at = Column(DateTime, default=func.now())
    updated_at = Column(DateTime, default=func.now(), onupdate=func.now())
    
    # Relaciones
    calculation = relationship("LiftingCalculation", back_populates="lifting_plan")
    equipment = relationship("LiftingEquipment", back_populates="lifting_plans")


class LiftingRecord(Base):
    """Registro de maniobras ejecutadas"""
    __tablename__ = "lifting_records"
    
    id = Column(Integer, primary_key=True, index=True)
    plan_id = Column(Integer, ForeignKey('lifting_plans.id'), nullable=False)
    
    # Datos de ejecución
    actual_start_time = Column(DateTime)
    actual_end_time = Column(DateTime)
    actual_weather = Column(JSON)
    
    # Resultados
    execution_status = Column(String)  # 'successful', 'aborted', 'incident'
    incidents = Column(JSON)  # Registro de incidentes
    lessons_learned = Column(Text)
    
    # Validación post-ejecución
    post_execution_inspection = Column(JSON)
    equipment_condition = Column(String)
    
    # Metadatos
    recorded_by = Column(Integer, ForeignKey('users.id'))
    recorded_at = Column(DateTime, default=func.now())
    
    # Relaciones
    plan = relationship("LiftingPlan")
