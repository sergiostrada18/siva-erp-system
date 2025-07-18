// Use case following SOLID principles and Clean Architecture
// Single Responsibility: Get all logistics assets with filtering

import '../entities/logistics_asset.dart';
import '../entities/logistics_enums.dart';
import '../repositories/logistics_asset_repository.dart';
import '../repositories/operation_result.dart';

class GetAssetsUseCase {
  // Dependency Inversion: Depends on abstraction, not implementation
  final LogisticsAssetRepository _repository;

  const GetAssetsUseCase(this._repository);

  // Single Responsibility: Only handles getting assets with filters
  Future<OperationResult<List<LogisticsAsset>>> execute({
    LogisticsAssetType? type,
    LogisticsAssetStatus? status,
    String? location,
    String? assignedTo,
    int? page,
    int? limit,
  }) async {
    try {
      // Delegate to repository (Dependency Inversion)
      return await _repository.getAssets(
        type: type,
        status: status,
        location: location,
        assignedTo: assignedTo,
        page: page,
        limit: limit,
      );
    } catch (e) {
      // Error handling without breaking abstraction
      return OperationResult.failure(
        'Error al obtener activos: ${e.toString()}',
      );
    }
  }
}
