// 🏗️ Clean Architecture - Audit Module
// 📁 Domain Layer - Get Audit Logs Use Case

import 'package:dartz/dartz.dart';
import '../../core/failures.dart';
import '../../core/usecase.dart';
import '../entities/audit_log_entity.dart';
import '../repositories/audit_repository.dart';

/// Caso de uso para obtener logs de auditoría
class GetAuditLogs implements UseCase<List<AuditLogEntity>, AuditFilterParams> {
  final AuditRepository repository;

  const GetAuditLogs(this.repository);

  @override
  Future<Either<AuditFailure, List<AuditLogEntity>>> call(AuditFilterParams params) async {
    return await repository.getAuditLogs(params);
  }
}
