import 'package:flutter/material.dart';
import '../models/overtime.dart';
import '../services/api_service.dart';

class OvertimeProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<OvertimeRecord> _overtimeRecords = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<OvertimeRecord> get overtimeRecords => _overtimeRecords;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Obtener todos los registros de horas extras
  Future<void> fetchOvertimeRecords() async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.get('/api/v1/hr/overtime');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        _overtimeRecords = data.map((json) => OvertimeRecord.fromJson(json)).toList();
        _errorMessage = null;
      } else {
        _errorMessage = 'Error al cargar registros de horas extras: ${response.statusCode}';
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      // Datos simulados para desarrollo
      _loadMockOvertimeRecords();
    } finally {
      _setLoading(false);
    }
  }

  // Crear nuevo registro de horas extras
  Future<bool> createOvertimeRecord(OvertimeRecord record) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.post(
        '/api/v1/hr/overtime',
        data: record.toJson(),
      );
      
      if (response.statusCode == 201) {
        await fetchOvertimeRecords(); // Recargar la lista
        return true;
      } else {
        _errorMessage = 'Error al crear registro de horas extras: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Actualizar registro de horas extras
  Future<bool> updateOvertimeRecord(OvertimeRecord record) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.put(
        '/api/v1/hr/overtime/${record.id}',
        data: record.toJson(),
      );
      
      if (response.statusCode == 200) {
        await fetchOvertimeRecords(); // Recargar la lista
        return true;
      } else {
        _errorMessage = 'Error al actualizar registro: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Aprobar horas extras
  Future<bool> approveOvertimeRecord(int recordId) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.put(
        '/api/v1/hr/overtime/$recordId/approve',
      );
      
      if (response.statusCode == 200) {
        await fetchOvertimeRecords(); // Recargar la lista
        return true;
      } else {
        _errorMessage = 'Error al aprobar horas extras: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Eliminar registro de horas extras
  Future<bool> deleteOvertimeRecord(int recordId) async {
    _setLoading(true);
    try {
      final response = await _apiService.dio.delete('/api/v1/hr/overtime/$recordId');
      
      if (response.statusCode == 200) {
        await fetchOvertimeRecords(); // Recargar la lista
        return true;
      } else {
        _errorMessage = 'Error al eliminar registro: ${response.statusCode}';
        return false;
      }
    } catch (e) {
      _errorMessage = 'Error de conexión: $e';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Obtener horas extras por empleado
  Future<List<OvertimeRecord>> getOvertimeByEmployee(int employeeId) async {
    try {
      final response = await _apiService.dio.get('/api/v1/hr/overtime/employee/$employeeId');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => OvertimeRecord.fromJson(json)).toList();
      }
    } catch (e) {
      _errorMessage = 'Error al obtener horas extras del empleado: $e';
    }
    return [];
  }

  // Obtener horas extras por período
  Future<List<OvertimeRecord>> getOvertimeByDateRange(
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      final response = await _apiService.dio.get(
        '/api/v1/hr/overtime/range?start=${startDate.toIso8601String()}&end=${endDate.toIso8601String()}',
      );
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data;
        return data.map((json) => OvertimeRecord.fromJson(json)).toList();
      }
    } catch (e) {
      _errorMessage = 'Error al obtener horas extras por período: $e';
    }
    return [];
  }

  // Obtener estadísticas de horas extras
  Future<Map<String, dynamic>> getOvertimeStats() async {
    try {
      final response = await _apiService.dio.get('/api/v1/hr/overtime/stats');
      if (response.statusCode == 200) {
        return response.data;
      }
    } catch (e) {
      _errorMessage = 'Error al obtener estadísticas: $e';
    }
    
    // Estadísticas simuladas
    final totalHours = _overtimeRecords.fold<double>(0, (sum, record) => sum + record.hours);
    final totalAmount = _overtimeRecords.fold<double>(0, (sum, record) => sum + (record.hours * record.rate));
    
    return {
      'totalRecords': _overtimeRecords.length,
      'totalHours': totalHours,
      'totalAmount': totalAmount,
      'pendingRecords': _overtimeRecords.where((r) => r.status == OvertimeStatus.pending).length,
      'approvedRecords': _overtimeRecords.where((r) => r.status == OvertimeStatus.approved).length,
      'paidRecords': _overtimeRecords.where((r) => r.status == OvertimeStatus.paid).length,
      'averageHoursPerRecord': _overtimeRecords.isNotEmpty ? totalHours / _overtimeRecords.length : 0,
      'averageRatePerHour': _overtimeRecords.isNotEmpty 
          ? _overtimeRecords.fold<double>(0, (sum, record) => sum + record.rate) / _overtimeRecords.length 
          : 0,
    };
  }

  // Calcular horas extras por empleado en un período
  Future<Map<int, double>> getOvertimeHoursByEmployeeInPeriod(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final records = await getOvertimeByDateRange(startDate, endDate);
    final Map<int, double> employeeHours = {};
    
    for (final record in records) {
      if (record.status == OvertimeStatus.approved || record.status == OvertimeStatus.paid) {
        employeeHours[record.employeeId] = (employeeHours[record.employeeId] ?? 0) + record.hours;
      }
    }
    
    return employeeHours;
  }

  // Calcular pago de horas extras por empleado
  Future<Map<int, double>> getOvertimePaymentsByEmployee(
    DateTime startDate,
    DateTime endDate,
  ) async {
    final records = await getOvertimeByDateRange(startDate, endDate);
    final Map<int, double> employeePayments = {};
    
    for (final record in records) {
      if (record.status == OvertimeStatus.approved || record.status == OvertimeStatus.paid) {
        final payment = record.hours * record.rate;
        employeePayments[record.employeeId] = (employeePayments[record.employeeId] ?? 0) + payment;
      }
    }
    
    return employeePayments;
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _loadMockOvertimeRecords() {
    _overtimeRecords = [
      OvertimeRecord(
        id: 1,
        employeeId: 1,
        employeeName: 'Juan Pérez',
        date: DateTime.now().subtract(const Duration(days: 1)),
        startTime: const TimeOfDay(hour: 18, minute: 0),
        endTime: const TimeOfDay(hour: 21, minute: 0),
        hours: 3.0,
        reason: 'Finalización de proyecto urgente',
        status: OvertimeStatus.approved,
        approvedBy: 'María García',
        rate: 25.0,
      ),
      OvertimeRecord(
        id: 2,
        employeeId: 2,
        employeeName: 'Ana Rodríguez',
        date: DateTime.now().subtract(const Duration(days: 2)),
        startTime: const TimeOfDay(hour: 17, minute: 30),
        endTime: const TimeOfDay(hour: 19, minute: 30),
        hours: 2.0,
        reason: 'Atención de emergencia del sistema',
        status: OvertimeStatus.pending,
        rate: 30.0,
      ),
      OvertimeRecord(
        id: 3,
        employeeId: 3,
        employeeName: 'Carlos López',
        date: DateTime.now().subtract(const Duration(days: 3)),
        startTime: const TimeOfDay(hour: 19, minute: 0),
        endTime: const TimeOfDay(hour: 23, minute: 0),
        hours: 4.0,
        reason: 'Mantenimiento de servidores',
        status: OvertimeStatus.paid,
        approvedBy: 'María García',
        rate: 22.0,
      ),
    ];
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
