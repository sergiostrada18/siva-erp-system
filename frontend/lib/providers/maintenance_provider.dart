import 'package:flutter/foundation.dart';
import '../services/maintenance_service.dart';

class MaintenanceProvider with ChangeNotifier {
  final MaintenanceService _maintenanceService = MaintenanceService();

  List<Map<String, dynamic>> _maintenanceRecords = [];
  Map<String, dynamic> _maintenanceStats = {};
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get maintenanceRecords => _maintenanceRecords;
  Map<String, dynamic> get maintenanceStats => _maintenanceStats;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchMaintenanceRecords({
    int skip = 0,
    int limit = 100,
    String? assetCode,
    String? status,
    String? maintenanceType,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      _maintenanceRecords = await _maintenanceService.getMaintenanceRecords(
        skip: skip,
        limit: limit,
        assetCode: assetCode,
        status: status,
        maintenanceType: maintenanceType,
      );
      
      // Calcular estadísticas localmente
      _calculateStats();
      
      _setLoading(false);
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
    }
  }

  Future<void> fetchMaintenanceStats() async {
    try {
      _maintenanceStats = await _maintenanceService.getMaintenanceStats();
      notifyListeners();
    } catch (e) {
      // Si falla, usar estadísticas calculadas localmente
      _calculateStats();
    }
  }

  void _calculateStats() {
    int scheduled = 0;
    int inProgress = 0;
    int completed = 0;
    int overdue = 0;

    final now = DateTime.now();
    
    for (final record in _maintenanceRecords) {
      final status = record['status'] ?? '';
      
      switch (status) {
        case 'scheduled':
          scheduled++;
          // Verificar si está vencido
          final scheduledDateStr = record['scheduled_date'];
          if (scheduledDateStr != null) {
            try {
              final scheduledDate = DateTime.parse(scheduledDateStr);
              if (scheduledDate.isBefore(now)) {
                overdue++;
              }
            } catch (e) {
              // Ignorar errores de parsing de fecha
            }
          }
          break;
        case 'in_progress':
          inProgress++;
          break;
        case 'completed':
          completed++;
          break;
      }
    }

    _maintenanceStats = {
      'scheduled': scheduled,
      'in_progress': inProgress,
      'completed': completed,
      'overdue': overdue,
    };
  }

  Future<bool> createMaintenanceRecord(Map<String, dynamic> maintenanceData) async {
    _setLoading(true);
    _setError(null);

    try {
      await _maintenanceService.createMaintenanceRecord(maintenanceData);
      // Recargar la lista después de crear
      await fetchMaintenanceRecords();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateMaintenanceRecord(
    String recordId,
    Map<String, dynamic> maintenanceData,
  ) async {
    _setLoading(true);
    _setError(null);

    try {
      await _maintenanceService.updateMaintenanceRecord(recordId, maintenanceData);
      // Recargar la lista después de actualizar
      await fetchMaintenanceRecords();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
  }

  void _setError(String? error) {
    _error = error;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
