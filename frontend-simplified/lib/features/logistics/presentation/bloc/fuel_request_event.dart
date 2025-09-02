part of 'fuel_request_bloc.dart';

/// Eventos base para el FuelRequestBloc
abstract class FuelRequestEvent extends Equatable {
  const FuelRequestEvent();

  @override
  List<Object?> get props => [];
}

/// Cargar datos iniciales
class LoadFuelRequestData extends FuelRequestEvent {
  const LoadFuelRequestData();
}

/// Crear nueva solicitud de combustible
class CreateFuelRequest extends FuelRequestEvent {
  final FuelRequest request;

  const CreateFuelRequest(this.request);

  @override
  List<Object?> get props => [request];
}

/// Cargar lista de solicitudes
class LoadFuelRequests extends FuelRequestEvent {
  const LoadFuelRequests();
}

/// Aprobar solicitud
class ApproveFuelRequest extends FuelRequestEvent {
  final String requestId;
  final String approvedBy;

  const ApproveFuelRequest({
    required this.requestId,
    required this.approvedBy,
  });

  @override
  List<Object?> get props => [requestId, approvedBy];
}

/// Rechazar solicitud
class RejectFuelRequest extends FuelRequestEvent {
  final String requestId;
  final String reason;
  final String rejectedBy;

  const RejectFuelRequest({
    required this.requestId,
    required this.reason,
    required this.rejectedBy,
  });

  @override
  List<Object?> get props => [requestId, reason, rejectedBy];
}
