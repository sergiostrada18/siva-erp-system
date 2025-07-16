/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer  
/// 🚛 Eventos del BLoC de Logística - SIVA ERP

import 'package:equatable/equatable.dart';

abstract class LogisticsEvent extends Equatable {
  const LogisticsEvent();

  @override
  List<Object?> get props => [];
}

// Eventos para cargar datos
class LoadLogisticsAssets extends LogisticsEvent {
  const LoadLogisticsAssets();
}

class LoadVehicles extends LogisticsEvent {
  const LoadVehicles();
}

class LoadMaintenanceRecords extends LogisticsEvent {
  const LoadMaintenanceRecords();
}

class LoadProjects extends LogisticsEvent {
  const LoadProjects();
}

// Eventos para crear/actualizar
class CreateLogisticsAsset extends LogisticsEvent {
  final Map<String, dynamic> assetData;

  const CreateLogisticsAsset(this.assetData);

  @override
  List<Object?> get props => [assetData];
}

class UpdateLogisticsAsset extends LogisticsEvent {
  final String assetId;
  final Map<String, dynamic> assetData;

  const UpdateLogisticsAsset(this.assetId, this.assetData);

  @override
  List<Object?> get props => [assetId, assetData];
}

class DeleteLogisticsAsset extends LogisticsEvent {
  final String assetId;

  const DeleteLogisticsAsset(this.assetId);

  @override
  List<Object?> get props => [assetId];
}

// Eventos para vehículos
class CreateVehicle extends LogisticsEvent {
  final Map<String, dynamic> vehicleData;

  const CreateVehicle(this.vehicleData);

  @override
  List<Object?> get props => [vehicleData];
}

class UpdateVehicle extends LogisticsEvent {
  final String vehicleId;
  final Map<String, dynamic> vehicleData;

  const UpdateVehicle(this.vehicleId, this.vehicleData);

  @override
  List<Object?> get props => [vehicleId, vehicleData];
}

class DeleteVehicle extends LogisticsEvent {
  final String vehicleId;

  const DeleteVehicle(this.vehicleId);

  @override
  List<Object?> get props => [vehicleId];
}

// Eventos para solicitudes de combustible
class LoadFuelRequests extends LogisticsEvent {
  const LoadFuelRequests();
}

class CreateFuelRequest extends LogisticsEvent {
  final Map<String, dynamic> requestData;

  const CreateFuelRequest(this.requestData);

  @override
  List<Object?> get props => [requestData];
}

class ApproveFuelRequest extends LogisticsEvent {
  final String requestId;

  const ApproveFuelRequest(this.requestId);

  @override
  List<Object?> get props => [requestId];
}

class RejectFuelRequest extends LogisticsEvent {
  final String requestId;
  final String reason;

  const RejectFuelRequest(this.requestId, this.reason);

  @override
  List<Object?> get props => [requestId, reason];
}

// Eventos para mantenimiento
class CreateMaintenanceRecord extends LogisticsEvent {
  final Map<String, dynamic> maintenanceData;

  const CreateMaintenanceRecord(this.maintenanceData);

  @override
  List<Object?> get props => [maintenanceData];
}

class UpdateMaintenanceRecord extends LogisticsEvent {
  final String recordId;
  final Map<String, dynamic> maintenanceData;

  const UpdateMaintenanceRecord(this.recordId, this.maintenanceData);

  @override
  List<Object?> get props => [recordId, maintenanceData];
}

// Eventos para filtros y búsqueda
class FilterAssetsByStatus extends LogisticsEvent {
  final String status;

  const FilterAssetsByStatus(this.status);

  @override
  List<Object?> get props => [status];
}

class FilterAssetsByLocation extends LogisticsEvent {
  final String location;

  const FilterAssetsByLocation(this.location);

  @override
  List<Object?> get props => [location];
}

class SearchAssets extends LogisticsEvent {
  final String query;

  const SearchAssets(this.query);

  @override
  List<Object?> get props => [query];
}

class ClearFilters extends LogisticsEvent {
  const ClearFilters();
}
