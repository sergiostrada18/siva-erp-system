// 🏗️ Clean Architecture - Audit Module
// 📁 Presentation Layer - Audit States

part of 'audit_cubit.dart';

/// Estado base para auditoría
abstract class AuditState extends Equatable {
  final List<AuditLogEntity> auditLogs;
  
  const AuditState(this.auditLogs);

  @override
  List<Object?> get props => [auditLogs];
}

/// Estado inicial
class AuditInitial extends AuditState {
  const AuditInitial() : super(const []);
}

/// Estado de carga
class AuditLoading extends AuditState {
  const AuditLoading() : super(const []);
}

/// Estado de carga de más datos
class AuditLoadingMore extends AuditState {
  const AuditLoadingMore(List<AuditLogEntity> auditLogs) : super(auditLogs);
}

/// Estado con datos cargados
class AuditLoaded extends AuditState {
  const AuditLoaded(List<AuditLogEntity> auditLogs) : super(auditLogs);

  @override
  List<Object?> get props => [auditLogs];
}

/// Estado de error
class AuditError extends AuditState {
  final String message;

  const AuditError(this.message) : super(const []);

  @override
  List<Object?> get props => [message];
}

/// Estado de estadísticas cargándose
class AuditStatsLoading extends AuditState {
  const AuditStatsLoading(List<AuditLogEntity> auditLogs) : super(auditLogs);
}

/// Estado con estadísticas cargadas
class AuditStatsLoaded extends AuditState {
  final AuditStatsEntity stats;

  const AuditStatsLoaded(List<AuditLogEntity> auditLogs, this.stats) : super(auditLogs);

  @override
  List<Object?> get props => [auditLogs, stats];
}

/// Estado filtrado
class AuditFiltered extends AuditState {
  final String filterTerm;

  const AuditFiltered(List<AuditLogEntity> auditLogs, this.filterTerm) : super(auditLogs);

  @override
  List<Object?> get props => [auditLogs, filterTerm];
}
