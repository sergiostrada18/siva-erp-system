import 'package:equatable/equatable.dart';
import '../../domain/entities/logistics_asset.dart';

/// Estados para el BLoC de Logistics Asset
/// Implementa principios SOLID: Single Responsibility
abstract class LogisticsAssetState extends Equatable {
  const LogisticsAssetState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class LogisticsAssetInitial extends LogisticsAssetState {
  const LogisticsAssetInitial();
}

/// Estado de carga
class LogisticsAssetLoading extends LogisticsAssetState {
  const LogisticsAssetLoading();
}

/// Estado de éxito al cargar activos
class LogisticsAssetLoaded extends LogisticsAssetState {
  final List<LogisticsAsset> assets;
  final bool hasReachedMax;
  final int currentPage;

  const LogisticsAssetLoaded({
    required this.assets,
    this.hasReachedMax = false,
    this.currentPage = 1,
  });

  LogisticsAssetLoaded copyWith({
    List<LogisticsAsset>? assets,
    bool? hasReachedMax,
    int? currentPage,
  }) {
    return LogisticsAssetLoaded(
      assets: assets ?? this.assets,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      currentPage: currentPage ?? this.currentPage,
    );
  }

  @override
  List<Object?> get props => [assets, hasReachedMax, currentPage];
}

/// Estado de error
class LogisticsAssetError extends LogisticsAssetState {
  final String message;
  final String? errorCode;

  const LogisticsAssetError({
    required this.message,
    this.errorCode,
  });

  @override
  List<Object?> get props => [message, errorCode];
}

/// Estado de éxito al crear un activo
class LogisticsAssetCreated extends LogisticsAssetState {
  final LogisticsAsset asset;

  const LogisticsAssetCreated({required this.asset});

  @override
  List<Object?> get props => [asset];
}

/// Estado de éxito al actualizar un activo
class LogisticsAssetUpdated extends LogisticsAssetState {
  final LogisticsAsset asset;

  const LogisticsAssetUpdated({required this.asset});

  @override
  List<Object?> get props => [asset];
}

/// Estado de éxito al eliminar un activo
class LogisticsAssetDeleted extends LogisticsAssetState {
  final String assetId;

  const LogisticsAssetDeleted({required this.assetId});

  @override
  List<Object?> get props => [assetId];
}

/// Estado para mostrar activo individual
class LogisticsAssetDetailLoaded extends LogisticsAssetState {
  final LogisticsAsset asset;

  const LogisticsAssetDetailLoaded({required this.asset});

  @override
  List<Object?> get props => [asset];
}

/// Estado de carga para activo individual
class LogisticsAssetDetailLoading extends LogisticsAssetState {
  const LogisticsAssetDetailLoading();
}

/// Estado de error para activo individual
class LogisticsAssetDetailError extends LogisticsAssetState {
  final String message;

  const LogisticsAssetDetailError({required this.message});

  @override
  List<Object?> get props => [message];
}