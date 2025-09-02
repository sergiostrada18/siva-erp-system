part of 'fuel_request_bloc.dart';

/// Estados base para el FuelRequestBloc
abstract class FuelRequestState extends Equatable {
  const FuelRequestState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class FuelRequestInitial extends FuelRequestState {
  const FuelRequestInitial();
}

/// Estado de carga
class FuelRequestLoading extends FuelRequestState {
  const FuelRequestLoading();
}

/// Estado de datos cargados
class FuelRequestLoaded extends FuelRequestState {
  const FuelRequestLoaded();
}

/// Estado de lista de solicitudes cargada
class FuelRequestListLoaded extends FuelRequestState {
  final List<FuelRequest> requests;

  const FuelRequestListLoaded(this.requests);

  @override
  List<Object?> get props => [requests];
}

/// Estado de éxito
class FuelRequestSuccess extends FuelRequestState {
  final String message;

  const FuelRequestSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

/// Estado de error
class FuelRequestError extends FuelRequestState {
  final String message;

  const FuelRequestError(this.message);

  @override
  List<Object?> get props => [message];
}
