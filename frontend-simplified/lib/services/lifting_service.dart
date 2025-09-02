import '../models/lifting_equipment.dart';
import 'api_service.dart';

class LiftingService {
  final ApiService _apiService;

  LiftingService(this._apiService);

  // Endpoints para equipos de izaje
  Future<List<LiftingEquipment>> getEquipment({
    String? status,
    String? equipmentType,
    String? location,
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': skip,
        'limit': limit,
      };

      if (status != null) queryParams['status'] = status;
      if (equipmentType != null) queryParams['equipment_type'] = equipmentType;
      if (location != null) queryParams['location'] = location;

      final response = await _apiService.dio.get(
        '/lifting/equipment',
        queryParameters: queryParams,
      );

      final List<dynamic> data = response.data;
      return data.map((json) => LiftingEquipment.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al obtener equipos: $e');
    }
  }

  Future<LiftingEquipment> getEquipmentDetail(int equipmentId) async {
    try {
      final response = await _apiService.dio.get('/lifting/equipment/$equipmentId');
      return LiftingEquipment.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al obtener equipo: $e');
    }
  }

  Future<LiftingEquipment> createEquipment(Map<String, dynamic> equipmentData) async {
    try {
      final response = await _apiService.dio.post(
        '/lifting/equipment',
        data: equipmentData,
      );
      return LiftingEquipment.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al crear equipo: $e');
    }
  }

  Future<LiftingEquipment> updateEquipment(int equipmentId, Map<String, dynamic> updates) async {
    try {
      final response = await _apiService.dio.put(
        '/lifting/equipment/$equipmentId',
        data: updates,
      );
      return LiftingEquipment.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al actualizar equipo: $e');
    }
  }

  Future<void> deleteEquipment(int equipmentId) async {
    try {
      await _apiService.dio.delete('/lifting/equipment/$equipmentId');
    } catch (e) {
      throw Exception('Error al eliminar equipo: $e');
    }
  }

  // Endpoints para accesorios
  Future<List<LiftingAccessory>> getAccessories({
    String? accessoryType,
    String? material,
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': skip,
        'limit': limit,
      };

      if (accessoryType != null) queryParams['accessory_type'] = accessoryType;
      if (material != null) queryParams['material'] = material;

      final response = await _apiService.dio.get(
        '/lifting/accessories',
        queryParameters: queryParams,
      );

      final List<dynamic> data = response.data;
      return data.map((json) => LiftingAccessory.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al obtener accesorios: $e');
    }
  }

  Future<LiftingAccessory> createAccessory(Map<String, dynamic> accessoryData) async {
    try {
      final response = await _apiService.dio.post(
        '/lifting/accessories',
        data: accessoryData,
      );
      return LiftingAccessory.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al crear accesorio: $e');
    }
  }

  // Endpoints para cálculos
  Future<LiftingCalculationResult> previewCalculation(LiftingCalculation calculation) async {
    try {
      final response = await _apiService.dio.post(
        '/lifting/calculations/preview',
        data: calculation.toJson(),
      );
      return LiftingCalculationResult.fromJson(response.data);
    } catch (e) {
      throw Exception('Error en vista previa del cálculo: $e');
    }
  }

  Future<LiftingCalculation> createCalculation(LiftingCalculation calculation) async {
    try {
      final response = await _apiService.dio.post(
        '/lifting/calculations',
        data: calculation.toJson(),
      );
      return LiftingCalculation.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al crear cálculo: $e');
    }
  }

  Future<List<LiftingCalculation>> getCalculations({
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final response = await _apiService.dio.get(
        '/lifting/calculations',
        queryParameters: {
          'skip': skip,
          'limit': limit,
        },
      );

      final List<dynamic> data = response.data;
      return data.map((json) => LiftingCalculation.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al obtener cálculos: $e');
    }
  }

  Future<LiftingCalculation> getCalculationDetail(int calculationId) async {
    try {
      final response = await _apiService.dio.get('/lifting/calculations/$calculationId');
      return LiftingCalculation.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al obtener cálculo: $e');
    }
  }

  Future<List<CraneRecommendation>> getCraneRecommendations({
    required double requiredCapacity,
    required double liftRadius,
    required double liftHeight,
    String? location,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'required_capacity': requiredCapacity,
        'lift_radius': liftRadius,
        'lift_height': liftHeight,
      };

      if (location != null) queryParams['location'] = location;

      final response = await _apiService.dio.get(
        '/lifting/cranes/recommendations',
        queryParameters: queryParams,
      );

      final List<dynamic> data = response.data;
      return data.map((json) => CraneRecommendation.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al obtener recomendaciones: $e');
    }
  }

  // Endpoints para planes de izaje
  Future<LiftingPlan> createPlan(LiftingPlan plan) async {
    try {
      final response = await _apiService.dio.post(
        '/lifting/plans',
        data: plan.toJson(),
      );
      return LiftingPlan.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al crear plan: $e');
    }
  }

  Future<List<LiftingPlan>> getPlans({
    String? status,
    String? approvalStatus,
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': skip,
        'limit': limit,
      };

      if (status != null) queryParams['status'] = status;
      if (approvalStatus != null) queryParams['approval_status'] = approvalStatus;

      final response = await _apiService.dio.get(
        '/lifting/plans',
        queryParameters: queryParams,
      );

      final List<dynamic> data = response.data;
      return data.map((json) => LiftingPlan.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al obtener planes: $e');
    }
  }

  Future<LiftingPlan> getPlanDetail(int planId) async {
    try {
      final response = await _apiService.dio.get('/lifting/plans/$planId');
      return LiftingPlan.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al obtener plan: $e');
    }
  }

  Future<LiftingPlan> updatePlan(int planId, Map<String, dynamic> updates) async {
    try {
      final response = await _apiService.dio.put(
        '/lifting/plans/$planId',
        data: updates,
      );
      return LiftingPlan.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al actualizar plan: $e');
    }
  }

  Future<void> approvePlan(int planId) async {
    try {
      await _apiService.dio.post('/lifting/plans/$planId/approve');
    } catch (e) {
      throw Exception('Error al aprobar plan: $e');
    }
  }

  // Métodos auxiliares para cálculos
  double calculateSlingTension(double weight, int numberOfLegs, double angle) {
    double angleFactor = _getAngleFactor(angle);
    return weight / (numberOfLegs * angleFactor);
  }

  double _getAngleFactor(double angle) {
    // Factores de reducción por ángulo
    final angleFactors = <double, double>{
      90.0: 1.000,
      60.0: 0.866,
      45.0: 0.707,
      30.0: 0.500,
    };

    // Buscar factor exacto
    if (angleFactors.containsKey(angle)) {
      return angleFactors[angle]!;
    }

    // Interpolación lineal
    final angles = angleFactors.keys.toList()..sort();
    
    if (angle >= angles.last) return angleFactors[angles.last]!;
    if (angle <= angles.first) return angleFactors[angles.first]!;

    for (int i = 0; i < angles.length - 1; i++) {
      if (angles[i] <= angle && angle <= angles[i + 1]) {
        double a1 = angles[i];
        double a2 = angles[i + 1];
        double f1 = angleFactors[a1]!;
        double f2 = angleFactors[a2]!;

        double ratio = (angle - a1) / (a2 - a1);
        return f1 + ratio * (f2 - f1);
      }
    }

    return 0.707; // Default a 45 grados
  }

  double calculateSafetyFactor(String safetyLevel) {
    switch (safetyLevel) {
      case 'general':
        return 2.0;
      case 'critical':
        return 3.0;
      case 'personnel':
        return 4.0;
      default:
        return 2.0;
    }
  }

  double calculateAccessoryWeight(SlingConfiguration slingConfig) {
    // Peso aproximado de accesorios
    double slingWeight = 0.0;
    
    // Peso por metro de eslinga según tipo
    switch (slingConfig.slingType) {
      case 'steel':
        slingWeight = (slingConfig.slingDiameter / 10) * 
                     (slingConfig.slingDiameter / 10) * 0.062;
        break;
      case 'synthetic':
        slingWeight = (slingConfig.slingDiameter / 10) * 
                     (slingConfig.slingDiameter / 10) * 0.001;
        break;
      case 'chain':
        slingWeight = (slingConfig.slingDiameter / 10) * 
                     (slingConfig.slingDiameter / 10) * 0.08;
        break;
    }

    double totalSlingWeight = slingWeight * slingConfig.slingLength * 
                             slingConfig.numberOfLegs;
    
    // Peso de ganchos y herrajes (estimado)
    double accessoryWeight = 0.1; // 100 kg

    return (totalSlingWeight + accessoryWeight) / 1000; // Convertir a toneladas
  }

  List<String> validateConfiguration(SlingConfiguration slingConfig, double weight) {
    List<String> warnings = [];

    // Validar ángulo de eslinga
    if (slingConfig.slingAngle < 30) {
      warnings.add('Ángulo de eslinga muy bajo (${slingConfig.slingAngle}°). Mínimo recomendado: 30°');
    }

    // Validar capacidad de trabajo
    double tension = calculateSlingTension(weight, slingConfig.numberOfLegs, slingConfig.slingAngle);
    if (tension > slingConfig.workingLoadLimit) {
      warnings.add('Tensión por ramal (${tension.toStringAsFixed(2)}t) excede el límite de trabajo (${slingConfig.workingLoadLimit}t)');
    }

    // Validar número de ramales
    if (slingConfig.numberOfLegs < 2) {
      warnings.add('Se recomienda usar al menos 2 ramales para mayor estabilidad');
    }

    return warnings;
  }

  // Métodos específicos para grúas
  Future<List<LiftingEquipment>> getCranes({
    String? status,
    String? location,
    int skip = 0,
    int limit = 100,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'skip': skip,
        'limit': limit,
        'equipment_type': 'crane', // Filtrar solo grúas
      };

      if (status != null) queryParams['status'] = status;
      if (location != null) queryParams['location'] = location;

      final response = await _apiService.dio.get(
        '/lifting/equipment',
        queryParameters: queryParams,
      );

      final List<dynamic> data = response.data;
      return data.map((json) => LiftingEquipment.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error al obtener grúas: $e');
    }
  }

  Future<LiftingEquipment> createCrane(LiftingEquipment crane) async {
    try {
      final response = await _apiService.dio.post(
        '/lifting/equipment',
        data: crane.toJson(),
      );
      return LiftingEquipment.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al crear grúa: $e');
    }
  }

  Future<LiftingEquipment> updateCrane(LiftingEquipment crane) async {
    try {
      final response = await _apiService.dio.put(
        '/lifting/equipment/${crane.id}',
        data: crane.toJson(),
      );
      return LiftingEquipment.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al actualizar grúa: $e');
    }
  }

  Future<void> deleteCrane(String craneId) async {
    try {
      await _apiService.dio.delete('/lifting/equipment/$craneId');
    } catch (e) {
      throw Exception('Error al eliminar grúa: $e');
    }
  }

  Future<void> deleteAccessory(String accessoryId) async {
    try {
      await _apiService.dio.delete('/lifting/accessories/$accessoryId');
    } catch (e) {
      throw Exception('Error al eliminar accesorio: $e');
    }
  }

  Future<LiftingAccessory> updateAccessory(LiftingAccessory accessory) async {
    try {
      final response = await _apiService.dio.put(
        '/lifting/accessories/${accessory.id}',
        data: accessory.toJson(),
      );
      return LiftingAccessory.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al actualizar accesorio: $e');
    }
  }

  Future<LiftingPlan> createLiftingPlan(LiftingPlan plan) async {
    try {
      final response = await _apiService.dio.post(
        '/lifting/plans',
        data: plan.toJson(),
      );
      return LiftingPlan.fromJson(response.data);
    } catch (e) {
      throw Exception('Error al crear plan de izaje: $e');
    }
  }
}
