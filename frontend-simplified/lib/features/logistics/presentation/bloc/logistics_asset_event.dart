import 'package:equatable/equatable.dart';
import '../../domain/entities/logistics_asset.dart';

/// Eventos para el BLoC de Logistics Asset
/// Implementa principios SOLID: Single Responsibility
abstract class LogisticsAssetEvent extends Equatable {
  const LogisticsAssetEvent();

  @override
  List<Object?> get props => [];
}

/// Evento para cargar todos los activos
class LoadLogisticsAssets extends LogisticsAssetEvent {
  final bool forceRefresh;
  final Map<String, dynamic>? filters;

  const LoadLogisticsAssets({
    this.forceRefresh = false,
    this.filters,
  });

  @override
  List<Object?> get props => [forceRefresh, filters];
}

/// Evento para cargar más activos (paginación)
class LoadMoreLogisticsAssets extends LogisticsAssetEvent {
  const LoadMoreLogisticsAssets();
}

/// Evento para crear un nuevo activo
class CreateLogisticsAsset extends LogisticsAssetEvent {
  final LogisticsAsset asset;

  const CreateLogisticsAsset({required this.asset});

  @override
  List<Object?> get props => [asset];
}

/// Evento para actualizar un activo existente
class UpdateLogisticsAsset extends LogisticsAssetEvent {
  final LogisticsAsset asset;

  const UpdateLogisticsAsset({required this.asset});

  @override
  List<Object?> get props => [asset];
}

/// Evento para eliminar un activo
class DeleteLogisticsAsset extends LogisticsAssetEvent {
  final String assetId;

  const DeleteLogisticsAsset({required this.assetId});

  @override
  List<Object?> get props => [assetId];
}

/// Evento para buscar activos
class SearchLogisticsAssets extends LogisticsAssetEvent {
  final String query;
  final Map<String, dynamic>? filters;

  const SearchLogisticsAssets({
    required this.query,
    this.filters,
  });

  @override
  List<Object?> get props => [query, filters];
}

/// Evento para filtrar activos
class FilterLogisticsAssets extends LogisticsAssetEvent {
  final Map<String, dynamic> filters;

  const FilterLogisticsAssets({required this.filters});

  @override
  List<Object?> get props => [filters];
}

/// Evento para limpiar filtros
class ClearLogisticsAssetFilters extends LogisticsAssetEvent {
  const ClearLogisticsAssetFilters();
}

/// Evento para cargar un activo específico por ID
class LoadAssetById extends LogisticsAssetEvent {
  final String assetId;

  const LoadAssetById(this.assetId);

  @override
  List<Object?> get props => [assetId];
}