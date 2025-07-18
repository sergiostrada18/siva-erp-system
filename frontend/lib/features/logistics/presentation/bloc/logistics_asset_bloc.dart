import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/logistics_asset.dart';
import '../../domain/repositories/logistics_asset_repository.dart';
import 'logistics_asset_event.dart';
import 'logistics_asset_state.dart';

/// BLoC for managing Logistics Asset state
/// 
/// This class follows the BLoC pattern and SOLID principles:
/// - Single Responsibility: Manages logistics asset state only
/// - Open/Closed: Open for extension, closed for modification
/// - Dependency Inversion: Depends on use case abstractions
class LogisticsAssetBloc extends Bloc<LogisticsAssetEvent, LogisticsAssetState> {
  final LogisticsAssetRepository _repository;
  
  LogisticsAssetBloc(this._repository) : super(const LogisticsAssetInitial()) {
    on<LoadLogisticsAssets>(_onLoadLogisticsAssets);
    on<LoadMoreLogisticsAssets>(_onLoadMoreLogisticsAssets);
    on<LoadAssetById>(_onLoadAssetById);
    on<CreateLogisticsAsset>(_onCreateLogisticsAsset);
    on<UpdateLogisticsAsset>(_onUpdateLogisticsAsset);
    on<DeleteLogisticsAsset>(_onDeleteLogisticsAsset);
    on<SearchLogisticsAssets>(_onSearchLogisticsAssets);
    on<FilterLogisticsAssets>(_onFilterLogisticsAssets);
    on<ClearLogisticsAssetFilters>(_onClearLogisticsAssetFilters);
  }

  Future<void> _onLoadLogisticsAssets(
    LoadLogisticsAssets event,
    Emitter<LogisticsAssetState> emit,
  ) async {
    try {
      emit(const LogisticsAssetLoading());
      
      // Use repository to get real data from API
      final result = await _repository.getAssets(
        page: 1,
        limit: 50,
      );
      
      if (result.isSuccess) {
        emit(LogisticsAssetLoaded(
          assets: result.data!,
          hasReachedMax: result.data!.length < 50,
          currentPage: 1,
        ));
      } else {
        emit(LogisticsAssetError(
          message: result.error!,
        ));
      }
    } catch (e) {
      emit(LogisticsAssetError(
        message: 'Error al cargar activos: ${e.toString()}',
      ));
    }
  }

  Future<void> _onLoadMoreLogisticsAssets(
    LoadMoreLogisticsAssets event,
    Emitter<LogisticsAssetState> emit,
  ) async {
    final currentState = state;
    if (currentState is LogisticsAssetLoaded && !currentState.hasReachedMax) {
      try {
        // Implementation for pagination
        await Future.delayed(const Duration(milliseconds: 500));
        
        emit(currentState.copyWith(hasReachedMax: true));
      } catch (e) {
        emit(LogisticsAssetError(
          message: 'Error al cargar más activos: ${e.toString()}',
        ));
      }
    }
  }

  Future<void> _onCreateLogisticsAsset(
    CreateLogisticsAsset event,
    Emitter<LogisticsAssetState> emit,
  ) async {
    try {
      emit(const LogisticsAssetLoading());
      
      // Simulated creation
      await Future.delayed(const Duration(milliseconds: 1000));
      
      emit(LogisticsAssetCreated(asset: event.asset));
      
      // Reload assets after creation
      add(const LoadLogisticsAssets(forceRefresh: true));
    } catch (e) {
      emit(LogisticsAssetError(
        message: 'Error al crear activo: ${e.toString()}',
      ));
    }
  }

  Future<void> _onUpdateLogisticsAsset(
    UpdateLogisticsAsset event,
    Emitter<LogisticsAssetState> emit,
  ) async {
    try {
      emit(const LogisticsAssetLoading());
      
      // Simulated update
      await Future.delayed(const Duration(milliseconds: 1000));
      
      emit(LogisticsAssetUpdated(asset: event.asset));
      
      // Reload assets after update
      add(const LoadLogisticsAssets(forceRefresh: true));
    } catch (e) {
      emit(LogisticsAssetError(
        message: 'Error al actualizar activo: ${e.toString()}',
      ));
    }
  }

  Future<void> _onDeleteLogisticsAsset(
    DeleteLogisticsAsset event,
    Emitter<LogisticsAssetState> emit,
  ) async {
    try {
      emit(const LogisticsAssetLoading());
      
      // Simulated deletion
      await Future.delayed(const Duration(milliseconds: 1000));
      
      emit(LogisticsAssetDeleted(assetId: event.assetId));
      
      // Reload assets after deletion
      add(const LoadLogisticsAssets(forceRefresh: true));
    } catch (e) {
      emit(LogisticsAssetError(
        message: 'Error al eliminar activo: ${e.toString()}',
      ));
    }
  }

  Future<void> _onSearchLogisticsAssets(
    SearchLogisticsAssets event,
    Emitter<LogisticsAssetState> emit,
  ) async {
    try {
      emit(const LogisticsAssetLoading());
      
      // Simulated search
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Empty results for now
      const assets = <LogisticsAsset>[];
      
      emit(const LogisticsAssetLoaded(
        assets: assets,
        hasReachedMax: true,
        currentPage: 1,
      ));
    } catch (e) {
      emit(LogisticsAssetError(
        message: 'Error en la búsqueda: ${e.toString()}',
      ));
    }
  }

  Future<void> _onFilterLogisticsAssets(
    FilterLogisticsAssets event,
    Emitter<LogisticsAssetState> emit,
  ) async {
    try {
      emit(const LogisticsAssetLoading());
      
      // Simulated filtering
      await Future.delayed(const Duration(milliseconds: 500));
      
      // Empty results for now
      const assets = <LogisticsAsset>[];
      
      emit(const LogisticsAssetLoaded(
        assets: assets,
        hasReachedMax: true,
        currentPage: 1,
      ));
    } catch (e) {
      emit(LogisticsAssetError(
        message: 'Error al filtrar activos: ${e.toString()}',
      ));
    }
  }

  Future<void> _onClearLogisticsAssetFilters(
    ClearLogisticsAssetFilters event,
    Emitter<LogisticsAssetState> emit,
  ) async {
    // Simply reload assets without filters
    add(const LoadLogisticsAssets(forceRefresh: true));
  }

  Future<void> _onLoadAssetById(
    LoadAssetById event,
    Emitter<LogisticsAssetState> emit,
  ) async {
    try {
      emit(const LogisticsAssetDetailLoading());
      
      final result = await _repository.getAssetById(event.assetId);
      
      if (result.isSuccess) {
        emit(LogisticsAssetDetailLoaded(asset: result.data!));
      } else {
        emit(LogisticsAssetDetailError(message: result.error!));
      }
    } catch (e) {
      emit(LogisticsAssetDetailError(
        message: 'Error inesperado al cargar activo: ${e.toString()}',
      ));
    }
  }
}
