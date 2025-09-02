import '../../../features/audit/domain/entities/audit_log_entity.dart';

/// Servicio simple para almacenar logs de auditoría en memoria
class AuditStorage {
  static final AuditStorage _instance = AuditStorage._internal();
  factory AuditStorage() => _instance;
  AuditStorage._internal();

  final List<AuditLogEntity> _logs = [];

  /// Agregar un nuevo log
  void addLog(AuditLogEntity log) {
    _logs.insert(0, log); // Insertar al inicio para mostrar los más recientes primero
    
    // Mantener solo los últimos 1000 logs para evitar consumo excesivo de memoria
    if (_logs.length > 1000) {
      _logs.removeRange(1000, _logs.length);
    }
    
    print('📝 AUDIT LOG STORED: ${log.userName} - ${log.action.toString().split('.').last} en ${log.module.toString().split('.').last}');
  }

  /// Obtener todos los logs
  List<AuditLogEntity> getAllLogs() {
    return List.from(_logs);
  }

  /// Obtener logs filtrados
  List<AuditLogEntity> getFilteredLogs({
    AuditModule? module,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) {
    var filteredLogs = List<AuditLogEntity>.from(_logs);

    // Filtrar por módulo
    if (module != null) {
      filteredLogs = filteredLogs.where((log) => log.module == module).toList();
    }

    // Filtrar por fecha de inicio
    if (startDate != null) {
      filteredLogs = filteredLogs.where((log) => log.timestamp.isAfter(startDate)).toList();
    }

    // Filtrar por fecha de fin
    if (endDate != null) {
      filteredLogs = filteredLogs.where((log) => log.timestamp.isBefore(endDate)).toList();
    }

    // Aplicar límite
    if (limit != null && filteredLogs.length > limit) {
      filteredLogs = filteredLogs.take(limit).toList();
    }

    return filteredLogs;
  }

  /// Limpiar todos los logs
  void clearLogs() {
    _logs.clear();
    print('🗑️ Todos los logs de auditoría han sido limpiados');
  }

  /// Obtener estadísticas
  Map<String, dynamic> getStats() {
    return {
      'total_logs': _logs.length,
      'unique_users': _logs.map((log) => log.userId).toSet().length,
      'critical_actions': _logs.where((log) => 
          log.severity == AuditSeverity.high || log.severity == AuditSeverity.critical).length,
      'modules': _logs.map((log) => log.module).toSet().length,
      'last_activity': _logs.isNotEmpty ? _logs.first.timestamp : null,
    };
  }

  /// Inicializar con algunos logs de ejemplo para demostración
  void initializeWithSampleLogs() {
    if (_logs.isEmpty) {
      final now = DateTime.now();
      
      // Log de inicio de la aplicación
      addLog(AuditLogEntity(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'system',
        userName: 'Sistema',
        userRole: 'system',
        module: AuditModule.employees,
        action: AuditAction.read,
        severity: AuditSeverity.low,
        description: 'Aplicación SIVA ERP iniciada',
        metadata: {'app_version': '1.0.0'},
        ipAddress: '127.0.0.1',
        userAgent: 'Flutter App',
        timestamp: now.subtract(const Duration(minutes: 1)),
      ));

      print('✅ Logs de ejemplo inicializados en AuditStorage');
    }
  }
}
