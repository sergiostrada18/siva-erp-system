/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// 📋 BLoC para Gestión de Solicitudes de Combustible - SIVA ERP

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/fuel_request.dart';

part 'fuel_request_event.dart';
part 'fuel_request_state.dart';

/// BLoC principal para manejar solicitudes de combustible
class FuelRequestBloc extends Bloc<FuelRequestEvent, FuelRequestState> {
  FuelRequestBloc() : super(FuelRequestInitial()) {
    on<LoadFuelRequestData>(_onLoadFuelRequestData);
    on<CreateFuelRequest>(_onCreateFuelRequest);
    on<LoadFuelRequests>(_onLoadFuelRequests);
    on<ApproveFuelRequest>(_onApproveFuelRequest);
    on<RejectFuelRequest>(_onRejectFuelRequest);
  }

  /// Cargar datos iniciales para crear solicitud
  Future<void> _onLoadFuelRequestData(
    LoadFuelRequestData event,
    Emitter<FuelRequestState> emit,
  ) async {
    try {
      emit(FuelRequestLoading());
      
      // Simular carga de datos
      await Future.delayed(const Duration(milliseconds: 500));
      
      emit(FuelRequestLoaded());
    } catch (e) {
      emit(FuelRequestError('Error al cargar datos: ${e.toString()}'));
    }
  }

  /// Crear nueva solicitud de combustible
  Future<void> _onCreateFuelRequest(
    CreateFuelRequest event,
    Emitter<FuelRequestState> emit,
  ) async {
    try {
      emit(FuelRequestLoading());
      
      // Simular envío de solicitud
      await Future.delayed(const Duration(seconds: 2));
      
      // TODO: Implementar llamada al repositorio
      // final result = await _fuelRequestRepository.createRequest(event.request);
      
      emit(FuelRequestSuccess('Solicitud creada exitosamente'));
    } catch (e) {
      emit(FuelRequestError('Error al crear solicitud: ${e.toString()}'));
    }
  }

  /// Cargar lista de solicitudes
  Future<void> _onLoadFuelRequests(
    LoadFuelRequests event,
    Emitter<FuelRequestState> emit,
  ) async {
    try {
      emit(FuelRequestLoading());
      
      // Simular carga de solicitudes
      await Future.delayed(const Duration(milliseconds: 800));
      
      // TODO: Implementar llamada al repositorio
      // final requests = await _fuelRequestRepository.getFuelRequests();
      
      final mockRequests = <FuelRequest>[];
      emit(FuelRequestListLoaded(mockRequests));
    } catch (e) {
      emit(FuelRequestError('Error al cargar solicitudes: ${e.toString()}'));
    }
  }

  /// Aprobar solicitud
  Future<void> _onApproveFuelRequest(
    ApproveFuelRequest event,
    Emitter<FuelRequestState> emit,
  ) async {
    try {
      emit(FuelRequestLoading());
      
      // Simular aprobación
      await Future.delayed(const Duration(seconds: 1));
      
      // TODO: Implementar llamada al repositorio
      // await _fuelRequestRepository.approveRequest(event.requestId);
      
      emit(FuelRequestSuccess('Solicitud aprobada exitosamente'));
    } catch (e) {
      emit(FuelRequestError('Error al aprobar solicitud: ${e.toString()}'));
    }
  }

  /// Rechazar solicitud
  Future<void> _onRejectFuelRequest(
    RejectFuelRequest event,
    Emitter<FuelRequestState> emit,
  ) async {
    try {
      emit(FuelRequestLoading());
      
      // Simular rechazo
      await Future.delayed(const Duration(seconds: 1));
      
      // TODO: Implementar llamada al repositorio
      // await _fuelRequestRepository.rejectRequest(event.requestId, event.reason);
      
      emit(FuelRequestSuccess('Solicitud rechazada'));
    } catch (e) {
      emit(FuelRequestError('Error al rechazar solicitud: ${e.toString()}'));
    }
  }
}
