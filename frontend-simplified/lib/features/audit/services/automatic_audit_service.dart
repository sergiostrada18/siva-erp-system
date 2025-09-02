import '../domain/entities/audit_log_entity.dart';
import '../../../core/services/audit_storage.dart';

class AutomaticAuditService {
  static AutomaticAuditService? _instance;
  static AutomaticAuditService get instance {
    _instance ??= AutomaticAuditService._();
    return _instance!;
  }

  AutomaticAuditService._() {
    // Inicializar el almacenamiento con logs de ejemplo
    _auditStorage.initializeWithSampleLogs();
  }

  final AuditStorage _auditStorage = AuditStorage();
  
  String? _currentUserId;
  String? _currentUserName;
  String? _currentUserRole;

  void setCurrentUser(String userId, String userName, {String role = 'user'}) {
    _currentUserId = userId;
    _currentUserName = userName;
    _currentUserRole = role;
    print('AutomaticAuditService: Usuario actual establecido - $userName ($userId)');
    
    // Registrar el login como log de auditoría
    logLogin(userId, userName, role: role);
  }

  void logAction(
    String action,
    String module, {
    AuditSeverity severity = AuditSeverity.low,
    Map<String, dynamic>? metadata,
    String? description,
    String? targetId,
    String? targetType,
  }) {
    final auditLog = AuditLogEntity(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      action: _parseAction(action),
      userId: _currentUserId ?? 'unknown',
      userName: _currentUserName ?? 'Usuario Desconocido',
      userRole: _currentUserRole ?? 'user',
      timestamp: DateTime.now(),
      module: _parseModule(module),
      severity: severity,
      description: description ?? '$action en $module',
      metadata: metadata ?? {},
      targetId: targetId,
      targetType: targetType,
      ipAddress: '127.0.0.1',
      userAgent: 'Flutter App',
    );

    // Almacenar en el storage
    _auditStorage.addLog(auditLog);
  }

  AuditAction _parseAction(String action) {
    try {
      return AuditAction.values.firstWhere(
        (a) => a.toString().split('.').last.toLowerCase() == action.toLowerCase(),
        orElse: () => AuditAction.read,
      );
    } catch (e) {
      return AuditAction.read;
    }
  }

  AuditModule _parseModule(String module) {
    try {
      // Mapear strings a módulos
      switch (module.toLowerCase()) {
        case 'empleados':
        case 'employees':
          return AuditModule.employees;
        case 'inventario':
        case 'inventory':
          return AuditModule.inventory;
        case 'usuarios':
        case 'users':
          return AuditModule.users;
        case 'roles':
        case 'permisos':
        case 'rolesPermissions':
          return AuditModule.rolesPermissions;
        case 'hr':
        case 'rh':
        case 'hrManagement':
          return AuditModule.hrManagement;
        default:
          return AuditModule.employees;
      }
    } catch (e) {
      return AuditModule.employees;
    }
  }

  // Métodos de conveniencia para operaciones comunes
  void logLogin(String userId, String userName, {String role = 'user'}) {
    logAction('login', 'employees', 
      severity: AuditSeverity.medium,
      description: 'Usuario $userName inició sesión en el sistema',
      metadata: {'login_time': DateTime.now().toIso8601String(), 'user_role': role});
  }

  void logLogout() {
    logAction('logout', 'employees', 
      severity: AuditSeverity.medium,
      description: 'Usuario ${_currentUserName ?? 'Desconocido'} cerró sesión');
  }

  void logEmployeeCreate(Map<String, dynamic> employeeData) {
    logAction('create', 'employees', 
      severity: AuditSeverity.medium,
      description: 'Empleado creado: ${employeeData['name'] ?? 'N/A'}',
      metadata: {
        'employee_name': employeeData['name'] ?? 'N/A',
        'employee_id': employeeData['id']?.toString() ?? 'N/A',
      },
      targetId: employeeData['id']?.toString(),
      targetType: 'employee');
  }

  void logEmployeeUpdate(String employeeId, Map<String, dynamic> changes) {
    logAction('update', 'employees',
      severity: AuditSeverity.medium,
      description: 'Empleado actualizado: $employeeId',
      metadata: {'employee_id': employeeId, 'changes': changes},
      targetId: employeeId,
      targetType: 'employee');
  }

  void logEmployeeDelete(String employeeId, String employeeName) {
    logAction('delete', 'employees',
      severity: AuditSeverity.high,
      description: 'Empleado eliminado: $employeeName',
      metadata: {'employee_id': employeeId, 'employee_name': employeeName},
      targetId: employeeId,
      targetType: 'employee');
  }

  void logAssetCreate(Map<String, dynamic> assetData) {
    logAction('create', 'inventory',
      severity: AuditSeverity.medium,
      description: 'Activo creado: ${assetData['name'] ?? 'N/A'}',
      metadata: {
        'asset_name': assetData['name'] ?? 'N/A',
        'asset_id': assetData['id']?.toString() ?? 'N/A',
        'asset_type': assetData['type'] ?? 'N/A',
      },
      targetId: assetData['id']?.toString(),
      targetType: 'asset');
  }

  void logAssetUpdate(String assetId, Map<String, dynamic> changes) {
    logAction('update', 'inventory',
      severity: AuditSeverity.medium,
      description: 'Activo actualizado: $assetId',
      metadata: {'asset_id': assetId, 'changes': changes},
      targetId: assetId,
      targetType: 'asset');
  }

  void logAssetDelete(String assetId, String assetName) {
    logAction('delete', 'inventory',
      severity: AuditSeverity.high,
      description: 'Activo eliminado: $assetName',
      metadata: {'asset_id': assetId, 'asset_name': assetName},
      targetId: assetId,
      targetType: 'asset');
  }

  void logUserCreate(Map<String, dynamic> userData) {
    logAction('create', 'users',
      severity: AuditSeverity.high,
      description: 'Usuario creado: ${userData['email'] ?? 'N/A'}',
      metadata: {
        'user_email': userData['email'] ?? 'N/A',
        'user_role': userData['role'] ?? 'user',
      },
      targetId: userData['id']?.toString(),
      targetType: 'user');
  }

  void logUserUpdate(String userId, Map<String, dynamic> changes) {
    logAction('update', 'users',
      severity: AuditSeverity.high,
      description: 'Usuario actualizado: $userId',
      metadata: {'user_id': userId, 'changes': changes},
      targetId: userId,
      targetType: 'user');
  }

  void logPermissionChange(String userId, String permission, bool granted) {
    logAction(granted ? 'assignPermission' : 'revokePermission', 'rolesPermissions',
      severity: AuditSeverity.critical,
      description: '${granted ? 'Concedido' : 'Revocado'} permiso "$permission" para usuario $userId',
      metadata: {
        'user_id': userId,
        'permission': permission,
        'granted': granted,
      },
      targetId: userId,
      targetType: 'permission');
  }

  void logFileDownload(String fileName, String filePath) {
    logAction('downloadFile', 'employees',
      severity: AuditSeverity.low,
      description: 'Archivo descargado: $fileName',
      metadata: {
        'file_name': fileName,
        'file_path': filePath,
        'download_time': DateTime.now().toIso8601String(),
      },
      targetId: fileName,
      targetType: 'file');
  }

  // Métodos para obtener logs (para el data source)
  List<AuditLogEntity> getAllLogs() {
    return _auditStorage.getAllLogs();
  }

  List<AuditLogEntity> getFilteredLogs({
    AuditModule? module,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
  }) {
    return _auditStorage.getFilteredLogs(
      module: module,
      startDate: startDate,
      endDate: endDate,
      limit: limit,
    );
  }

  Map<String, dynamic> getStats() {
    return _auditStorage.getStats();
  }
}
