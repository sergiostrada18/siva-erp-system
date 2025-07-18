/// Eventos del BLoC de resguardos
library;

import 'package:equatable/equatable.dart';
import '../../domain/entities/custody.dart';

abstract class CustodyEvent extends Equatable {
  const CustodyEvent();

  @override
  List<Object?> get props => [];
}

/// Cargar lista de resguardos
class LoadCustodies extends CustodyEvent {
  final int skip;
  final int limit;
  final String? employeeId;
  final CustodyStatus? status;
  final bool forceRefresh;

  const LoadCustodies({
    this.skip = 0,
    this.limit = 100,
    this.employeeId,
    this.status,
    this.forceRefresh = false,
  });

  @override
  List<Object?> get props => [skip, limit, employeeId, status, forceRefresh];
}

/// Buscar resguardos
class SearchCustodies extends CustodyEvent {
  final String query;

  const SearchCustodies(this.query);

  @override
  List<Object?> get props => [query];
}

/// Filtrar resguardos por estado
class FilterCustodiesByStatus extends CustodyEvent {
  final CustodyStatus? status;

  const FilterCustodiesByStatus(this.status);

  @override
  List<Object?> get props => [status];
}

/// Filtrar resguardos por empleado
class FilterCustodiesByEmployee extends CustodyEvent {
  final String? employeeId;

  const FilterCustodiesByEmployee(this.employeeId);

  @override
  List<Object?> get props => [employeeId];
}

/// Crear nuevo resguardo
class CreateCustody extends CustodyEvent {
  final CreateCustodyRequest request;

  const CreateCustody(this.request);

  @override
  List<Object?> get props => [request];
}

/// Devolver resguardo completamente
class ReturnCustody extends CustodyEvent {
  final String custodyId;
  final String? returnCondition;
  final String? returnNotes;

  const ReturnCustody({
    required this.custodyId,
    this.returnCondition,
    this.returnNotes,
  });

  @override
  List<Object?> get props => [custodyId, returnCondition, returnNotes];
}

/// Devolver activos parcialmente
class PartialReturnCustody extends CustodyEvent {
  final String custodyId;
  final List<String> returnedAssetIds;
  final String? notes;

  const PartialReturnCustody({
    required this.custodyId,
    required this.returnedAssetIds,
    this.notes,
  });

  @override
  List<Object?> get props => [custodyId, returnedAssetIds, notes];
}

/// Devolver activos específicos de un resguardo
class ReturnAssets extends CustodyEvent {
  final String custodyId;
  final List<String> assetCodes;
  final Map<String, String>? returnConditions;
  final String? returnNotes;

  const ReturnAssets(
    this.custodyId,
    this.assetCodes, {
    this.returnConditions,
    this.returnNotes,
  });

  @override
  List<Object?> get props => [custodyId, assetCodes, returnConditions, returnNotes];
}

/// Obtener resguardos de un empleado específico
class LoadEmployeeCustodies extends CustodyEvent {
  final String employeeId;
  final bool includeHistory;

  const LoadEmployeeCustodies({
    required this.employeeId,
    this.includeHistory = false,
  });

  @override
  List<Object?> get props => [employeeId, includeHistory];
}

/// Limpiar estado
class ClearCustodyState extends CustodyEvent {}

/// Actualizar un resguardo específico
class UpdateCustody extends CustodyEvent {
  final Custody custody;

  const UpdateCustody(this.custody);

  @override
  List<Object?> get props => [custody];
}
