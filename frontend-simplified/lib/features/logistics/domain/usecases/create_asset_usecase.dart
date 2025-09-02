// Use case following SOLID principles and Clean Architecture
// Single Responsibility: Create a new logistics asset

import '../entities/logistics_asset.dart';
import '../repositories/logistics_asset_repository.dart';
import '../repositories/operation_result.dart';

class CreateAssetUseCase {
  // Dependency Inversion: Depends on abstraction, not implementation
  final LogisticsAssetRepository _repository;

  const CreateAssetUseCase(this._repository);

  // Single Responsibility: Only handles asset creation with validation
  Future<OperationResult<LogisticsAsset>> execute(LogisticsAsset asset) async {
    try {
      // Business rule validation (Domain layer responsibility)
      final validationResult = _validateAsset(asset);
      if (validationResult != null) {
        return OperationResult.failure(validationResult);
      }

      // Delegate to repository (Dependency Inversion)
      return await _repository.createAsset(asset);
    } catch (e) {
      // Error handling without breaking abstraction
      return OperationResult.failure(
        'Error al crear activo: ${e.toString()}',
      );
    }
  }

  // Private method for business rule validation (Single Responsibility)
  String? _validateAsset(LogisticsAsset asset) {
    if (asset.name.trim().isEmpty) {
      return 'El nombre del activo es requerido';
    }

    if (asset.assetCode.trim().isEmpty) {
      return 'El código del activo es requerido';
    }

    if (asset.purchasePrice <= 0) {
      return 'El precio de compra debe ser mayor a cero';
    }

    if (asset.purchaseDate.isAfter(DateTime.now())) {
      return 'La fecha de compra no puede ser futura';
    }

    // Vehicle-specific validation
    if (asset.isVehicle) {
      if (asset.licensePlate?.trim().isEmpty ?? true) {
        return 'La placa es requerida para vehículos';
      }
    }

    return null; // No validation errors
  }
}
