import 'package:flutter/material.dart';
import '../models/lifting_equipment.dart';
import '../services/lifting_service.dart';
import '../services/api_service.dart';

class LiftingProvider with ChangeNotifier {
  final LiftingService _liftingService;
  
  LiftingProvider() : _liftingService = LiftingService(ApiService());

  // Estado de carga
  bool _isLoading = false;
  String? _error;

  // Datos de equipos
  List<LiftingEquipment> _equipment = [];
  List<LiftingAccessory> _accessories = [];
  List<LiftingCalculation> _calculations = [];
  List<LiftingPlan> _plans = [];

  // Getters
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<LiftingEquipment> get equipment => _equipment;
  List<LiftingAccessory> get accessories => _accessories;
  List<LiftingCalculation> get calculations => _calculations;
  List<LiftingPlan> get plans => _plans;

  // Setters privados
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  // Métodos para equipos de izaje
  Future<void> loadEquipment({
    String? status,
    String? equipmentType,
    String? location,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      _equipment = await _liftingService.getEquipment(
        status: status,
        equipmentType: equipmentType,
        location: location,
      );
    } catch (e) {
      _setError('Error cargando equipos: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<LiftingEquipment?> createEquipment(Map<String, dynamic> equipmentData) async {
    _setLoading(true);
    _setError(null);

    try {
      final equipment = await _liftingService.createEquipment(equipmentData);
      _equipment.add(equipment);
      notifyListeners();
      return equipment;
    } catch (e) {
      _setError('Error creando equipo: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateEquipment(int equipmentId, Map<String, dynamic> updates) async {
    _setLoading(true);
    _setError(null);

    try {
      final equipment = await _liftingService.updateEquipment(equipmentId, updates);
      final index = _equipment.indexWhere((e) => e.id == equipmentId);
      if (index != -1) {
        _equipment[index] = equipment;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError('Error actualizando equipo: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> deleteEquipment(int equipmentId) async {
    _setLoading(true);
    _setError(null);

    try {
      await _liftingService.deleteEquipment(equipmentId);
      _equipment.removeWhere((e) => e.id == equipmentId);
      notifyListeners();
      return true;
    } catch (e) {
      _setError('Error eliminando equipo: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Métodos para accesorios
  Future<void> loadAccessories({
    String? accessoryType,
    String? material,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      _accessories = await _liftingService.getAccessories(
        accessoryType: accessoryType,
        material: material,
      );
    } catch (e) {
      _setError('Error cargando accesorios: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<LiftingAccessory?> createAccessory(Map<String, dynamic> accessoryData) async {
    _setLoading(true);
    _setError(null);

    try {
      final accessory = await _liftingService.createAccessory(accessoryData);
      _accessories.add(accessory);
      notifyListeners();
      return accessory;
    } catch (e) {
      _setError('Error creando accesorio: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  // Métodos para cálculos
  Future<LiftingCalculationResult?> previewCalculation(LiftingCalculation calculation) async {
    _setLoading(true);
    _setError(null);

    try {
      return await _liftingService.previewCalculation(calculation);
    } catch (e) {
      _setError('Error en vista previa: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<LiftingCalculation?> createCalculation(LiftingCalculation calculation) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _liftingService.createCalculation(calculation);
      _calculations.add(result);
      notifyListeners();
      return result;
    } catch (e) {
      _setError('Error creando cálculo: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadCalculations() async {
    _setLoading(true);
    _setError(null);

    try {
      _calculations = await _liftingService.getCalculations();
    } catch (e) {
      _setError('Error cargando cálculos: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<List<CraneRecommendation>> getCraneRecommendations({
    required double requiredCapacity,
    required double liftRadius,
    required double liftHeight,
    String? location,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      return await _liftingService.getCraneRecommendations(
        requiredCapacity: requiredCapacity,
        liftRadius: liftRadius,
        liftHeight: liftHeight,
        location: location,
      );
    } catch (e) {
      _setError('Error obteniendo recomendaciones: $e');
      return [];
    } finally {
      _setLoading(false);
    }
  }

  // Métodos para planes de izaje
  Future<LiftingPlan?> createPlan(LiftingPlan plan) async {
    _setLoading(true);
    _setError(null);

    try {
      final result = await _liftingService.createPlan(plan);
      _plans.add(result);
      notifyListeners();
      return result;
    } catch (e) {
      _setError('Error creando plan: $e');
      return null;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadPlans({
    String? status,
    String? approvalStatus,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      _plans = await _liftingService.getPlans(
        status: status,
        approvalStatus: approvalStatus,
      );
    } catch (e) {
      _setError('Error cargando planes: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updatePlan(int planId, Map<String, dynamic> updates) async {
    _setLoading(true);
    _setError(null);

    try {
      final plan = await _liftingService.updatePlan(planId, updates);
      final index = _plans.indexWhere((p) => p.id == planId);
      if (index != -1) {
        _plans[index] = plan;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError('Error actualizando plan: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> approvePlan(int planId) async {
    _setLoading(true);
    _setError(null);

    try {
      await _liftingService.approvePlan(planId);
      final index = _plans.indexWhere((p) => p.id == planId);
      if (index != -1) {
        _plans[index] = _plans[index].copyWith(approvalStatus: 'approved');
        notifyListeners();
      }
      return true;
    } catch (e) {
      _setError('Error aprobando plan: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Métodos de utilidad
  List<String> validateConfiguration(SlingConfiguration slingConfig, double weight) {
    return _liftingService.validateConfiguration(slingConfig, weight);
  }

  double calculateSlingTension(double weight, int numberOfLegs, double angle) {
    return _liftingService.calculateSlingTension(weight, numberOfLegs, angle);
  }

  double calculateSafetyFactor(String safetyLevel) {
    return _liftingService.calculateSafetyFactor(safetyLevel);
  }

  double calculateAccessoryWeight(SlingConfiguration slingConfig) {
    return _liftingService.calculateAccessoryWeight(slingConfig);
  }

  // Limpiar datos
  void clearData() {
    _equipment.clear();
    _accessories.clear();
    _calculations.clear();
    _plans.clear();
    _error = null;
    notifyListeners();
  }
}
