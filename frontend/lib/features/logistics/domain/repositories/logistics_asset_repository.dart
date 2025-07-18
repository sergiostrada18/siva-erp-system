// Abstract repository interface following SOLID principles
// Interface Segregation: Specific interface for logistics assets
// Dependency Inversion: High-level modules depend on abstractions

import '../entities/logistics_asset.dart';
import '../entities/logistics_enums.dart';
import 'operation_result.dart';

abstract class LogisticsAssetRepository {
  // Single Responsibility: Each method has one specific purpose
  
  /// Get all logistics assets with optional filtering
  Future<OperationResult<List<LogisticsAsset>>> getAssets({
    LogisticsAssetType? type,
    LogisticsAssetStatus? status,
    String? location,
    String? assignedTo,
    int? page,
    int? limit,
  });

  /// Get a specific asset by ID
  Future<OperationResult<LogisticsAsset>> getAssetById(String id);

  /// Create a new logistics asset
  Future<OperationResult<LogisticsAsset>> createAsset(LogisticsAsset asset);

  /// Update an existing asset
  Future<OperationResult<LogisticsAsset>> updateAsset(
    String id,
    LogisticsAsset asset,
  );

  /// Delete an asset
  Future<VoidResult> deleteAsset(String id);

  /// Search assets by query
  Future<OperationResult<List<LogisticsAsset>>> searchAssets(String query);

  /// Get assets statistics
  Future<OperationResult<Map<String, dynamic>>> getAssetStats();
}
