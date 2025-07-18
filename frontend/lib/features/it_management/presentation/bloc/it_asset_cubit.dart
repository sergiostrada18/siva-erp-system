// 🎛️ IT Management Module - IT Asset Cubit
// Lógica de estado para gestión de activos IT

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/it_asset.dart';
import '../../domain/repositories/it_asset_repository.dart';
import '../../core/failure.dart';
import '../../services/analytics_service.dart';
import 'it_asset_state.dart';

class ITAssetCubit extends Cubit<ITAssetState> {
  final ITAssetRepository _repository;
  final ITAnalyticsService _analyticsService;

  // Estado interno
  List<ITAsset> _allAssets = [];
  List<ITAsset> _filteredAssets = [];
  String _currentSearchQuery = '';
  ITAssetSortOption _currentSortOption = ITAssetSortOption.name;
  bool _isAscending = true;
  Map<String, dynamic> _currentFilters = {};

  // Debounce timer para búsqueda
  Timer? _debounceTimer;

  ITAssetCubit({
    required ITAssetRepository repository,
    required ITAnalyticsService analyticsService,
  })  : _repository = repository,
        _analyticsService = analyticsService,
        super(const ITAssetInitial());

  @override
  Future<void> close() async {
    _debounceTimer?.cancel();
    return super.close();
  }

  // ==========================================
  // 📋 OPERACIONES PRINCIPALES
  // ==========================================

  /// Cargar todos los activos
  Future<void> loadAssets({bool refresh = false}) async {
    try {
      if (refresh || state is! ITAssetLoaded) {
        emit(ITAssetLoading(
          message: refresh ? 'Actualizando activos...' : 'Cargando activos...',
          isRefreshing: refresh,
        ));
      }

      final result = await _repository.getAllAssets();

      result.fold(
        (failure) {
          _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
          emit(ITAssetError(
            failure: failure,
            message: _getErrorMessage(failure),
            operationType: ITAssetOperationType.search,
          ));
        },
        (assets) {
          _allAssets = assets;
          _applyFiltersAndSort();
          
          final statistics = _generateStatistics();
          
          emit(ITAssetLoaded(
            assets: List.from(_allAssets),
            filteredAssets: List.from(_filteredAssets),
            filters: Map.from(_currentFilters),
            searchQuery: _currentSearchQuery,
            sortOption: _currentSortOption,
            isAscending: _isAscending,
            statistics: statistics,
            hasReachedMax: true,
            currentPage: 1,
          ));

          _analyticsService.trackEvent(ITAnalyticsEvent.moduleAccessed);
        },
      );
    } catch (e) {
      _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
      emit(ITAssetError(
        failure: const ServerFailure(message: 'Error inesperado'),
        message: 'Error inesperado al cargar activos: $e',
        operationType: ITAssetOperationType.search,
      ));
    }
  }

  /// Obtener activo por ID con detalles completos
  Future<void> loadAssetDetails(String assetId) async {
    try {
      emit(const ITAssetLoading(message: 'Cargando detalles del activo...'));

      final result = await _repository.getAssetById(assetId);

      result.fold(
        (failure) {
          _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
          emit(ITAssetError(
            failure: failure,
            message: _getErrorMessage(failure),
            operationType: ITAssetOperationType.search,
          ));
        },
        (asset) {
          if (asset != null) {
            emit(ITAssetDetailLoaded(
              asset: asset,
              maintenanceHistory: _getMockMaintenanceHistory(),
              assignmentHistory: _getMockAssignmentHistory(),
              additionalInfo: _getMockAdditionalInfo(),
            ));
            _analyticsService.trackEvent(ITAnalyticsEvent.assetViewed);
          } else {
            emit(const ITAssetError(
              failure: NotFoundFailure(message: 'Activo no encontrado'),
              message: 'El activo solicitado no fue encontrado',
              operationType: ITAssetOperationType.search,
            ));
          }
        },
      );
    } catch (e) {
      _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
      emit(ITAssetError(
        failure: const ServerFailure(message: 'Error inesperado'),
        message: 'Error al cargar detalles: $e',
        operationType: ITAssetOperationType.search,
      ));
    }
  }

  /// Crear nuevo activo
  Future<void> createAsset(ITAsset asset) async {
    try {
      emit(const ITAssetLoading(message: 'Creando activo...'));

      final result = await _repository.createAsset(asset);

      result.fold(
        (failure) {
          _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
          emit(ITAssetError(
            failure: failure,
            message: _getErrorMessage(failure),
            operationType: ITAssetOperationType.create,
          ));
        },
        (createdAsset) {
          _allAssets.insert(0, createdAsset);
          _applyFiltersAndSort();

          emit(ITAssetOperationSuccess(
            message: 'Activo "${createdAsset.name}" creado exitosamente',
            operationType: ITAssetOperationType.create,
            asset: createdAsset,
          ));

          _analyticsService.trackEvent(ITAnalyticsEvent.assetCreated);
          
          // Volver a cargar la lista actualizada
          loadAssets(refresh: true);
        },
      );
    } catch (e) {
      _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
      emit(ITAssetError(
        failure: const ServerFailure(message: 'Error inesperado'),
        message: 'Error al crear activo: $e',
        operationType: ITAssetOperationType.create,
      ));
    }
  }

  /// Actualizar activo existente
  Future<void> updateAsset(String id, ITAsset asset) async {
    try {
      emit(const ITAssetLoading(message: 'Actualizando activo...'));

      final result = await _repository.updateAsset(id, asset);

      result.fold(
        (failure) {
          _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
          emit(ITAssetError(
            failure: failure,
            message: _getErrorMessage(failure),
            operationType: ITAssetOperationType.update,
          ));
        },
        (updatedAsset) {
          final index = _allAssets.indexWhere((a) => a.id == updatedAsset.id);
          if (index != -1) {
            _allAssets[index] = updatedAsset;
            _applyFiltersAndSort();
          }

          emit(ITAssetOperationSuccess(
            message: 'Activo "${updatedAsset.name}" actualizado exitosamente',
            operationType: ITAssetOperationType.update,
            asset: updatedAsset,
          ));

          _analyticsService.trackEvent(ITAnalyticsEvent.assetUpdated);
          
          // Volver a cargar la lista actualizada
          loadAssets(refresh: true);
        },
      );
    } catch (e) {
      _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
      emit(ITAssetError(
        failure: const ServerFailure(message: 'Error inesperado'),
        message: 'Error al actualizar activo: $e',
        operationType: ITAssetOperationType.update,
      ));
    }
  }

  /// Eliminar activo
  Future<void> deleteAsset(String assetId) async {
    try {
      emit(const ITAssetLoading(message: 'Eliminando activo...'));

      final result = await _repository.deleteAsset(assetId);

      result.fold(
        (failure) {
          _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
          emit(ITAssetError(
            failure: failure,
            message: _getErrorMessage(failure),
            operationType: ITAssetOperationType.delete,
          ));
        },
        (_) {
          _allAssets.removeWhere((asset) => asset.id == assetId);
          _applyFiltersAndSort();

          emit(const ITAssetOperationSuccess(
            message: 'Activo eliminado exitosamente',
            operationType: ITAssetOperationType.delete,
          ));

          _analyticsService.trackEvent(ITAnalyticsEvent.assetDeleted);
          
          // Volver a cargar la lista actualizada
          loadAssets(refresh: true);
        },
      );
    } catch (e) {
      _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
      emit(ITAssetError(
        failure: const ServerFailure(message: 'Error inesperado'),
        message: 'Error al eliminar activo: $e',
        operationType: ITAssetOperationType.delete,
      ));
    }
  }

  // ==========================================
  // 🔍 BÚSQUEDA Y FILTROS
  // ==========================================

  /// Buscar activos con debounce
  void searchAssets(String query) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _performSearch(query);
    });
  }

  Future<void> _performSearch(String query) async {
    try {
      _currentSearchQuery = query.trim();
      
      if (query.isEmpty) {
        _applyFiltersAndSort();
        _updateLoadedState();
        return;
      }

      emit(const ITAssetLoading(message: 'Buscando activos...'));

      final result = await _repository.searchAssets(query);

      result.fold(
        (failure) {
          _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
          emit(ITAssetError(
            failure: failure,
            message: _getErrorMessage(failure),
            operationType: ITAssetOperationType.search,
          ));
        },
        (searchResults) {
          _filteredAssets = searchResults;
          _sortAssets();
          _updateLoadedState();
          _analyticsService.trackEvent(ITAnalyticsEvent.searchPerformed);
        },
      );
    } catch (e) {
      _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
      emit(ITAssetError(
        failure: const ServerFailure(message: 'Error inesperado'),
        message: 'Error en búsqueda: $e',
        operationType: ITAssetOperationType.search,
      ));
    }
  }

  /// Aplicar filtros
  Future<void> applyFilters(Map<String, dynamic> filters) async {
    _currentFilters = Map.from(filters);
    _applyFiltersAndSort();
    _updateLoadedState();
    _analyticsService.trackEvent(ITAnalyticsEvent.filterApplied);
  }

  /// Limpiar filtros
  Future<void> clearFilters() async {
    _currentFilters.clear();
    _currentSearchQuery = '';
    _applyFiltersAndSort();
    _updateLoadedState();
  }

  // ==========================================
  // 📊 ORDENAMIENTO
  // ==========================================

  /// Cambiar ordenamiento
  Future<void> setSortOption(ITAssetSortOption sortOption, {bool? ascending}) async {
    _currentSortOption = sortOption;
    if (ascending != null) {
      _isAscending = ascending;
    } else {
      // Toggle si es la misma opción
      if (_currentSortOption == sortOption) {
        _isAscending = !_isAscending;
      }
    }

    _sortAssets();
    _updateLoadedState();
  }

  // ==========================================
  // 🏷️ ASIGNACIÓN DE ACTIVOS
  // ==========================================

  /// Asignar activo a empleado
  Future<void> assignAsset(String assetId, String employeeId, String employeeName) async {
    try {
      emit(const ITAssetLoading(message: 'Asignando activo...'));

      final result = await _repository.assignAssetToEmployee(assetId, employeeId, employeeName);

      result.fold(
        (failure) {
          _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
          emit(ITAssetError(
            failure: failure,
            message: _getErrorMessage(failure),
            operationType: ITAssetOperationType.assign,
          ));
        },
        (assignedAsset) {
          final index = _allAssets.indexWhere((a) => a.id == assetId);
          if (index != -1) {
            _allAssets[index] = assignedAsset;
            _applyFiltersAndSort();
          }

          emit(ITAssetOperationSuccess(
            message: 'Activo asignado exitosamente',
            operationType: ITAssetOperationType.assign,
            asset: assignedAsset,
          ));

          _analyticsService.trackEvent(ITAnalyticsEvent.assetAssigned);
          loadAssets(refresh: true);
        },
      );
    } catch (e) {
      _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
      emit(ITAssetError(
        failure: const ServerFailure(message: 'Error inesperado'),
        message: 'Error al asignar activo: $e',
        operationType: ITAssetOperationType.assign,
      ));
    }
  }

  /// Desasignar activo
  Future<void> unassignAsset(String assetId) async {
    try {
      emit(const ITAssetLoading(message: 'Desasignando activo...'));

      final result = await _repository.unassignAssetFromEmployee(assetId);

      result.fold(
        (failure) {
          _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
          emit(ITAssetError(
            failure: failure,
            message: _getErrorMessage(failure),
            operationType: ITAssetOperationType.unassign,
          ));
        },
        (unassignedAsset) {
          final index = _allAssets.indexWhere((a) => a.id == assetId);
          if (index != -1) {
            _allAssets[index] = unassignedAsset;
            _applyFiltersAndSort();
          }

          emit(ITAssetOperationSuccess(
            message: 'Activo desasignado exitosamente',
            operationType: ITAssetOperationType.unassign,
            asset: unassignedAsset,
          ));

          _analyticsService.trackEvent(ITAnalyticsEvent.assetReturned);
          loadAssets(refresh: true);
        },
      );
    } catch (e) {
      _analyticsService.trackEvent(ITAnalyticsEvent.errorOccurred);
      emit(ITAssetError(
        failure: const ServerFailure(message: 'Error inesperado'),
        message: 'Error al desasignar activo: $e',
        operationType: ITAssetOperationType.unassign,
      ));
    }
  }

  // ==========================================
  // 🔧 MÉTODOS AUXILIARES PRIVADOS
  // ==========================================

  void _applyFiltersAndSort() {
    _filteredAssets = List.from(_allAssets);

    // Aplicar búsqueda si hay query
    if (_currentSearchQuery.isNotEmpty) {
      _filteredAssets = _filteredAssets.where((asset) =>
        asset.name.toLowerCase().contains(_currentSearchQuery.toLowerCase()) ||
        asset.model.toLowerCase().contains(_currentSearchQuery.toLowerCase()) ||
        asset.brand.toLowerCase().contains(_currentSearchQuery.toLowerCase()) ||
        asset.serialNumber.toLowerCase().contains(_currentSearchQuery.toLowerCase()) ||
        asset.type.toString().toLowerCase().contains(_currentSearchQuery.toLowerCase())
      ).toList();
    }

    // Aplicar filtros
    if (_currentFilters.isNotEmpty) {
      _filteredAssets = _filteredAssets.where((asset) {
        for (final entry in _currentFilters.entries) {
          final key = entry.key;
          final value = entry.value;
          
          switch (key) {
            case 'type':
              if (value != null && asset.type.toString() != value) return false;
              break;
            case 'status':
              if (value != null && asset.status.toString() != value) return false;
              break;
            case 'brand':
              if (value != null && asset.brand != value) return false;
              break;
            case 'location':
              if (value != null && asset.location != value) return false;
              break;
            case 'assigned':
              if (value == true && asset.assignedToEmployeeId == null) return false;
              if (value == false && asset.assignedToEmployeeId != null) return false;
              break;
            case 'warrantyExpired':
              final now = DateTime.now();
              if (value == true && (asset.warrantyExpiration == null || asset.warrantyExpiration!.isAfter(now))) return false;
              if (value == false && (asset.warrantyExpiration != null && asset.warrantyExpiration!.isBefore(now))) return false;
              break;
          }
        }
        return true;
      }).toList();
    }

    _sortAssets();
  }

  void _sortAssets() {
    _filteredAssets.sort((a, b) {
      dynamic aValue, bValue;
      
      switch (_currentSortOption) {
        case ITAssetSortOption.name:
          aValue = a.name.toLowerCase();
          bValue = b.name.toLowerCase();
          break;
        case ITAssetSortOption.model:
          aValue = a.model.toLowerCase();
          bValue = b.model.toLowerCase();
          break;
        case ITAssetSortOption.brand:
          aValue = a.brand.toLowerCase();
          bValue = b.brand.toLowerCase();
          break;
        case ITAssetSortOption.type:
          aValue = a.type.toString().toLowerCase();
          bValue = b.type.toString().toLowerCase();
          break;
        case ITAssetSortOption.status:
          aValue = a.status.toString().toLowerCase();
          bValue = b.status.toString().toLowerCase();
          break;
        case ITAssetSortOption.location:
          aValue = a.location?.toLowerCase() ?? '';
          bValue = b.location?.toLowerCase() ?? '';
          break;
        case ITAssetSortOption.createdAt:
          aValue = a.createdAt;
          bValue = b.createdAt;
          break;
        case ITAssetSortOption.updatedAt:
          aValue = a.updatedAt;
          bValue = b.updatedAt;
          break;
        case ITAssetSortOption.purchaseDate:
          aValue = a.purchaseDate ?? DateTime(1900);
          bValue = b.purchaseDate ?? DateTime(1900);
          break;
        case ITAssetSortOption.warrantyExpiration:
          aValue = a.warrantyExpiration ?? DateTime(2100);
          bValue = b.warrantyExpiration ?? DateTime(2100);
          break;
      }

      final comparison = Comparable.compare(aValue, bValue);
      return _isAscending ? comparison : -comparison;
    });
  }

  void _updateLoadedState() {
    if (state is ITAssetLoaded || state is ITAssetLoading) {
      final statistics = _generateStatistics();
      
      emit(ITAssetLoaded(
        assets: List.from(_allAssets),
        filteredAssets: List.from(_filteredAssets),
        filters: Map.from(_currentFilters),
        searchQuery: _currentSearchQuery,
        sortOption: _currentSortOption,
        isAscending: _isAscending,
        statistics: statistics,
        hasReachedMax: true,
        currentPage: 1,
      ));
    }
  }

  Map<String, dynamic> _generateStatistics() {
    final total = _allAssets.length;
    final filtered = _filteredAssets.length;
    
    final typeStats = <String, int>{};
    final statusStats = <String, int>{};
    final brandStats = <String, int>{};
    int assignedCount = 0;
    int expiredWarrantyCount = 0;
    
    final now = DateTime.now();
    
    for (final asset in _filteredAssets) {
      // Estadísticas por tipo
      final typeKey = asset.type.toString();
      typeStats[typeKey] = (typeStats[typeKey] ?? 0) + 1;
      
      // Estadísticas por estado
      final statusKey = asset.status.toString();
      statusStats[statusKey] = (statusStats[statusKey] ?? 0) + 1;
      
      // Estadísticas por marca
      brandStats[asset.brand] = (brandStats[asset.brand] ?? 0) + 1;
      
      // Conteo de asignados
      if (asset.assignedToEmployeeId != null) assignedCount++;
      
      // Conteo de garantías vencidas
      if (asset.warrantyExpiration != null && asset.warrantyExpiration!.isBefore(now)) {
        expiredWarrantyCount++;
      }
    }

    return {
      'total': total,
      'filtered': filtered,
      'assigned': assignedCount,
      'unassigned': filtered - assignedCount,
      'expiredWarranty': expiredWarrantyCount,
      'typeBreakdown': typeStats,
      'statusBreakdown': statusStats,
      'brandBreakdown': brandStats,
      'assignmentPercentage': filtered > 0 ? (assignedCount / filtered * 100).round() : 0,
      'warrantyExpiredPercentage': filtered > 0 ? (expiredWarrantyCount / filtered * 100).round() : 0,
    };
  }

  List<Map<String, dynamic>> _getMockMaintenanceHistory() {
    return [
      {
        'id': '1',
        'date': DateTime.now().subtract(const Duration(days: 30)),
        'type': 'Mantenimiento preventivo',
        'description': 'Limpieza y revisión general',
        'technician': 'Juan Pérez',
        'cost': 50.0,
      },
      {
        'id': '2',
        'date': DateTime.now().subtract(const Duration(days: 90)),
        'type': 'Reparación',
        'description': 'Cambio de disco duro',
        'technician': 'María García',
        'cost': 120.0,
      },
    ];
  }

  List<Map<String, dynamic>> _getMockAssignmentHistory() {
    return [
      {
        'id': '1',
        'employee': 'Carlos Rodríguez',
        'assignedDate': DateTime.now().subtract(const Duration(days: 60)),
        'unassignedDate': DateTime.now().subtract(const Duration(days: 10)),
        'duration': 50,
        'notes': 'Asignación para proyecto especial',
      },
      {
        'id': '2',
        'employee': 'Ana López',
        'assignedDate': DateTime.now().subtract(const Duration(days: 200)),
        'unassignedDate': DateTime.now().subtract(const Duration(days: 65)),
        'duration': 135,
        'notes': 'Uso en oficina principal',
      },
    ];
  }

  Map<String, dynamic> _getMockAdditionalInfo() {
    return {
      'totalMaintenanceCost': 170.0,
      'averageUsageDays': 92,
      'lastMaintenanceDate': DateTime.now().subtract(const Duration(days: 30)),
      'nextMaintenanceDue': DateTime.now().add(const Duration(days: 60)),
      'utilizationRate': 85,
      'performanceScore': 4.2,
    };
  }

  String _getErrorMessage(ITFailure failure) {
    switch (failure.runtimeType) {
      case NetworkFailure:
        return 'Error de conexión. Verifica tu internet.';
      case ServerFailure:
        return 'Error del servidor. Inténtalo más tarde.';
      case ValidationFailure:
        return 'Datos inválidos. Revisa la información.';
      case NotFoundFailure:
        return 'Activo no encontrado.';
      case AuthFailure:
        return 'No tienes permisos para esta acción.';
      default:
        return failure.message;
    }
  }
}
