"""
Servicio de cálculos de izaje
"""
import math
from typing import List, Dict, Optional, Tuple
from sqlalchemy.orm import Session
from ..models.lifting_equipment import LiftingEquipment, LiftingCalculation, LiftingAccessory
from ..schemas.lifting import LiftingCalculationCreate, LiftingCalculationResponse


class LiftingCalculationService:
    """Servicio para cálculos de izaje de cargas"""
    
    # Factores de seguridad estándar
    SAFETY_FACTORS = {
        'general': 2.0,
        'critical': 3.0,
        'personnel': 4.0,
        'dynamic': 1.5  # Factor adicional para cargas dinámicas
    }
    
    # Factores de reducción por ángulo de eslinga
    SLING_ANGLE_FACTORS = {
        90: 1.000,  # Vertical
        60: 0.866,  # 60 grados
        45: 0.707,  # 45 grados
        30: 0.500,  # 30 grados
        0: 0.000    # Horizontal (no permitido)
    }
    
    def __init__(self, db: Session):
        self.db = db
    
    def calculate_lifting_requirements(self, 
                                    load_weight: float,
                                    load_dimensions: Dict[str, float],
                                    center_of_gravity: Dict[str, float],
                                    lift_height: float,
                                    lift_radius: float,
                                    sling_configuration: Dict,
                                    safety_level: str = 'general') -> Dict:
        """
        Calcula los requerimientos de izaje para una carga específica
        
        Args:
            load_weight: Peso de la carga en toneladas
            load_dimensions: Dimensiones {length, width, height}
            center_of_gravity: Centro de gravedad {x, y, z}
            lift_height: Altura de izaje en metros
            lift_radius: Radio de trabajo en metros
            sling_configuration: Configuración de eslingas
            safety_level: Nivel de seguridad ('general', 'critical', 'personnel')
        
        Returns:
            Dict con los resultados del cálculo
        """
        
        # 1. Calcular peso total (carga + accesorios)
        accessory_weight = self._calculate_accessory_weight(sling_configuration)
        total_weight = load_weight + accessory_weight
        
        # 2. Calcular tensiones en eslingas
        sling_tensions = self._calculate_sling_tensions(
            total_weight, 
            sling_configuration
        )
        
        # 3. Aplicar factores de seguridad
        safety_factor = self.SAFETY_FACTORS.get(safety_level, 2.0)
        required_capacity = total_weight * safety_factor
        
        # 4. Validar configuración
        is_safe, warnings = self._validate_configuration(
            sling_tensions,
            sling_configuration,
            safety_factor
        )
        
        # 5. Calcular momento de vuelco
        overturning_moment = self._calculate_overturning_moment(
            total_weight,
            center_of_gravity,
            lift_radius
        )
        
        return {
            'total_weight': total_weight,
            'accessory_weight': accessory_weight,
            'sling_tensions': sling_tensions,
            'safety_factor': safety_factor,
            'required_capacity': required_capacity,
            'overturning_moment': overturning_moment,
            'is_safe': is_safe,
            'warnings': warnings
        }
    
    def _calculate_sling_tensions(self, 
                                total_weight: float,
                                sling_config: Dict) -> Dict[str, float]:
        """Calcula tensiones en eslingas según configuración"""
        
        number_of_legs = sling_config.get('number_of_legs', 2)
        sling_angle = sling_config.get('sling_angle', 60)  # Grados
        
        # Factor de reducción por ángulo
        angle_factor = self._get_angle_factor(sling_angle)
        
        # Tensión por ramal
        if number_of_legs > 0 and angle_factor > 0:
            tension_per_leg = total_weight / (number_of_legs * angle_factor)
        else:
            tension_per_leg = float('inf')  # Configuración inválida
        
        return {
            'tension_per_leg': tension_per_leg,
            'total_tension': tension_per_leg * number_of_legs,
            'angle_factor': angle_factor,
            'effective_capacity': tension_per_leg * number_of_legs * angle_factor
        }
    
    def _get_angle_factor(self, angle: float) -> float:
        """Obtiene factor de reducción por ángulo de eslinga"""
        
        # Interpolación lineal para ángulos intermedios
        angles = sorted(self.SLING_ANGLE_FACTORS.keys())
        
        if angle >= angles[-1]:
            return self.SLING_ANGLE_FACTORS[angles[-1]]
        if angle <= angles[0]:
            return self.SLING_ANGLE_FACTORS[angles[0]]
        
        # Buscar ángulos adyacentes
        for i in range(len(angles) - 1):
            if angles[i] <= angle <= angles[i + 1]:
                # Interpolación lineal
                factor1 = self.SLING_ANGLE_FACTORS[angles[i]]
                factor2 = self.SLING_ANGLE_FACTORS[angles[i + 1]]
                ratio = (angle - angles[i]) / (angles[i + 1] - angles[i])
                return factor1 + ratio * (factor2 - factor1)
        
        return 0.707  # Default a 45 grados
    
    def _calculate_accessory_weight(self, sling_config: Dict) -> float:
        """Calcula peso de accesorios de izaje"""
        
        accessory_weight = 0.0
        
        # Peso de eslingas
        sling_type = sling_config.get('sling_type', 'steel')
        sling_diameter = sling_config.get('sling_diameter', 20)  # mm
        sling_length = sling_config.get('sling_length', 3)  # metros
        number_of_legs = sling_config.get('number_of_legs', 2)
        
        # Peso aproximado por metro de eslinga (kg/m)
        sling_weights = {
            'steel': (sling_diameter / 10) ** 2 * 0.062,  # Aproximación para acero
            'synthetic': (sling_diameter / 10) ** 2 * 0.001,  # Fibra sintética
            'chain': (sling_diameter / 10) ** 2 * 0.08   # Cadena
        }
        
        weight_per_meter = sling_weights.get(sling_type, 0.1)
        accessory_weight += weight_per_meter * sling_length * number_of_legs
        
        # Peso de ganchos y herrajes (estimado)
        accessory_weight += 0.1  # 100 kg aproximado
        
        return accessory_weight / 1000  # Convertir a toneladas
    
    def _calculate_overturning_moment(self, 
                                    total_weight: float,
                                    center_of_gravity: Dict[str, float],
                                    lift_radius: float) -> float:
        """Calcula momento de vuelco"""
        
        # Distancia horizontal del centro de gravedad
        cg_offset = center_of_gravity.get('x', 0)
        effective_radius = lift_radius + cg_offset
        
        # Momento de vuelco
        overturning_moment = total_weight * effective_radius
        
        return overturning_moment
    
    def _validate_configuration(self, 
                               sling_tensions: Dict,
                               sling_config: Dict,
                               safety_factor: float) -> Tuple[bool, List[str]]:
        """Valida la configuración de izaje"""
        
        warnings = []
        is_safe = True
        
        # Validar ángulo de eslinga
        sling_angle = sling_config.get('sling_angle', 60)
        if sling_angle < 30:
            warnings.append(f"Ángulo de eslinga muy bajo ({sling_angle}°). Mínimo recomendado: 30°")
            is_safe = False
        
        # Validar tensión por ramal
        tension_per_leg = sling_tensions.get('tension_per_leg', 0)
        if tension_per_leg == float('inf'):
            warnings.append("Configuración de eslinga inválida")
            is_safe = False
        
        # Validar factor de seguridad
        if safety_factor < 2.0:
            warnings.append(f"Factor de seguridad bajo ({safety_factor}). Mínimo recomendado: 2.0")
            is_safe = False
        
        return is_safe, warnings
    
    def find_suitable_cranes(self, 
                           required_capacity: float,
                           lift_radius: float,
                           lift_height: float,
                           location: Optional[str] = None) -> List[Dict]:
        """
        Encuentra grúas disponibles que cumplan con los requerimientos
        
        Args:
            required_capacity: Capacidad requerida en toneladas
            lift_radius: Radio de trabajo en metros
            lift_height: Altura de izaje en metros
            location: Ubicación preferida
        
        Returns:
            Lista de grúas recomendadas con sus capacidades
        """
        
        # Consultar grúas disponibles
        query = self.db.query(LiftingEquipment).filter(
            LiftingEquipment.status == 'available',
            LiftingEquipment.is_active == True,
            LiftingEquipment.max_radius >= lift_radius,
            LiftingEquipment.max_height >= lift_height
        )
        
        if location:
            query = query.filter(LiftingEquipment.location == location)
        
        available_cranes = query.all()
        
        suitable_cranes = []
        
        for crane in available_cranes:
            # Obtener capacidad en el radio específico
            capacity_at_radius = self._get_capacity_at_radius(crane, lift_radius)
            
            if capacity_at_radius >= required_capacity:
                # Calcular margen de seguridad
                safety_margin = (capacity_at_radius - required_capacity) / required_capacity * 100
                
                suitable_cranes.append({
                    'id': crane.id,
                    'name': crane.name,
                    'type': crane.equipment_type,
                    'capacity_at_radius': capacity_at_radius,
                    'required_capacity': required_capacity,
                    'safety_margin': safety_margin,
                    'location': crane.location,
                    'next_inspection': crane.next_inspection
                })
        
        # Ordenar por margen de seguridad (mayor margen primero)
        suitable_cranes.sort(key=lambda x: x['safety_margin'], reverse=True)
        
        return suitable_cranes
    
    def _get_capacity_at_radius(self, crane: LiftingEquipment, radius: float) -> float:
        """Obtiene la capacidad de una grúa en un radio específico"""
        
        if not crane.capacity_curve:
            # Si no hay curva, usar capacidad máxima con reducción lineal
            capacity_reduction = (radius - crane.min_radius) / (crane.max_radius - crane.min_radius)
            return crane.max_capacity * (1 - capacity_reduction * 0.5)
        
        # Usar curva de capacidades
        capacity_curve = crane.capacity_curve
        
        # Buscar capacidad exacta o interpolar
        if str(radius) in capacity_curve:
            return capacity_curve[str(radius)]
        
        # Interpolación lineal
        radii = sorted([float(r) for r in capacity_curve.keys()])
        
        if radius <= radii[0]:
            return capacity_curve[str(radii[0])]
        if radius >= radii[-1]:
            return capacity_curve[str(radii[-1])]
        
        # Encontrar radios adyacentes
        for i in range(len(radii) - 1):
            if radii[i] <= radius <= radii[i + 1]:
                r1, r2 = radii[i], radii[i + 1]
                c1, c2 = capacity_curve[str(r1)], capacity_curve[str(r2)]
                
                # Interpolación lineal
                ratio = (radius - r1) / (r2 - r1)
                return c1 + ratio * (c2 - c1)
        
        return 0.0
    
    def create_calculation(self, calculation_data: LiftingCalculationCreate) -> LiftingCalculation:
        """Crea y guarda un cálculo de izaje"""
        
        # Realizar cálculos
        results = self.calculate_lifting_requirements(
            load_weight=calculation_data.load_weight,
            load_dimensions=calculation_data.load_dimensions,
            center_of_gravity=calculation_data.center_of_gravity,
            lift_height=calculation_data.lift_height,
            lift_radius=calculation_data.lift_radius,
            sling_configuration=calculation_data.sling_configuration
        )
        
        # Encontrar grúas recomendadas
        suitable_cranes = self.find_suitable_cranes(
            required_capacity=results['required_capacity'],
            lift_radius=calculation_data.lift_radius,
            lift_height=calculation_data.lift_height
        )
        
        # Crear registro en base de datos
        calculation = LiftingCalculation(
            name=calculation_data.name,
            description=calculation_data.description,
            load_weight=calculation_data.load_weight,
            load_dimensions=calculation_data.load_dimensions,
            center_of_gravity=calculation_data.center_of_gravity,
            lift_height=calculation_data.lift_height,
            lift_radius=calculation_data.lift_radius,
            sling_configuration=calculation_data.sling_configuration,
            number_of_legs=calculation_data.sling_configuration.get('number_of_legs', 2),
            sling_angle=calculation_data.sling_configuration.get('sling_angle', 60),
            total_weight=results['total_weight'],
            sling_tension=results['sling_tensions']['tension_per_leg'],
            safety_factor=results['safety_factor'],
            recommended_capacity=results['required_capacity'],
            suitable_cranes=[crane['id'] for crane in suitable_cranes],
            is_safe=results['is_safe'],
            safety_warnings=results['warnings']
        )
        
        self.db.add(calculation)
        self.db.commit()
        self.db.refresh(calculation)
        
        return calculation
