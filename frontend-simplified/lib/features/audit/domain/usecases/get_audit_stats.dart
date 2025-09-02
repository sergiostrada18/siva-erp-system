// 🏗️ Clean Architecture - Audit Module
// 📁 Domain Layer - Get Audit Stats Use Case

import 'package:dartz/dartz.dart';
import '../../core/failures.dart';
import '../../core/usecase.dart';
import '../entities/audit_log_entity.dart';
import '../repositories/audit_repository.dart';

/// Parámetros para obtener estadísticas de auditoría
class GetAuditStatsParams {
  final DateTime? startDate;
  final DateTime? endDate;
  final AuditModule? module;

  const GetAuditStatsParams({
    this.startDate,
    this.endDate,
    this.module,
  });
}

/// Caso de uso para obtener estadísticas de auditoría
class GetAuditStats implements UseCase<AuditStatsEntity, GetAuditStatsParams> {
  final AuditRepository repository;

  const GetAuditStats(this.repository);

  @override
  Future<Either<AuditFailure, AuditStatsEntity>> call(GetAuditStatsParams params) async {
    return await repository.getAuditStats(
      startDate: params.startDate,
      endDate: params.endDate,
      module: params.module,
    );
  }
}
