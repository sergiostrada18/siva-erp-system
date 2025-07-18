// 📋 IT Management Module - IT Asset Repository Interface
// Contrato del repositorio para gestión de activos IT

import 'package:dartz/dartz.dart';
import '../entities/it_asset.dart';
import '../../core/failure.dart';

/// Contrato del repositorio de activos IT
abstract class ITAssetRepository {
  /// Obtener todos los activos IT
  Future<Either<ITFailure, List<ITAsset>>> getAllAssets();

  /// Obtener activo por ID
  Future<Either<ITFailure, ITAsset?>> getAssetById(String id);

  /// Obtener activos por tipo
  Future<Either<ITFailure, List<ITAsset>>> getAssetsByType(ITAssetType type);

  /// Obtener activos por estado
  Future<Either<ITFailure, List<ITAsset>>> getAssetsByStatus(AssetStatus status);

  /// Obtener activos asignados a un empleado
  Future<Either<ITFailure, List<ITAsset>>> getAssetsByEmployee(String employeeId);

  /// Obtener activos por ubicación
  Future<Either<ITFailure, List<ITAsset>>> getAssetsByLocation(String location);

  /// Crear nuevo activo
  Future<Either<ITFailure, ITAsset>> createAsset(ITAsset asset);

  /// Actualizar activo existente
  Future<Either<ITFailure, ITAsset>> updateAsset(String id, ITAsset asset);

  /// Eliminar activo
  Future<Either<ITFailure, void>> deleteAsset(String id);

  /// Asignar activo a empleado
  Future<Either<ITFailure, ITAsset>> assignAssetToEmployee(
    String assetId, 
    String employeeId,
    String employeeName,
  );

  /// Desasignar activo de empleado
  Future<Either<ITFailure, ITAsset>> unassignAssetFromEmployee(String assetId);

  /// Cambiar estado del activo
  Future<Either<ITFailure, ITAsset>> changeAssetStatus(
    String assetId, 
    AssetStatus newStatus,
  );

  /// Buscar activos por texto
  Future<Either<ITFailure, List<ITAsset>>> searchAssets(String query);

  /// Obtener activos con mantenimiento vencido
  Future<Either<ITFailure, List<ITAsset>>> getAssetsWithOverdueMaintenance();

  /// Obtener activos con garantía próxima a vencer
  Future<Either<ITFailure, List<ITAsset>>> getAssetsWithExpiringWarranty(
    int daysFromNow,
  );

  /// Obtener estadísticas de activos
  Future<Either<ITFailure, Map<String, dynamic>>> getAssetStatistics();

  /// Importar activos desde archivo
  Future<Either<ITFailure, List<ITAsset>>> importAssetsFromFile(
    String filePath,
    String importedBy,
  );

  /// Exportar activos a archivo
  Future<Either<ITFailure, String>> exportAssetsToFile(
    List<String> assetIds,
    String format, // 'excel', 'csv', 'pdf'
  );

  /// Obtener historial de cambios del activo
  Future<Either<ITFailure, List<Map<String, dynamic>>>> getAssetHistory(
    String assetId,
  );

  /// Verificar disponibilidad del número de serie
  Future<Either<ITFailure, bool>> isSerialNumberAvailable(String serialNumber);

  /// Generar código QR para el activo
  Future<Either<ITFailure, String>> generateAssetQRCode(String assetId);

  /// Obtener activos por rango de fechas
  Future<Either<ITFailure, List<ITAsset>>> getAssetsByDateRange(
    DateTime startDate,
    DateTime endDate,
  );
}
