// 🏗️ Clean Architecture - Audit Module
// 📁 Domain Layer - Create Audit Log Use Case

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import '../../core/failures.dart';
import '../../core/usecase.dart';
import '../entities/audit_log_entity.dart';
import '../repositories/audit_repository.dart';

/// Parámetros para crear un log de auditoría
class CreateAuditLogParams extends Equatable {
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

  const CreateAuditLogParams({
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
  });

  @override
  List<Object?> get props => [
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
      ];
}

/// Caso de uso para crear un log de auditoría
class CreateAuditLog implements UseCase<void, CreateAuditLogParams> {
  final AuditRepository repository;

  const CreateAuditLog(this.repository);

  @override
  Future<Either<AuditFailure, void>> call(CreateAuditLogParams params) async {
    return await repository.createAuditLog(
      userId: params.userId,
      userName: params.userName,
      userRole: params.userRole,
      module: params.module,
      action: params.action,
      severity: params.severity,
      description: params.description,
      metadata: params.metadata,
      targetId: params.targetId,
      targetType: params.targetType,
      ipAddress: params.ipAddress,
      userAgent: params.userAgent,
    );
  }
}
