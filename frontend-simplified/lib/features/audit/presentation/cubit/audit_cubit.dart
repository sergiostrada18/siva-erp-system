// 🏗️ Clean Architecture - Audit Module
// 📁 Presentation Layer - Audit Cubit

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/audit_log_entity.dart';
import '../../domain/usecases/get_audit_logs.dart';
import '../../domain/usecases/create_audit_log.dart';
import '../../domain/usecases/get_audit_stats.dart';
import '../../core/failures.dart';

// Estados
part 'audit_state.dart';

/// Cubit para manejar el estado de la auditoría
class AuditCubit extends Cubit<AuditState> {
  final GetAuditLogs _getAuditLogs;
  final CreateAuditLog _createAuditLog;
  final GetAuditStats _getAuditStats;

  AuditCubit({
    required GetAuditLogs getAuditLogs,
    required CreateAuditLog createAuditLog,
    required GetAuditStats getAuditStats,
  })  : _getAuditLogs = getAuditLogs,
        _createAuditLog = createAuditLog,
        _getAuditStats = getAuditStats,
        super(const AuditInitial());

  /// Obtener logs de auditoría con filtros
  Future<void> getAuditLogs({
    DateTime? startDate,
    DateTime? endDate,
    AuditModule? module,
    AuditAction? action,
    AuditSeverity? severity,
    String? userId,
    String? searchTerm,
    int page = 1,
    int limit = 20,
    bool loadMore = false,
  }) async {
    if (!loadMore) {
      emit(const AuditLoading());
    } else {
      emit(AuditLoadingMore(state.auditLogs));
    }

    final params = AuditFilterParams(
      startDate: startDate,
      endDate: endDate,
      module: module,
      action: action,
      severity: severity,
      userId: userId,
      searchTerm: searchTerm,
      page: page,
      limit: limit,
    );

    final result = await _getAuditLogs(params);

    result.fold(
      (failure) => emit(AuditError(_getFailureMessage(failure))),
      (auditLogs) {
        if (loadMore) {
          final currentLogs = state.auditLogs;
          final allLogs = [...currentLogs, ...auditLogs];
          emit(AuditLoaded(allLogs));
        } else {
          emit(AuditLoaded(auditLogs));
        }
      },
    );
  }

  /// Crear un nuevo log de auditoría
  Future<void> createAuditLog({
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
    String? ipAddress,
    String? userAgent,
  }) async {
    final params = CreateAuditLogParams(
      userId: userId,
      userName: userName,
      userRole: userRole,
      module: module,
      action: action,
      severity: severity,
      description: description,
      metadata: metadata,
      targetId: targetId,
      targetType: targetType,
      ipAddress: ipAddress ?? '',
      userAgent: userAgent ?? '',
    );

    final result = await _createAuditLog(params);

    result.fold(
      (failure) {
        // Log del error pero no cambiar el estado de la UI
        print('Error creating audit log: ${_getFailureMessage(failure)}');
      },
      (_) {
        // Log creado exitosamente, no necesitamos hacer nada
        print('Audit log created successfully');
      },
    );
  }

  /// Obtener estadísticas de auditoría
  Future<void> getAuditStats({
    DateTime? startDate,
    DateTime? endDate,
    AuditModule? module,
  }) async {
    emit(AuditStatsLoading(state.auditLogs));

    final params = GetAuditStatsParams(
      startDate: startDate,
      endDate: endDate,
      module: module,
    );

    final result = await _getAuditStats(params);

    result.fold(
      (failure) => emit(AuditError(_getFailureMessage(failure))),
      (stats) => emit(AuditStatsLoaded(state.auditLogs, stats)),
    );
  }

  /// Refrescar datos
  Future<void> refresh() async {
    await getAuditLogs();
  }

  /// Limpiar datos
  void clearAuditLogs() {
    emit(const AuditInitial());
  }

  /// Filtrar logs localmente por texto
  void filterLogs(String searchTerm) {
    final currentState = state;
    if (currentState is AuditLoaded) {
      if (searchTerm.isEmpty) {
        // Si no hay filtro, mantener los logs actuales
        return;
      }

      final filteredLogs = currentState.auditLogs.where((log) {
        return log.description.toLowerCase().contains(searchTerm.toLowerCase()) ||
               log.userName.toLowerCase().contains(searchTerm.toLowerCase()) ||
               log.module.name.toLowerCase().contains(searchTerm.toLowerCase()) ||
               log.action.name.toLowerCase().contains(searchTerm.toLowerCase());
      }).toList();

      emit(AuditFiltered(filteredLogs, searchTerm));
    }
  }

  /// Obtener mensaje de error según el tipo de fallo
  String _getFailureMessage(AuditFailure failure) {
    switch (failure.runtimeType) {
      case ServerFailure:
        return 'Error del servidor. Intente nuevamente.';
      case ConnectionFailure:
        return 'Error de conexión. Verifique su conexión a internet.';
      case AuthorizationFailure:
        return 'No tiene permisos para acceder a esta información.';
      case ValidationFailure:
        return 'Los datos ingresados no son válidos.';
      case FormatFailure:
        return 'Error en el formato de los datos.';
      default:
        return failure.message;
    }
  }
}
