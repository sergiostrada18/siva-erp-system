// 📋 REF: API_INTEGRATION_GUIDE.md - Logistics Provider
// 📋 REF: DEVELOPMENT_STANDARDS.md - Provider Standards

import 'package:flutter/foundation.dart';
import '../models/logistics_models.dart';
import '../services/logistics_service.dart';

/// Provider para gestión de Logística y Mantenimiento
class LogisticsProvider extends ChangeNotifier {
  final LogisticsService _logisticsService;
  
  // Estados
  bool _isLoading = false;
  String? _errorMessage;
  
  // Datos
  List<LogisticsAsset> _assets = [];
  List<MaintenanceRecord> _maintenanceRecords = [];
  List<FuelRecord> _fuelRecords = [];
  List<TireRecord> _tireRecords = [];
  LogisticsStats? _stats;
  List<MaintenanceAlert> _alerts = [];
  
  // Datos de seguros
  List<InsurancePolicy> _insurancePolicies = [];
  List<InsuranceAlert> _insuranceAlerts = [];
  List<InsuranceRenewal> _insuranceRenewals = [];
  
  // Filtros
  String? _assetTypeFilter;
  String? _statusFilter;
  String? _locationFilter;
  String? _searchQuery;
  
  // Paginación
  int _currentPage = 0;
  int _pageSize = 20;
  bool _hasMore = true;

  LogisticsProvider(this._logisticsService);

  // Getters
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<LogisticsAsset> get assets => _assets;
  List<MaintenanceRecord> get maintenanceRecords => _maintenanceRecords;
  List<FuelRecord> get fuelRecords => _fuelRecords;
  List<TireRecord> get tireRecords => _tireRecords;
  LogisticsStats? get stats => _stats;
  List<MaintenanceAlert> get alerts => _alerts;
  
  // Getters de seguros
  List<InsurancePolicy> get insurancePolicies => _insurancePolicies;
  List<InsuranceAlert> get insuranceAlerts => _insuranceAlerts;
  List<InsuranceRenewal> get insuranceRenewals => _insuranceRenewals;
  
  String? get assetTypeFilter => _assetTypeFilter;
  String? get statusFilter => _statusFilter;
  String? get locationFilter => _locationFilter;
  String? get searchQuery => _searchQuery;
  bool get hasMore => _hasMore;

  /// Establecer filtros
  void setFilters({
    String? assetType,
    String? status,
    String? location,
    String? search,
  }) {
    _assetTypeFilter = assetType;
    _statusFilter = status;
    _locationFilter = location;
    _searchQuery = search;
    _currentPage = 0;
    _hasMore = true;
    _assets.clear();
    notifyListeners();
  }

  /// Limpiar filtros
  void clearFilters() {
    _assetTypeFilter = null;
    _statusFilter = null;
    _locationFilter = null;
    _searchQuery = null;
    _currentPage = 0;
    _hasMore = true;
    _assets.clear();
    notifyListeners();
  }

  /// Obtener activos de logística
  Future<void> fetchAssets({bool refresh = false}) async {
    if (_isLoading && !refresh) return;
    
    if (refresh) {
      _currentPage = 0;
      _hasMore = true;
      _assets.clear();
    }
    
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Llamar al servicio con los parámetros correctos
      final newAssets = await _logisticsService.getAssets(
        assetType: _assetTypeFilter,
        status: _statusFilter,
        location: _locationFilter,
        search: _searchQuery,
        page: _currentPage,
        size: _pageSize,
      );
      
      if (refresh) {
        _assets = newAssets;
      } else {
        _assets.addAll(newAssets);
      }
      
      _hasMore = newAssets.length == _pageSize;
      _currentPage++;
      
    } catch (e) {
      _errorMessage = 'Error al cargar activos: ${e.toString()}';
      print('Error in fetchAssets: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Obtener activo por ID
  Future<LogisticsAsset?> getAssetById(String id) async {
    try {
      return await _logisticsService.getAssetById(id);
    } catch (e) {
      _errorMessage = 'Error al obtener activo: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  /// Crear activo
  Future<bool> createAsset(Map<String, dynamic> assetData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Convertir Map a LogisticsAsset antes de enviar
      final asset = LogisticsAsset.fromJson(assetData);
      final newAsset = await _logisticsService.createAsset(asset);
      _assets.insert(0, newAsset);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al crear activo: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Actualizar activo
  Future<bool> updateAsset(String id, Map<String, dynamic> updateData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Convertir Map a LogisticsAsset antes de enviar
      final asset = LogisticsAsset.fromJson(updateData);
      final updatedAsset = await _logisticsService.updateAsset(id, asset);
      final index = _assets.indexWhere((asset) => asset.id == id);
      if (index != -1) {
        _assets[index] = updatedAsset;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _errorMessage = 'Error al actualizar activo: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Eliminar activo
  Future<bool> deleteAsset(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _logisticsService.deleteAsset(id);
      _assets.removeWhere((asset) => asset.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al eliminar activo: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Obtener registros de mantenimiento
  Future<void> fetchMaintenanceRecords([String? assetId]) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _maintenanceRecords = await _logisticsService.getMaintenanceRecords(
        assetId: assetId,
      );
    } catch (e) {
      _errorMessage = 'Error al cargar mantenimientos: ${e.toString()}';
      print('Error in fetchMaintenanceRecords: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Crear registro de mantenimiento
  Future<bool> createMaintenanceRecord(Map<String, dynamic> maintenanceData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final record = MaintenanceRecord.fromJson(maintenanceData);
      final newRecord = await _logisticsService.createMaintenanceRecord(record);
      _maintenanceRecords.insert(0, newRecord);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al crear mantenimiento: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Obtener registros de combustible
  Future<void> fetchFuelRecords([String? assetId]) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _fuelRecords = await _logisticsService.getFuelRecords(
        assetId: assetId,
      );
    } catch (e) {
      _errorMessage = 'Error al cargar registros de combustible: ${e.toString()}';
      print('Error in fetchFuelRecords: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Crear registro de combustible
  Future<bool> createFuelRecord(Map<String, dynamic> fuelData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final record = FuelRecord.fromJson(fuelData);
      final newRecord = await _logisticsService.createFuelRecord(record);
      _fuelRecords.insert(0, newRecord);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al crear registro de combustible: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Obtener estadísticas
  Future<void> fetchStats() async {
    try {
      _stats = await _logisticsService.getStats();
      notifyListeners();
    } catch (e) {
      print('Error fetching stats: $e');
      // Crear estadísticas por defecto si hay error
      _stats = LogisticsStats();
      _errorMessage = null; // No mostrar error al usuario para stats
      notifyListeners();
    }
  }

  /// Obtener alertas de mantenimiento
  Future<void> fetchMaintenanceAlerts() async {
    try {
      _alerts = await _logisticsService.getMaintenanceAlerts();
      notifyListeners();
    } catch (e) {
      print('Error fetching maintenance alerts: $e');
      _alerts = [];
      notifyListeners();
    }
  }

  /// Obtener pólizas de seguro
  Future<void> fetchInsurancePolicies() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _insurancePolicies = await _logisticsService.getInsurancePolicies();
    } catch (e) {
      _errorMessage = 'Error al cargar pólizas de seguro: ${e.toString()}';
      print('Error in fetchInsurancePolicies: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Crear póliza de seguro
  Future<bool> createInsurancePolicy(Map<String, dynamic> policyData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final policy = InsurancePolicy.fromJson(policyData);
      final newPolicy = await _logisticsService.createInsurancePolicy(policy);
      _insurancePolicies.insert(0, newPolicy);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al crear póliza de seguro: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Obtener alertas de seguro
  Future<void> fetchInsuranceAlerts() async {
    try {
      _insuranceAlerts = await _logisticsService.getInsuranceAlerts();
      notifyListeners();
    } catch (e) {
      print('Error fetching insurance alerts: $e');
      _insuranceAlerts = [];
      notifyListeners();
    }
  }

  /// Obtener registros de llantas
  Future<void> fetchTireRecords([String? assetId]) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tireRecords = await _logisticsService.getTireRecords(
        assetId: assetId,
      );
    } catch (e) {
      _errorMessage = 'Error al cargar registros de llantas: ${e.toString()}';
      print('Error in fetchTireRecords: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Crear registro de llanta
  Future<bool> createTireRecord(Map<String, dynamic> tireData) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final record = TireRecord.fromJson(tireData);
      final newRecord = await _logisticsService.createTireRecord(record);
      _tireRecords.insert(0, newRecord);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Error al crear registro de llanta: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Aprobar solicitud de combustible
  Future<bool> approveFuelRequest(String requestId) async {
    try {
      await _logisticsService.approveFuelRequest(requestId, 'Aprobado desde la aplicación');
      
      // Actualizar el estado local
      final index = _fuelRecords.indexWhere((record) => record.id == requestId);
      if (index != -1) {
        final updatedRecord = FuelRecord(
          id: _fuelRecords[index].id,
          assetId: _fuelRecords[index].assetId,
          assetName: _fuelRecords[index].assetName,
          assetCode: _fuelRecords[index].assetCode,
          requestedBy: _fuelRecords[index].requestedBy,
          quantity: _fuelRecords[index].quantity,
          fuelType: _fuelRecords[index].fuelType,
          status: 'approved',
          requestDate: _fuelRecords[index].requestDate,
          approvedDate: DateTime.now(),
          approvedBy: 'Sistema', // Esto debería venir del usuario actual
          purpose: _fuelRecords[index].purpose,
          cost: _fuelRecords[index].cost,
          notes: _fuelRecords[index].notes,
          createdAt: _fuelRecords[index].createdAt,
          updatedAt: DateTime.now(),
        );
        _fuelRecords[index] = updatedRecord;
        notifyListeners();
      }
      
      return true;
    } catch (e) {
      _errorMessage = 'Error al aprobar solicitud: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Rechazar solicitud de combustible
  Future<bool> rejectFuelRequest(String requestId) async {
    try {
      await _logisticsService.rejectFuelRequest(requestId, 'Rechazado desde la aplicación');
      
      // Actualizar el estado local
      final index = _fuelRecords.indexWhere((record) => record.id == requestId);
      if (index != -1) {
        final updatedRecord = FuelRecord(
          id: _fuelRecords[index].id,
          assetId: _fuelRecords[index].assetId,
          assetName: _fuelRecords[index].assetName,
          assetCode: _fuelRecords[index].assetCode,
          requestedBy: _fuelRecords[index].requestedBy,
          quantity: _fuelRecords[index].quantity,
          fuelType: _fuelRecords[index].fuelType,
          status: 'rejected',
          requestDate: _fuelRecords[index].requestDate,
          approvedDate: null,
          approvedBy: null,
          purpose: _fuelRecords[index].purpose,
          cost: _fuelRecords[index].cost,
          notes: _fuelRecords[index].notes,
          createdAt: _fuelRecords[index].createdAt,
          updatedAt: DateTime.now(),
        );
        _fuelRecords[index] = updatedRecord;
        notifyListeners();
      }
      
      return true;
    } catch (e) {
      _errorMessage = 'Error al rechazar solicitud: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Limpiar errores
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  /// Refrescar todos los datos
  Future<void> refreshAll() async {
    await Future.wait([
      fetchAssets(refresh: true),
      fetchStats(),
      fetchMaintenanceAlerts(),
      fetchInsuranceAlerts(),
    ]);
  }
}
