// 🔧 IT Management Module - IT Maintenance Repository Interface
// Contrato del repositorio para gestión de mantenimientos

import 'package:dartz/dartz.dart';
import '../entities/it_maintenance.dart';
import '../../core/failure.dart';

/// Contrato del repositorio de mantenimientos IT
abstract class ITMaintenanceRepository {
  /// Obtener todos los mantenimientos
  Future<Either<ITFailure, List<ITMaintenance>>> getAllMaintenances();

  /// Obtener mantenimiento por ID
  Future<Either<ITFailure, ITMaintenance?>> getMaintenanceById(String id);

  /// Obtener mantenimientos por activo
  Future<Either<ITFailure, List<ITMaintenance>>> getMaintenancesByAsset(String assetId);

  /// Obtener mantenimientos por técnico
  Future<Either<ITFailure, List<ITMaintenance>>> getMaintenancesByTechnician(String technicianId);

  /// Obtener mantenimientos por estado
  Future<Either<ITFailure, List<ITMaintenance>>> getMaintenancesByStatus(MaintenanceStatus status);

  /// Obtener mantenimientos por tipo
  Future<Either<ITFailure, List<ITMaintenance>>> getMaintenancesByType(MaintenanceType type);

  /// Obtener mantenimientos programados
  Future<Either<ITFailure, List<ITMaintenance>>> getScheduledMaintenances(
    DateTime startDate,
    DateTime endDate,
  );

  /// Crear nuevo mantenimiento
  Future<Either<ITFailure, ITMaintenance>> createMaintenance(ITMaintenance maintenance);

  /// Actualizar mantenimiento existente
  Future<Either<ITFailure, ITMaintenance>> updateMaintenance(String id, ITMaintenance maintenance);

  /// Eliminar mantenimiento
  Future<Either<ITFailure, void>> deleteMaintenance(String id);

  /// Asignar técnico al mantenimiento
  Future<Either<ITFailure, ITMaintenance>> assignTechnician(
    String maintenanceId,
    String technicianId,
    String technicianName,
  );

  /// Completar item del checklist
  Future<Either<ITFailure, ITMaintenance>> completeChecklistItem(
    String maintenanceId,
    String checklistItemId,
    String completedBy,
  );

  /// Actualizar estado del mantenimiento
  Future<Either<ITFailure, ITMaintenance>> updateMaintenanceStatus(
    String maintenanceId,
    MaintenanceStatus newStatus,
  );

  /// Completar mantenimiento
  Future<Either<ITFailure, ITMaintenance>> completeMaintenance(
    String maintenanceId,
    String notes,
    List<String> partsUsed,
    double? cost,
  );

  /// Obtener mantenimientos vencidos
  Future<Either<ITFailure, List<ITMaintenance>>> getOverdueMaintenances();

  /// Obtener mantenimientos próximos (siguiente semana)
  Future<Either<ITFailure, List<ITMaintenance>>> getUpcomingMaintenances(int daysAhead);

  /// Programar mantenimiento preventivo automático
  Future<Either<ITFailure, ITMaintenance>> schedulePreventiveMaintenance(
    String assetId,
    DateTime scheduledDate,
    String createdBy,
  );

  /// Obtener estadísticas de mantenimientos
  Future<Either<ITFailure, Map<String, dynamic>>> getMaintenanceStatistics(
    DateTime startDate,
    DateTime endDate,
  );

  /// Obtener historial de mantenimientos por activo
  Future<Either<ITFailure, List<ITMaintenance>>> getAssetMaintenanceHistory(String assetId);

  /// Buscar mantenimientos por texto
  Future<Either<ITFailure, List<ITMaintenance>>> searchMaintenances(String query);

  /// Exportar mantenimientos a archivo
  Future<Either<ITFailure, String>> exportMaintenancesToFile(
    List<String> maintenanceIds,
    String format, // 'excel', 'csv', 'pdf'
  );

  /// Generar reporte de mantenimiento
  Future<Either<ITFailure, String>> generateMaintenanceReport(
    String maintenanceId,
    String format, // 'pdf', 'word'
  );

  /// Obtener métricas de rendimiento de técnicos
  Future<Either<ITFailure, Map<String, dynamic>>> getTechnicianPerformanceMetrics(
    String technicianId,
    DateTime startDate,
    DateTime endDate,
  );

  /// Obtener mantenimientos por prioridad
  Future<Either<ITFailure, List<ITMaintenance>>> getMaintenancesByPriority(MaintenancePriority priority);
}
