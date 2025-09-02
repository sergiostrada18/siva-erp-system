// 🎛️ IT Management Module - IT Asset Cubit States
// Estados para la gestión de activos IT

import 'package:equatable/equatable.dart';
import '../../domain/entities/it_asset.dart';
import '../../core/failure.dart';

/// Estado base para el cubit de activos IT
abstract class ITAssetState extends Equatable {
  const ITAssetState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class ITAssetInitial extends ITAssetState {
  const ITAssetInitial();
}

/// Estado de carga
class ITAssetLoading extends ITAssetState {
  final String? message;
  final bool isRefreshing;

  const ITAssetLoading({
    this.message,
    this.isRefreshing = false,
  });

  @override
  List<Object?> get props => [message, isRefreshing];
}

/// Estado de éxito con lista de activos
class ITAssetLoaded extends ITAssetState {
  final List<ITAsset> assets;
  final List<ITAsset> filteredAssets;
  final Map<String, dynamic> filters;
  final String searchQuery;
  final ITAssetSortOption sortOption;
  final bool isAscending;
  final Map<String, dynamic> statistics;
  final bool hasReachedMax;
  final int currentPage;

  const ITAssetLoaded({
    required this.assets,
    required this.filteredAssets,
    this.filters = const {},
    this.searchQuery = '',
    this.sortOption = ITAssetSortOption.name,
    this.isAscending = true,
    this.statistics = const {},
    this.hasReachedMax = false,
    this.currentPage = 1,
  });

  @override
  List<Object?> get props => [
    assets,
    filteredAssets,
    filters,
    searchQuery,
    sortOption,
    isAscending,
    statistics,
    hasReachedMax,
    currentPage,
  ];

  ITAssetLoaded copyWith({
    List<ITAsset>? assets,
    List<ITAsset>? filteredAssets,
    Map<String, dynamic>? filters,
    String? searchQuery,
    ITAssetSortOption? sortOption,
    bool? isAscending,
    Map<String, dynamic>? statistics,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return ITAssetLoaded(
      assets: assets ?? this.assets,
      filteredAssets: filteredAssets ?? this.filteredAssets,
      filters: filters ?? this.filters,
      searchQuery: searchQuery ?? this.searchQuery,
      sortOption: sortOption ?? this.sortOption,
      isAscending: isAscending ?? this.isAscending,
      statistics: statistics ?? this.statistics,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }
}

/// Estado de un activo específico cargado
class ITAssetDetailLoaded extends ITAssetState {
  final ITAsset asset;
  final List<Map<String, dynamic>> maintenanceHistory;
  final List<Map<String, dynamic>> assignmentHistory;
  final Map<String, dynamic> additionalInfo;

  const ITAssetDetailLoaded({
    required this.asset,
    this.maintenanceHistory = const [],
    this.assignmentHistory = const [],
    this.additionalInfo = const {},
  });

  @override
  List<Object?> get props => [
    asset,
    maintenanceHistory,
    assignmentHistory,
    additionalInfo,
  ];
}

/// Estado de operación exitosa
class ITAssetOperationSuccess extends ITAssetState {
  final String message;
  final ITAssetOperationType operationType;
  final ITAsset? asset;

  const ITAssetOperationSuccess({
    required this.message,
    required this.operationType,
    this.asset,
  });

  @override
  List<Object?> get props => [message, operationType, asset];
}

/// Estado de error
class ITAssetError extends ITAssetState {
  final ITFailure failure;
  final String message;
  final ITAssetOperationType? operationType;
  final bool canRetry;

  const ITAssetError({
    required this.failure,
    required this.message,
    this.operationType,
    this.canRetry = true,
  });

  @override
  List<Object?> get props => [failure, message, operationType, canRetry];
}

/// Estado de sincronización
class ITAssetSyncing extends ITAssetState {
  final int totalItems;
  final int syncedItems;
  final String currentOperation;
  final bool isComplete;

  const ITAssetSyncing({
    required this.totalItems,
    required this.syncedItems,
    required this.currentOperation,
    this.isComplete = false,
  });

  double get progress => totalItems > 0 ? syncedItems / totalItems : 0.0;

  @override
  List<Object?> get props => [totalItems, syncedItems, currentOperation, isComplete];
}

/// Estado sin conexión
class ITAssetOffline extends ITAssetState {
  final List<ITAsset> cachedAssets;
  final int pendingSyncCount;
  final String message;

  const ITAssetOffline({
    required this.cachedAssets,
    required this.pendingSyncCount,
    this.message = 'Sin conexión - mostrando datos en cache',
  });

  @override
  List<Object?> get props => [cachedAssets, pendingSyncCount, message];
}

// ==========================================
// 🎯 ENUMS Y TIPOS AUXILIARES
// ==========================================

/// Opciones de ordenamiento
enum ITAssetSortOption {
  name,
  model,
  brand,
  type,
  status,
  location,
  createdAt,
  updatedAt,
  purchaseDate,
  warrantyExpiration,
}

/// Tipos de operaciones
enum ITAssetOperationType {
  create,
  update,
  delete,
  assign,
  unassign,
  sync,
  export,
  search,
  filter,
}

/// Extensiones para mejorar UX
extension ITAssetSortOptionExtension on ITAssetSortOption {
  String get displayName {
    switch (this) {
      case ITAssetSortOption.name:
        return 'Nombre';
      case ITAssetSortOption.model:
        return 'Modelo';
      case ITAssetSortOption.brand:
        return 'Marca';
      case ITAssetSortOption.type:
        return 'Tipo';
      case ITAssetSortOption.status:
        return 'Estado';
      case ITAssetSortOption.location:
        return 'Ubicación';
      case ITAssetSortOption.createdAt:
        return 'Fecha de creación';
      case ITAssetSortOption.updatedAt:
        return 'Última actualización';
      case ITAssetSortOption.purchaseDate:
        return 'Fecha de compra';
      case ITAssetSortOption.warrantyExpiration:
        return 'Vencimiento garantía';
    }
  }

  String get icon {
    switch (this) {
      case ITAssetSortOption.name:
        return '📝';
      case ITAssetSortOption.model:
        return '🏷️';
      case ITAssetSortOption.brand:
        return '🏢';
      case ITAssetSortOption.type:
        return '📱';
      case ITAssetSortOption.status:
        return '📊';
      case ITAssetSortOption.location:
        return '📍';
      case ITAssetSortOption.createdAt:
        return '📅';
      case ITAssetSortOption.updatedAt:
        return '🔄';
      case ITAssetSortOption.purchaseDate:
        return '💰';
      case ITAssetSortOption.warrantyExpiration:
        return '⏰';
    }
  }
}

extension ITAssetOperationTypeExtension on ITAssetOperationType {
  String get displayName {
    switch (this) {
      case ITAssetOperationType.create:
        return 'Crear activo';
      case ITAssetOperationType.update:
        return 'Actualizar activo';
      case ITAssetOperationType.delete:
        return 'Eliminar activo';
      case ITAssetOperationType.assign:
        return 'Asignar activo';
      case ITAssetOperationType.unassign:
        return 'Desasignar activo';
      case ITAssetOperationType.sync:
        return 'Sincronizar datos';
      case ITAssetOperationType.export:
        return 'Exportar datos';
      case ITAssetOperationType.search:
        return 'Buscar activos';
      case ITAssetOperationType.filter:
        return 'Filtrar activos';
    }
  }

  String get successMessage {
    switch (this) {
      case ITAssetOperationType.create:
        return 'Activo creado exitosamente';
      case ITAssetOperationType.update:
        return 'Activo actualizado exitosamente';
      case ITAssetOperationType.delete:
        return 'Activo eliminado exitosamente';
      case ITAssetOperationType.assign:
        return 'Activo asignado exitosamente';
      case ITAssetOperationType.unassign:
        return 'Activo desasignado exitosamente';
      case ITAssetOperationType.sync:
        return 'Datos sincronizados exitosamente';
      case ITAssetOperationType.export:
        return 'Datos exportados exitosamente';
      case ITAssetOperationType.search:
        return 'Búsqueda completada';
      case ITAssetOperationType.filter:
        return 'Filtros aplicados';
    }
  }
}
