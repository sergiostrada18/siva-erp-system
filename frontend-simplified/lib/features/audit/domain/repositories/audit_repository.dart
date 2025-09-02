// 🏗️ Clean Architecture - Audit Module
// 📁 Domain Layer - Audit Repository Interface

import 'package:dartz/dartz.dart';
import '../entities/audit_log_entity.dart';
import '../../core/failures.dart';

/// Repositorio abstracto para auditoría
/// Define las operaciones de auditoría que debe implementar la capa de datos
abstract class AuditRepository {
  
  /// Obtiene logs de auditoría con filtros opcionales
  Future<Either<AuditFailure, List<AuditLogEntity>>> getAuditLogs(
    AuditFilterParams params,
  );

  /// Crea un nuevo log de auditoría
  Future<Either<AuditFailure, void>> createAuditLog({
    required String userId,
    required String userName,
    required String userRole,
    required AuditModule module,
    required AuditAction action,
    required AuditSeverity severity,
    required String description,
    Map<String, dynamic>? metadata,
    String? targetId,
    String? targetType,
    required String ipAddress,
    required String userAgent,
  });

  /// Obtiene estadísticas de auditoría
  Future<Either<AuditFailure, AuditStatsEntity>> getAuditStats({
    DateTime? startDate,
    DateTime? endDate,
    AuditModule? module,
  });

  /// Obtiene un log de auditoría específico por ID
  Future<Either<AuditFailure, AuditLogEntity>> getAuditLogById(String id);

  /// Exporta logs de auditoría en formato específico
  Future<Either<AuditFailure, String>> exportAuditLogs({
    required String format, // 'csv', 'xlsx', 'pdf'
    DateTime? startDate,
    DateTime? endDate,
    AuditModule? module,
    AuditAction? action,
    AuditSeverity? severity,
  });

  /// Obtiene actividad reciente de un usuario específico
  Future<Either<AuditFailure, List<AuditLogEntity>>> getUserActivity(
    String userId, {
    int limit = 10,
  });

  /// Obtiene los usuarios más activos
  Future<Either<AuditFailure, List<Map<String, dynamic>>>> getTopActiveUsers({
    DateTime? startDate,
    DateTime? endDate,
    int limit = 10,
  });

  /// Verifica si un usuario tiene permisos para ver auditoría
  Future<Either<AuditFailure, bool>> hasAuditPermissions(String userId);
}
