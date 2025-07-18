/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer  
/// 🚛 Estados del BLoC de Logística - SIVA ERP
/// 
/// NOTA: Este archivo contiene la definición completa del BLoC para
/// cuando se implemente la arquitectura completa con backend.
/// Actualmente se usa la implementación simple con datos mock.

import 'package:equatable/equatable.dart';

abstract class LogisticsState extends Equatable {
  const LogisticsState();

  @override
  List<Object?> get props => [];
}

// Estado inicial
class LogisticsInitial extends LogisticsState {
  const LogisticsInitial();
}

// Estados de carga
class LogisticsLoading extends LogisticsState {
  const LogisticsLoading();
}

class AssetsLoading extends LogisticsState {
  const AssetsLoading();
}

class VehiclesLoading extends LogisticsState {
  const VehiclesLoading();
}

// Estados de éxito con datos genéricos (sin entidades específicas)
class LogisticsLoaded extends LogisticsState {
  final List<Map<String, dynamic>> assets;
  final List<Map<String, dynamic>> vehicles;
  final List<Map<String, dynamic>> maintenanceRecords;
  final List<Map<String, dynamic>> projects;

  const LogisticsLoaded({
    required this.assets,
    required this.vehicles,
    required this.maintenanceRecords,
    required this.projects,
  });

  @override
  List<Object?> get props => [assets, vehicles, maintenanceRecords, projects];
}

class AssetsLoaded extends LogisticsState {
  final List<Map<String, dynamic>> assets;
  final String? appliedFilter;
  final String? searchQuery;

  const AssetsLoaded({
    required this.assets,
    this.appliedFilter,
    this.searchQuery,
  });

  @override
  List<Object?> get props => [assets, appliedFilter, searchQuery];
}

class VehiclesLoaded extends LogisticsState {
  final List<Map<String, dynamic>> vehicles;
  final String? appliedFilter;
  final String? searchQuery;

  const VehiclesLoaded({
    required this.vehicles,
    this.appliedFilter,
    this.searchQuery,
  });

  @override
  List<Object?> get props => [vehicles, appliedFilter, searchQuery];
}

class MaintenanceRecordsLoaded extends LogisticsState {
  final List<Map<String, dynamic>> maintenanceRecords;

  const MaintenanceRecordsLoaded({
    required this.maintenanceRecords,
  });

  @override
  List<Object?> get props => [maintenanceRecords];
}

class ProjectsLoaded extends LogisticsState {
  final List<Map<String, dynamic>> projects;

  const ProjectsLoaded({
    required this.projects,
  });

  @override
  List<Object?> get props => [projects];
}

// Estados de operaciones
class AssetCreated extends LogisticsState {
  final Map<String, dynamic> asset;
  final String message;

  const AssetCreated({
    required this.asset,
    required this.message,
  });

  @override
  List<Object?> get props => [asset, message];
}

class AssetUpdated extends LogisticsState {
  final Map<String, dynamic> asset;
  final String message;

  const AssetUpdated({
    required this.asset,
    required this.message,
  });

  @override
  List<Object?> get props => [asset, message];
}

class AssetDeleted extends LogisticsState {
  final String assetId;
  final String message;

  const AssetDeleted({
    required this.assetId,
    required this.message,
  });

  @override
  List<Object?> get props => [assetId, message];
}

class VehicleCreated extends LogisticsState {
  final Map<String, dynamic> vehicle;
  final String message;

  const VehicleCreated({
    required this.vehicle,
    required this.message,
  });

  @override
  List<Object?> get props => [vehicle, message];
}

class VehicleUpdated extends LogisticsState {
  final Map<String, dynamic> vehicle;
  final String message;

  const VehicleUpdated({
    required this.vehicle,
    required this.message,
  });

  @override
  List<Object?> get props => [vehicle, message];
}

class VehicleDeleted extends LogisticsState {
  final String vehicleId;
  final String message;

  const VehicleDeleted({
    required this.vehicleId,
    required this.message,
  });

  @override
  List<Object?> get props => [vehicleId, message];
}

// Estados de solicitudes de combustible
class FuelRequestsLoaded extends LogisticsState {
  final List<Map<String, dynamic>> fuelRequests;

  const FuelRequestsLoaded({
    required this.fuelRequests,
  });

  @override
  List<Object?> get props => [fuelRequests];
}

class FuelRequestCreated extends LogisticsState {
  final Map<String, dynamic> fuelRequest;
  final String message;

  const FuelRequestCreated({
    required this.fuelRequest,
    required this.message,
  });

  @override
  List<Object?> get props => [fuelRequest, message];
}

class FuelRequestApproved extends LogisticsState {
  final String requestId;
  final String message;

  const FuelRequestApproved({
    required this.requestId,
    required this.message,
  });

  @override
  List<Object?> get props => [requestId, message];
}

class FuelRequestRejected extends LogisticsState {
  final String requestId;
  final String reason;
  final String message;

  const FuelRequestRejected({
    required this.requestId,
    required this.reason,
    required this.message,
  });

  @override
  List<Object?> get props => [requestId, reason, message];
}

// Estados de mantenimiento
class MaintenanceRecordCreated extends LogisticsState {
  final Map<String, dynamic> maintenanceRecord;
  final String message;

  const MaintenanceRecordCreated({
    required this.maintenanceRecord,
    required this.message,
  });

  @override
  List<Object?> get props => [maintenanceRecord, message];
}

class MaintenanceRecordUpdated extends LogisticsState {
  final Map<String, dynamic> maintenanceRecord;
  final String message;

  const MaintenanceRecordUpdated({
    required this.maintenanceRecord,
    required this.message,
  });

  @override
  List<Object?> get props => [maintenanceRecord, message];
}

// Estados de error
class LogisticsError extends LogisticsState {
  final String message;
  final String? errorCode;
  final dynamic error;

  const LogisticsError({
    required this.message,
    this.errorCode,
    this.error,
  });

  @override
  List<Object?> get props => [message, errorCode, error];
}

class AssetCreationError extends LogisticsState {
  final String message;
  final Map<String, dynamic>? validationErrors;

  const AssetCreationError({
    required this.message,
    this.validationErrors,
  });

  @override
  List<Object?> get props => [message, validationErrors];
}

class VehicleCreationError extends LogisticsState {
  final String message;
  final Map<String, dynamic>? validationErrors;

  const VehicleCreationError({
    required this.message,
    this.validationErrors,
  });

  @override
  List<Object?> get props => [message, validationErrors];
}

class FuelRequestError extends LogisticsState {
  final String message;
  final String? requestId;

  const FuelRequestError({
    required this.message,
    this.requestId,
  });

  @override
  List<Object?> get props => [message, requestId];
}

class MaintenanceError extends LogisticsState {
  final String message;
  final String? recordId;

  const MaintenanceError({
    required this.message,
    this.recordId,
  });

  @override
  List<Object?> get props => [message, recordId];
}

/*
TODO: Para la implementación completa con backend, descomentar estos imports
y cambiar Map<String, dynamic> por las entidades tipadas:

import '../../domain/entities/logistics_asset.dart';
import '../../domain/entities/vehicle.dart';
import '../../domain/entities/maintenance_record.dart';
import '../../domain/entities/project.dart';

Luego reemplazar Map<String, dynamic> por:
- LogisticsAsset
- Vehicle
- MaintenanceRecord
- Project
*/
