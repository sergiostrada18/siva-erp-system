"""
Endpoints para el módulo de izaje de cargas
"""
from typing import List, Optional
from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from ...db.database import get_db
from ...core.deps import get_current_user
from ...models.user import User
from ...models.lifting_equipment import LiftingEquipment, LiftingCalculation, LiftingAccessory, LiftingPlan
from ...schemas.lifting import (
    LiftingEquipmentCreate, LiftingEquipmentUpdate, LiftingEquipmentResponse,
    LiftingAccessoryCreate, LiftingAccessoryResponse,
    LiftingCalculationCreate, LiftingCalculationResponse, LiftingCalculationResult,
    LiftingPlanCreate, LiftingPlanUpdate, LiftingPlanResponse,
    CraneRecommendation, LiftingStatistics
)
from ...services.lifting_service import LiftingCalculationService

router = APIRouter()


# Endpoints para equipos de izaje
@router.get("/equipment", response_model=List[LiftingEquipmentResponse])
async def get_lifting_equipment(
    skip: int = 0,
    limit: int = 100,
    status: Optional[str] = Query(None, regex="^(available|in_use|maintenance|out_of_service)$"),
    equipment_type: Optional[str] = Query(None, regex="^(mobile_crane|tower_crane|overhead_crane|gantry_crane)$"),
    location: Optional[str] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Obtener lista de equipos de izaje"""
    query = db.query(LiftingEquipment).filter(LiftingEquipment.is_active == True)
    
    if status:
        query = query.filter(LiftingEquipment.status == status)
    if equipment_type:
        query = query.filter(LiftingEquipment.equipment_type == equipment_type)
    if location:
        query = query.filter(LiftingEquipment.location == location)
    
    equipment = query.offset(skip).limit(limit).all()
    return equipment


@router.post("/equipment", response_model=LiftingEquipmentResponse)
async def create_lifting_equipment(
    equipment: LiftingEquipmentCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Crear nuevo equipo de izaje"""
    
    # Verificar que el número de serie no exista
    if equipment.serial_number:
        existing = db.query(LiftingEquipment).filter(
            LiftingEquipment.serial_number == equipment.serial_number
        ).first()
        if existing:
            raise HTTPException(
                status_code=400,
                detail="Serial number already exists"
            )
    
    db_equipment = LiftingEquipment(**equipment.dict())
    db.add(db_equipment)
    db.commit()
    db.refresh(db_equipment)
    return db_equipment


@router.get("/equipment/{equipment_id}", response_model=LiftingEquipmentResponse)
async def get_lifting_equipment_detail(
    equipment_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Obtener detalles de un equipo específico"""
    equipment = db.query(LiftingEquipment).filter(
        LiftingEquipment.id == equipment_id,
        LiftingEquipment.is_active == True
    ).first()
    
    if not equipment:
        raise HTTPException(status_code=404, detail="Equipment not found")
    
    return equipment


@router.put("/equipment/{equipment_id}", response_model=LiftingEquipmentResponse)
async def update_lifting_equipment(
    equipment_id: int,
    equipment_update: LiftingEquipmentUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Actualizar equipo de izaje"""
    equipment = db.query(LiftingEquipment).filter(
        LiftingEquipment.id == equipment_id,
        LiftingEquipment.is_active == True
    ).first()
    
    if not equipment:
        raise HTTPException(status_code=404, detail="Equipment not found")
    
    update_data = equipment_update.dict(exclude_unset=True)
    for field, value in update_data.items():
        setattr(equipment, field, value)
    
    db.commit()
    db.refresh(equipment)
    return equipment


@router.delete("/equipment/{equipment_id}")
async def delete_lifting_equipment(
    equipment_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Eliminar equipo de izaje (soft delete)"""
    equipment = db.query(LiftingEquipment).filter(
        LiftingEquipment.id == equipment_id
    ).first()
    
    if not equipment:
        raise HTTPException(status_code=404, detail="Equipment not found")
    
    equipment.is_active = False
    db.commit()
    return {"message": "Equipment deleted successfully"}


# Endpoints para accesorios de izaje
@router.get("/accessories", response_model=List[LiftingAccessoryResponse])
async def get_lifting_accessories(
    skip: int = 0,
    limit: int = 100,
    accessory_type: Optional[str] = Query(None, regex="^(sling|hook|spreader|shackle|block)$"),
    material: Optional[str] = Query(None, regex="^(steel|synthetic|chain|alloy)$"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Obtener lista de accesorios de izaje"""
    query = db.query(LiftingAccessory).filter(LiftingAccessory.is_active == True)
    
    if accessory_type:
        query = query.filter(LiftingAccessory.accessory_type == accessory_type)
    if material:
        query = query.filter(LiftingAccessory.material == material)
    
    accessories = query.offset(skip).limit(limit).all()
    return accessories


@router.post("/accessories", response_model=LiftingAccessoryResponse)
async def create_lifting_accessory(
    accessory: LiftingAccessoryCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Crear nuevo accesorio de izaje"""
    db_accessory = LiftingAccessory(**accessory.dict())
    db.add(db_accessory)
    db.commit()
    db.refresh(db_accessory)
    return db_accessory


# Endpoints para cálculos de izaje
@router.post("/calculations", response_model=LiftingCalculationResponse)
async def create_lifting_calculation(
    calculation: LiftingCalculationCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Crear nuevo cálculo de izaje"""
    service = LiftingCalculationService(db)
    
    try:
        db_calculation = service.create_calculation(calculation)
        db_calculation.calculated_by = current_user.id
        db.commit()
        db.refresh(db_calculation)
        return db_calculation
    except Exception as e:
        db.rollback()
        raise HTTPException(status_code=400, detail=str(e))


@router.get("/calculations", response_model=List[LiftingCalculationResponse])
async def get_lifting_calculations(
    skip: int = 0,
    limit: int = 100,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Obtener lista de cálculos de izaje"""
    calculations = db.query(LiftingCalculation).offset(skip).limit(limit).all()
    return calculations


@router.get("/calculations/{calculation_id}", response_model=LiftingCalculationResponse)
async def get_lifting_calculation_detail(
    calculation_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Obtener detalles de un cálculo específico"""
    calculation = db.query(LiftingCalculation).filter(
        LiftingCalculation.id == calculation_id
    ).first()
    
    if not calculation:
        raise HTTPException(status_code=404, detail="Calculation not found")
    
    return calculation


@router.post("/calculations/preview", response_model=LiftingCalculationResult)
async def preview_lifting_calculation(
    calculation: LiftingCalculationCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Vista previa de cálculo de izaje sin guardar"""
    service = LiftingCalculationService(db)
    
    try:
        # Realizar cálculos
        results = service.calculate_lifting_requirements(
            load_weight=calculation.load_weight,
            load_dimensions=calculation.load_dimensions.dict(),
            center_of_gravity=calculation.center_of_gravity.dict(),
            lift_height=calculation.lift_height,
            lift_radius=calculation.lift_radius,
            sling_configuration=calculation.sling_configuration.dict(),
            safety_level=calculation.safety_level
        )
        
        # Encontrar grúas recomendadas
        suitable_cranes = service.find_suitable_cranes(
            required_capacity=results['required_capacity'],
            lift_radius=calculation.lift_radius,
            lift_height=calculation.lift_height
        )
        
        # Convertir resultados al formato esperado
        return LiftingCalculationResult(
            total_weight=results['total_weight'],
            accessory_weight=results['accessory_weight'],
            sling_tensions=results['sling_tensions'],
            safety_factor=results['safety_factor'],
            required_capacity=results['required_capacity'],
            overturning_moment=results['overturning_moment'],
            is_safe=results['is_safe'],
            warnings=results['warnings'],
            suitable_cranes=suitable_cranes
        )
        
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))


@router.get("/cranes/recommendations", response_model=List[CraneRecommendation])
async def get_crane_recommendations(
    required_capacity: float = Query(..., gt=0),
    lift_radius: float = Query(..., gt=0),
    lift_height: float = Query(..., gt=0),
    location: Optional[str] = None,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Obtener recomendaciones de grúas para requerimientos específicos"""
    service = LiftingCalculationService(db)
    
    try:
        recommendations = service.find_suitable_cranes(
            required_capacity=required_capacity,
            lift_radius=lift_radius,
            lift_height=lift_height,
            location=location
        )
        return recommendations
    except Exception as e:
        raise HTTPException(status_code=400, detail=str(e))


# Endpoints para planes de izaje
@router.post("/plans", response_model=LiftingPlanResponse)
async def create_lifting_plan(
    plan: LiftingPlanCreate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Crear nuevo plan de izaje"""
    
    # Verificar que el cálculo existe
    calculation = db.query(LiftingCalculation).filter(
        LiftingCalculation.id == plan.calculation_id
    ).first()
    if not calculation:
        raise HTTPException(status_code=404, detail="Calculation not found")
    
    # Verificar que el equipo existe
    equipment = db.query(LiftingEquipment).filter(
        LiftingEquipment.id == plan.equipment_id
    ).first()
    if not equipment:
        raise HTTPException(status_code=404, detail="Equipment not found")
    
    # Generar número de plan
    plan_count = db.query(LiftingPlan).count()
    plan_number = f"LP-{plan_count + 1:06d}"
    
    db_plan = LiftingPlan(
        plan_number=plan_number,
        created_by=current_user.id,
        **plan.dict()
    )
    
    db.add(db_plan)
    db.commit()
    db.refresh(db_plan)
    return db_plan


@router.get("/plans", response_model=List[LiftingPlanResponse])
async def get_lifting_plans(
    skip: int = 0,
    limit: int = 100,
    status: Optional[str] = Query(None, regex="^(draft|approved|executed|cancelled)$"),
    approval_status: Optional[str] = Query(None, regex="^(pending|approved|rejected)$"),
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Obtener lista de planes de izaje"""
    query = db.query(LiftingPlan)
    
    if status:
        query = query.filter(LiftingPlan.status == status)
    if approval_status:
        query = query.filter(LiftingPlan.approval_status == approval_status)
    
    plans = query.offset(skip).limit(limit).all()
    return plans


@router.get("/plans/{plan_id}", response_model=LiftingPlanResponse)
async def get_lifting_plan_detail(
    plan_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Obtener detalles de un plan específico"""
    plan = db.query(LiftingPlan).filter(LiftingPlan.id == plan_id).first()
    
    if not plan:
        raise HTTPException(status_code=404, detail="Plan not found")
    
    return plan


@router.put("/plans/{plan_id}", response_model=LiftingPlanResponse)
async def update_lifting_plan(
    plan_id: int,
    plan_update: LiftingPlanUpdate,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Actualizar plan de izaje"""
    plan = db.query(LiftingPlan).filter(LiftingPlan.id == plan_id).first()
    
    if not plan:
        raise HTTPException(status_code=404, detail="Plan not found")
    
    update_data = plan_update.dict(exclude_unset=True)
    for field, value in update_data.items():
        setattr(plan, field, value)
    
    db.commit()
    db.refresh(plan)
    return plan


@router.post("/plans/{plan_id}/approve")
async def approve_lifting_plan(
    plan_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Aprobar plan de izaje"""
    plan = db.query(LiftingPlan).filter(LiftingPlan.id == plan_id).first()
    
    if not plan:
        raise HTTPException(status_code=404, detail="Plan not found")
    
    plan.approval_status = "approved"
    plan.approved_by = current_user.id
    plan.approved_at = datetime.utcnow()
    plan.status = "approved"
    
    db.commit()
    return {"message": "Plan approved successfully"}


# Endpoints para estadísticas y reportes
@router.get("/statistics", response_model=LiftingStatistics)
async def get_lifting_statistics(
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user)
):
    """Obtener estadísticas del módulo de izaje"""
    
    total_calculations = db.query(LiftingCalculation).count()
    total_plans = db.query(LiftingPlan).count()
    
    # Calcular tasa de éxito
    successful_plans = db.query(LiftingPlan).filter(
        LiftingPlan.status == "executed"
    ).count()
    success_rate = (successful_plans / total_plans * 100) if total_plans > 0 else 0
    
    # Utilización de equipos
    equipment_usage = db.query(LiftingEquipment).all()
    equipment_utilization = {}
    for equipment in equipment_usage:
        usage_count = db.query(LiftingPlan).filter(
            LiftingPlan.equipment_id == equipment.id
        ).count()
        equipment_utilization[equipment.name] = usage_count
    
    return LiftingStatistics(
        total_calculations=total_calculations,
        total_plans=total_plans,
        total_executions=successful_plans,
        success_rate=success_rate,
        equipment_utilization=equipment_utilization,
        common_warnings=[],
        average_safety_margin=0.0
    )
