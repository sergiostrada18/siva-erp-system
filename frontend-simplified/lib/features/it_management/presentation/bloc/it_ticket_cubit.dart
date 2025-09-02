// 🎛️ IT Management Module - IT Ticket Cubit
// Lógica de estado para gestión de tickets IT con Clean Architecture

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/it_ticket.dart';
import '../../domain/repositories/it_ticket_repository.dart';
import '../../core/failure.dart';
import '../../services/analytics_service.dart';
import 'it_ticket_state.dart';

class ITTicketCubit extends Cubit<ITTicketState> {
  final ITTicketRepository _repository;
  final ITAnalyticsService _analyticsService;

  // Estado interno para filtros y búsqueda
  List<ITTicket> _allTickets = [];
  List<ITTicket> _filteredTickets = [];
  String _currentSearchQuery = '';
  Map<String, dynamic> _currentFilters = {};
  Timer? _debounceTimer;

  ITTicketCubit({
    required ITTicketRepository repository,
    required ITAnalyticsService analyticsService,
  }) : _repository = repository,
       _analyticsService = analyticsService,
       super(const ITTicketInitial());

  /// Cargar todos los tickets
  Future<void> loadAllTickets() async {
    emit(const ITTicketLoading());
    
    await _analyticsService.trackEvent(
      ITAnalyticsEvent.moduleAccessed,
      properties: {'action': 'load_all_tickets'},
    );

    final result = await _repository.getAllTickets();
    
    result.fold(
      (failure) => emit(ITTicketError(
        message: _mapFailureToMessage(failure),
      )),
      (tickets) {
        _allTickets = tickets;
        _applyFiltersAndSort();
        emit(ITTicketLoaded(
          tickets: _filteredTickets,
          hasMoreData: false,
          totalCount: _filteredTickets.length,
        ));
      },
    );
  }

  /// Cargar tickets por estado
  Future<void> loadTicketsByStatus(TicketStatus status) async {
    emit(const ITTicketLoading());
    
    final result = await _repository.getTicketsByStatus(status);
    
    result.fold(
      (failure) => emit(ITTicketError(
        message: _mapFailureToMessage(failure),
      )),
      (tickets) {
        _allTickets = tickets;
        _applyFiltersAndSort();
        emit(ITTicketLoaded(
          tickets: _filteredTickets,
          hasMoreData: false,
          totalCount: _filteredTickets.length,
        ));
      },
    );
  }

  /// Crear nuevo ticket
  Future<void> createTicket(ITTicket ticket) async {
    emit(const ITTicketLoading());

    await _analyticsService.trackEvent(
      ITAnalyticsEvent.ticketCreated,
      properties: {
        'type': ticket.type.toString(),
        'priority': ticket.priority.toString(),
        'category': ticket.category.toString(),
      },
    );

    final result = await _repository.createTicket(ticket);

    result.fold(
      (failure) => emit(ITTicketError(
        message: _mapFailureToMessage(failure),
      )),
      (createdTicket) {
        _allTickets.insert(0, createdTicket);
        _applyFiltersAndSort();
        emit(ITTicketCreated(ticket: createdTicket));
        
        // Volver al estado de lista
        emit(ITTicketLoaded(
          tickets: _filteredTickets,
          hasMoreData: false,
          totalCount: _filteredTickets.length,
        ));
      },
    );
  }

  /// Actualizar ticket
  Future<void> updateTicket(String ticketId, ITTicket updatedTicket) async {
    emit(const ITTicketLoading());

    await _analyticsService.trackEvent(
      ITAnalyticsEvent.assetUpdated,
      properties: {
        'ticket_id': ticketId,
        'status': updatedTicket.status.toString(),
      },
    );

    final result = await _repository.updateTicket(ticketId, updatedTicket);

    result.fold(
      (failure) => emit(ITTicketError(
        message: _mapFailureToMessage(failure),
      )),
      (ticket) {
        final index = _allTickets.indexWhere((t) => t.id == ticketId);
        if (index != -1) {
          _allTickets[index] = ticket;
          _applyFiltersAndSort();
        }
        
        emit(ITTicketUpdated(ticket: ticket));
        
        // Volver al estado de lista
        emit(ITTicketLoaded(
          tickets: _filteredTickets,
          hasMoreData: false,
          totalCount: _filteredTickets.length,
        ));
      },
    );
  }

  /// Eliminar ticket
  Future<void> deleteTicket(String ticketId) async {
    emit(const ITTicketLoading());

    await _analyticsService.trackEvent(
      ITAnalyticsEvent.assetDeleted,
      properties: {'ticket_id': ticketId},
    );

    final result = await _repository.deleteTicket(ticketId);

    result.fold(
      (failure) => emit(ITTicketError(
        message: _mapFailureToMessage(failure),
      )),
      (_) {
        _allTickets.removeWhere((ticket) => ticket.id == ticketId);
        _applyFiltersAndSort();
        
        emit(ITTicketDeleted(ticketId: ticketId));
        
        // Volver al estado de lista
        emit(ITTicketLoaded(
          tickets: _filteredTickets,
          hasMoreData: false,
          totalCount: _filteredTickets.length,
        ));
      },
    );
  }

  /// Buscar tickets con debounce
  void searchTickets(String query) {
    _currentSearchQuery = query;
    
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _applyFiltersAndSort();
      emit(ITTicketLoaded(
        tickets: _filteredTickets,
        hasMoreData: false,
        totalCount: _filteredTickets.length,
      ));
    });
  }

  /// Aplicar filtros
  void applyFilters(Map<String, dynamic> filters) {
    _currentFilters = filters;
    _applyFiltersAndSort();
    
    emit(ITTicketLoaded(
      tickets: _filteredTickets,
      hasMoreData: false,
      totalCount: _filteredTickets.length,
    ));
  }

  /// Limpiar filtros
  void clearFilters() {
    _currentFilters.clear();
    _currentSearchQuery = '';
    _applyFiltersAndSort();
    
    emit(ITTicketLoaded(
      tickets: _filteredTickets,
      hasMoreData: false,
      totalCount: _filteredTickets.length,
    ));
  }

  /// Aplicar filtros y ordenamiento interno
  void _applyFiltersAndSort() {
    _filteredTickets = List.from(_allTickets);

    // Aplicar búsqueda
    if (_currentSearchQuery.isNotEmpty) {
      final query = _currentSearchQuery.toLowerCase();
      _filteredTickets = _filteredTickets.where((ticket) {
        return ticket.title.toLowerCase().contains(query) ||
               ticket.description.toLowerCase().contains(query) ||
               ticket.ticketNumber.toLowerCase().contains(query) ||
               ticket.reportedByName.toLowerCase().contains(query);
      }).toList();
    }

    // Aplicar filtros específicos
    if (_currentFilters.isNotEmpty) {
      _filteredTickets = _filteredTickets.where((ticket) {
        bool matches = true;

        if (_currentFilters['status'] != null) {
          matches = matches && ticket.status == _currentFilters['status'];
        }
        if (_currentFilters['priority'] != null) {
          matches = matches && ticket.priority == _currentFilters['priority'];
        }
        if (_currentFilters['type'] != null) {
          matches = matches && ticket.type == _currentFilters['type'];
        }
        if (_currentFilters['category'] != null) {
          matches = matches && ticket.category == _currentFilters['category'];
        }

        return matches;
      }).toList();
    }

    // Ordenar por fecha de creación (más recientes primero)
    _filteredTickets.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// Mapear fallos a mensajes
  String _mapFailureToMessage(ITFailure failure) {
    switch (failure.runtimeType) {
      case NetworkFailure:
        return 'Error de conexión. Verifica tu conexión a internet.';
      case ServerFailure:
        return 'Error del servidor. Inténtalo más tarde.';
      case ValidationFailure:
        return 'Datos inválidos. Verifica la información.';
      case NotFoundFailure:
        return 'Ticket no encontrado.';
      case AuthFailure:
        return 'Error de autenticación. Inicia sesión nuevamente.';
      case ForbiddenFailure:
        return 'No tienes permisos para esta acción.';
      default:
        return 'Error inesperado. Inténtalo más tarde.';
    }
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}
