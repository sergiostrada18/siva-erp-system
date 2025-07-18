import 'package:flutter/foundation.dart';
import '../models/bonus.dart';
import '../services/api_service.dart';

class BonusProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Bonus> _bonuses = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Bonus> get bonuses => _bonuses;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Obtener todas las bonificaciones
  Future<void> fetchBonuses() async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.get('/hr/bonuses');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        _bonuses = data.map((json) => Bonus.fromJson(json)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = 'Error al cargar bonificaciones: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      // Datos simulados para desarrollo
      _loadMockBonuses();
    } finally {
      _setLoading(false);
    }
  }

  // Crear nueva bonificación
  Future<bool> createBonus(Bonus bonus) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.post(
        '/hr/bonuses',
        data: bonus.toJson(),
      );
      
      if (response.statusCode == 201) {
        await fetchBonuses(); // Recargar la lista
        return true;
      } else {
        _errorMessage = 'Error al crear bonificación: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Actualizar bonificación
  Future<bool> updateBonus(Bonus bonus) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.put(
        '/hr/bonuses/${bonus.id}',
        data: bonus.toJson(),
      );
      
      if (response.statusCode == 200) {
        await fetchBonuses(); // Recargar la lista
        return true;
      } else {
        _errorMessage = 'Error al actualizar bonificación: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Aprobar bonificación
  Future<bool> approveBonus(int bonusId) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.put('/hr/bonuses/$bonusId/approve');
      
      if (response.statusCode == 200) {
        await fetchBonuses(); // Recargar la lista
        return true;
      } else {
        _errorMessage = 'Error al aprobar bonificación: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Eliminar bonificación
  Future<bool> deleteBonus(int bonusId) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.delete('/hr/bonuses/$bonusId');
      
      if (response.statusCode == 200) {
        await fetchBonuses(); // Recargar la lista
        return true;
      } else {
        _errorMessage = 'Error al eliminar bonificación: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Obtener bonificaciones por empleado
  Future<List<Bonus>> getBonusesByEmployee(int employeeId) async {
    try {
      final response = await _apiService.dio.get('/hr/bonuses/employee/$employeeId');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => Bonus.fromJson(json)).toList();
      }
    } catch (e) {
      _errorMessage = 'Error al obtener bonificaciones del empleado: $e';
    }
    return [];
  }

  // Obtener estadísticas de bonificaciones
  Future<Map<String, dynamic>> getBonusStats() async {
    try {
      final response = await _apiService.dio.get('/hr/bonuses/stats');
      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (e) {
      _errorMessage = 'Error al obtener estadísticas: $e';
    }
    
    // Estadísticas simuladas
    return {
      'totalBonuses': _bonuses.length,
      'totalAmount': _bonuses.fold<double>(0, (sum, bonus) => sum + bonus.amount),
      'pendingBonuses': _bonuses.where((b) => b.status == BonusStatus.pending).length,
      'approvedBonuses': _bonuses.where((b) => b.status == BonusStatus.approved).length,
      'paidBonuses': _bonuses.where((b) => b.status == BonusStatus.paid).length,
    };
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _loadMockBonuses() {
    _bonuses = [
      Bonus(
        id: 1,
        employeeId: 1,
        employeeName: 'Juan Pérez',
        type: BonusType.performance,
        amount: 5000.0,
        date: DateTime.now().subtract(const Duration(days: 5)),
        reason: 'Excelente desempeño en el proyecto Alpha',
        status: BonusStatus.approved,
        approvedBy: 'María García',
      ),
      Bonus(
        id: 2,
        employeeId: 2,
        employeeName: 'Ana Rodríguez',
        type: BonusType.productivity,
        amount: 3000.0,
        date: DateTime.now().subtract(const Duration(days: 10)),
        reason: 'Superó las metas del trimestre',
        status: BonusStatus.pending,
      ),
      Bonus(
        id: 3,
        employeeId: 3,
        employeeName: 'Carlos López',
        type: BonusType.attendance,
        amount: 1500.0,
        date: DateTime.now().subtract(const Duration(days: 15)),
        reason: 'Asistencia perfecta en diciembre',
        status: BonusStatus.paid,
        approvedBy: 'María García',
      ),
    ];
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
