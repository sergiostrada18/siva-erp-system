// 🏗️ Clean Architecture - Audit Module
// 📁 Domain Layer - Audit Log Entity

import 'package:equatable/equatable.dart';

/// Enum para los módulos auditables del sistema
enum AuditModule {
  employees,     // Empleados
  hrManagement,  // Recursos Humanos
  inventory,     // Inventario
  rolesPermissions, // Roles y Permisos
  users,         // Usuarios
}

/// Enum para los tipos de acción auditables
enum AuditAction {
  // Acciones CRUD básicas
  create,
  read,
  update,
  delete,
  
  // Acciones específicas de archivos
  uploadFile,
  downloadFile,
  deleteFile,
  viewFile,
  
  // Acciones de autenticación
  login,
  logout,
  passwordChange,
  
  // Acciones de roles y permisos
  assignRole,
  revokeRole,
  assignPermission,
  revokePermission,
  
  // Acciones específicas de empleados
  activateEmployee,
  deactivateEmployee,
  updateProfile,
  updatePhoto,
  
  // Acciones de inventario
  addStock,
  removeStock,
  transferStock,
  adjustStock,
  
  // Acciones de HR
  addBenefit,
  removeBenefit,
  updateSalary,
  addTraining,
}

/// Enum para el nivel de severidad del log
enum AuditSeverity {
  low,     // Acciones de lectura
  medium,  // Acciones de modificación
  high,    // Acciones críticas (delete, permisos)
  critical, // Acciones de seguridad
}

/// Entidad principal de log de auditoría
class AuditLogEntity extends Equatable {
  final String id;
  final String userId;
  final String userName;
  final String userRole;
  final AuditModule module;
  final AuditAction action;
  final AuditSeverity severity;
  final String description;
  final Map<String, dynamic>? metadata;
  final String? targetId;
  final String? targetType;
  final String ipAddress;
  final String userAgent;
  final DateTime timestamp;

  const AuditLogEntity({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userRole,
    required this.module,
    required this.action,
    required this.severity,
    required this.description,
    this.metadata,
    this.targetId,
    this.targetType,
    required this.ipAddress,
    required this.userAgent,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        userName,
        userRole,
        module,
        action,
        severity,
        description,
        metadata,
        targetId,
        targetType,
        ipAddress,
        userAgent,
        timestamp,
      ];

  /// Método helper para obtener el nombre legible del módulo
  String get moduleDisplayName {
    switch (module) {
      case AuditModule.employees:
        return 'Empleados';
      case AuditModule.hrManagement:
        return 'Recursos Humanos';
      case AuditModule.inventory:
        return 'Inventario';
      case AuditModule.rolesPermissions:
        return 'Roles y Permisos';
      case AuditModule.users:
        return 'Usuarios';
    }
  }

  /// Método helper para obtener el nombre legible de la acción
  String get actionDisplayName {
    switch (action) {
      case AuditAction.create:
        return 'Crear';
      case AuditAction.read:
        return 'Consultar';
      case AuditAction.update:
        return 'Actualizar';
      case AuditAction.delete:
        return 'Eliminar';
      case AuditAction.uploadFile:
        return 'Subir archivo';
      case AuditAction.downloadFile:
        return 'Descargar archivo';
      case AuditAction.deleteFile:
        return 'Eliminar archivo';
      case AuditAction.viewFile:
        return 'Ver archivo';
      case AuditAction.login:
        return 'Iniciar sesión';
      case AuditAction.logout:
        return 'Cerrar sesión';
      case AuditAction.passwordChange:
        return 'Cambiar contraseña';
      case AuditAction.assignRole:
        return 'Asignar rol';
      case AuditAction.revokeRole:
        return 'Revocar rol';
      case AuditAction.assignPermission:
        return 'Asignar permiso';
      case AuditAction.revokePermission:
        return 'Revocar permiso';
      case AuditAction.activateEmployee:
        return 'Activar empleado';
      case AuditAction.deactivateEmployee:
        return 'Desactivar empleado';
      case AuditAction.updateProfile:
        return 'Actualizar perfil';
      case AuditAction.updatePhoto:
        return 'Actualizar foto';
      case AuditAction.addStock:
        return 'Agregar stock';
      case AuditAction.removeStock:
        return 'Remover stock';
      case AuditAction.transferStock:
        return 'Transferir stock';
      case AuditAction.adjustStock:
        return 'Ajustar stock';
      case AuditAction.addBenefit:
        return 'Agregar beneficio';
      case AuditAction.removeBenefit:
        return 'Remover beneficio';
      case AuditAction.updateSalary:
        return 'Actualizar salario';
      case AuditAction.addTraining:
        return 'Agregar capacitación';
    }
  }

  /// Método helper para obtener el color según la severidad
  String get severityColorHex {
    switch (severity) {
      case AuditSeverity.low:
        return '#4CAF50'; // Verde
      case AuditSeverity.medium:
        return '#FF9800'; // Naranja
      case AuditSeverity.high:
        return '#F44336'; // Rojo
      case AuditSeverity.critical:
        return '#9C27B0'; // Púrpura
    }
  }

  /// Método helper para determinar si la acción es crítica
  bool get isCritical {
    return severity == AuditSeverity.critical ||
        action == AuditAction.delete ||
        action == AuditAction.assignRole ||
        action == AuditAction.revokeRole;
  }
}

/// Entidad para estadísticas de auditoría
class AuditStatsEntity extends Equatable {
  final int totalLogs;
  final int logsToday;
  final int logsThisWeek;
  final int logsThisMonth;
  final Map<AuditModule, int> logsByModule;
  final Map<AuditAction, int> logsByAction;
  final Map<AuditSeverity, int> logsBySeverity;
  final List<String> topUsers;
  final DateTime lastUpdated;

  const AuditStatsEntity({
    required this.totalLogs,
    required this.logsToday,
    required this.logsThisWeek,
    required this.logsThisMonth,
    required this.logsByModule,
    required this.logsByAction,
    required this.logsBySeverity,
    required this.topUsers,
    required this.lastUpdated,
  });

  @override
  List<Object?> get props => [
        totalLogs,
        logsToday,
        logsThisWeek,
        logsThisMonth,
        logsByModule,
        logsByAction,
        logsBySeverity,
        topUsers,
        lastUpdated,
      ];

  /// Número de usuarios únicos
  int get uniqueUsers => topUsers.length;

  /// Número de módulos activos (con registros)
  int get activeModules => logsByModule.keys.length;

  /// Porcentaje de logs por severidad
  Map<AuditSeverity, double> get severityPercentages {
    if (totalLogs == 0) return {};
    
    return logsBySeverity.map(
      (severity, count) => MapEntry(
        severity,
        (count / totalLogs) * 100,
      ),
    );
  }

  /// Módulo más activo
  AuditModule? get mostActiveModule {
    if (logsByModule.isEmpty) return null;
    
    return logsByModule.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  /// Acción más común
  AuditAction? get mostCommonAction {
    if (logsByAction.isEmpty) return null;
    
    return logsByAction.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }
}

/// Parámetros para filtrar logs de auditoría
class AuditFilterParams extends Equatable {
  final DateTime? startDate;
  final DateTime? endDate;
  final AuditModule? module;
  final AuditAction? action;
  final AuditSeverity? severity;
  final String? userId;
  final String? searchTerm;
  final int page;
  final int limit;

  const AuditFilterParams({
    this.startDate,
    this.endDate,
    this.module,
    this.action,
    this.severity,
    this.userId,
    this.searchTerm,
    this.page = 1,
    this.limit = 20,
  });

  @override
  List<Object?> get props => [
        startDate,
        endDate,
        module,
        action,
        severity,
        userId,
        searchTerm,
        page,
        limit,
      ];

  /// Crea una copia con parámetros modificados
  AuditFilterParams copyWith({
    DateTime? startDate,
    DateTime? endDate,
    AuditModule? module,
    AuditAction? action,
    AuditSeverity? severity,
    String? userId,
    String? searchTerm,
    int? page,
    int? limit,
  }) {
    return AuditFilterParams(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      module: module ?? this.module,
      action: action ?? this.action,
      severity: severity ?? this.severity,
      userId: userId ?? this.userId,
      searchTerm: searchTerm ?? this.searchTerm,
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }
}
