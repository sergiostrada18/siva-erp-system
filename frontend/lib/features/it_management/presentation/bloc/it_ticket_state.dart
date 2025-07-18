import 'package:equatable/equatable.dart';
import '../../domain/entities/it_ticket.dart';

/// Estados del ITTicketBloc
abstract class ITTicketState extends Equatable {
  const ITTicketState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class ITTicketInitial extends ITTicketState {
  const ITTicketInitial();
}

/// Estados de carga
class ITTicketLoading extends ITTicketState {
  const ITTicketLoading();
}

class ITTicketRefreshing extends ITTicketState {
  final List<ITTicket> currentTickets;

  const ITTicketRefreshing(this.currentTickets);

  @override
  List<Object> get props => [currentTickets];
}

/// Estados de éxito
class ITTicketLoaded extends ITTicketState {
  final List<ITTicket> tickets;
  final bool hasMoreData;
  final int currentPage;
  final int totalCount;

  const ITTicketLoaded({
    required this.tickets,
    this.hasMoreData = false,
    this.currentPage = 1,
    this.totalCount = 0,
  });

  @override
  List<Object> get props => [tickets, hasMoreData, currentPage, totalCount];

  ITTicketLoaded copyWith({
    List<ITTicket>? tickets,
    bool? hasMoreData,
    int? currentPage,
    int? totalCount,
  }) {
    return ITTicketLoaded(
      tickets: tickets ?? this.tickets,
      hasMoreData: hasMoreData ?? this.hasMoreData,
      currentPage: currentPage ?? this.currentPage,
      totalCount: totalCount ?? this.totalCount,
    );
  }
}

class ITTicketDetailLoaded extends ITTicketState {
  final ITTicket ticket;

  const ITTicketDetailLoaded(this.ticket);

  @override
  List<Object> get props => [ticket];
}

/// Estados de operaciones exitosas
class ITTicketCreated extends ITTicketState {
  final ITTicket ticket;
  final String message;

  const ITTicketCreated({
    required this.ticket,
    this.message = 'Ticket creado exitosamente',
  });

  @override
  List<Object> get props => [ticket, message];
}

class ITTicketUpdated extends ITTicketState {
  final ITTicket ticket;
  final String message;

  const ITTicketUpdated({
    required this.ticket,
    this.message = 'Ticket actualizado exitosamente',
  });

  @override
  List<Object> get props => [ticket, message];
}

class ITTicketDeleted extends ITTicketState {
  final String ticketId;
  final String message;

  const ITTicketDeleted({
    required this.ticketId,
    this.message = 'Ticket eliminado exitosamente',
  });

  @override
  List<Object> get props => [ticketId, message];
}

class ITTicketAssigned extends ITTicketState {
  final ITTicket ticket;
  final String message;

  const ITTicketAssigned({
    required this.ticket,
    this.message = 'Ticket asignado exitosamente',
  });

  @override
  List<Object> get props => [ticket, message];
}

class ITTicketStatusUpdated extends ITTicketState {
  final ITTicket ticket;
  final String message;

  const ITTicketStatusUpdated({
    required this.ticket,
    this.message = 'Estado del ticket actualizado',
  });

  @override
  List<Object> get props => [ticket, message];
}

class ITTicketPriorityUpdated extends ITTicketState {
  final ITTicket ticket;
  final String message;

  const ITTicketPriorityUpdated({
    required this.ticket,
    this.message = 'Prioridad del ticket actualizada',
  });

  @override
  List<Object> get props => [ticket, message];
}

class ITTicketCommentAdded extends ITTicketState {
  final ITTicket ticket;
  final String message;

  const ITTicketCommentAdded({
    required this.ticket,
    this.message = 'Comentario agregado exitosamente',
  });

  @override
  List<Object> get props => [ticket, message];
}

class ITTicketAttachmentAdded extends ITTicketState {
  final ITTicket ticket;
  final String message;

  const ITTicketAttachmentAdded({
    required this.ticket,
    this.message = 'Archivo adjunto agregado',
  });

  @override
  List<Object> get props => [ticket, message];
}

class ITTicketAttachmentRemoved extends ITTicketState {
  final ITTicket ticket;
  final String message;

  const ITTicketAttachmentRemoved({
    required this.ticket,
    this.message = 'Archivo adjunto eliminado',
  });

  @override
  List<Object> get props => [ticket, message];
}

/// Estados de estadísticas
class ITTicketStatsLoaded extends ITTicketState {
  final Map<String, dynamic> stats;

  const ITTicketStatsLoaded(this.stats);

  @override
  List<Object> get props => [stats];
}

class ITTicketTechnicianStatsLoaded extends ITTicketState {
  final List<ITTicket> tickets;
  final Map<String, dynamic> stats;

  const ITTicketTechnicianStatsLoaded({
    required this.tickets,
    required this.stats,
  });

  @override
  List<Object> get props => [tickets, stats];
}

/// Estados de búsqueda y filtros
class ITTicketSearchResults extends ITTicketState {
  final List<ITTicket> tickets;
  final String query;
  final bool hasMoreData;
  final int currentPage;
  final int totalCount;

  const ITTicketSearchResults({
    required this.tickets,
    required this.query,
    this.hasMoreData = false,
    this.currentPage = 1,
    this.totalCount = 0,
  });

  @override
  List<Object> get props => [tickets, query, hasMoreData, currentPage, totalCount];
}

class ITTicketFilterResults extends ITTicketState {
  final List<ITTicket> tickets;
  final Map<String, dynamic> filters;
  final bool hasMoreData;
  final int currentPage;
  final int totalCount;

  const ITTicketFilterResults({
    required this.tickets,
    required this.filters,
    this.hasMoreData = false,
    this.currentPage = 1,
    this.totalCount = 0,
  });

  @override
  List<Object> get props => [tickets, filters, hasMoreData, currentPage, totalCount];
}

/// Estados de notificaciones
class ITTicketMarkedAsRead extends ITTicketState {
  final String ticketId;
  final String message;

  const ITTicketMarkedAsRead({
    required this.ticketId,
    this.message = 'Ticket marcado como leído',
  });

  @override
  List<Object> get props => [ticketId, message];
}

class ITTicketSubscribed extends ITTicketState {
  final String ticketId;
  final String message;

  const ITTicketSubscribed({
    required this.ticketId,
    this.message = 'Suscrito a actualizaciones del ticket',
  });

  @override
  List<Object> get props => [ticketId, message];
}

class ITTicketUnsubscribed extends ITTicketState {
  final String ticketId;
  final String message;

  const ITTicketUnsubscribed({
    required this.ticketId,
    this.message = 'Desuscrito de actualizaciones del ticket',
  });

  @override
  List<Object> get props => [ticketId, message];
}

/// Estados de error
class ITTicketError extends ITTicketState {
  final String message;
  final String? errorCode;
  final dynamic details;

  const ITTicketError({
    required this.message,
    this.errorCode,
    this.details,
  });

  @override
  List<Object?> get props => [message, errorCode, details];
}

class ITTicketOperationError extends ITTicketState {
  final String message;
  final String operation;
  final String? errorCode;
  final dynamic details;

  const ITTicketOperationError({
    required this.message,
    required this.operation,
    this.errorCode,
    this.details,
  });

  @override
  List<Object?> get props => [message, operation, errorCode, details];
}

class ITTicketNetworkError extends ITTicketState {
  final String message;

  const ITTicketNetworkError({
    this.message = 'Error de conexión. Verifica tu conexión a internet.',
  });

  @override
  List<Object> get props => [message];
}

class ITTicketValidationError extends ITTicketState {
  final Map<String, String> errors;
  final String message;

  const ITTicketValidationError({
    required this.errors,
    this.message = 'Error de validación',
  });

  @override
  List<Object> get props => [errors, message];
}

/// Estados de carga con datos previos (para paginación)
class ITTicketLoadingMore extends ITTicketState {
  final List<ITTicket> currentTickets;

  const ITTicketLoadingMore(this.currentTickets);

  @override
  List<Object> get props => [currentTickets];
}

/// Estado vacío
class ITTicketEmpty extends ITTicketState {
  final String message;

  const ITTicketEmpty({
    this.message = 'No se encontraron tickets',
  });

  @override
  List<Object> get props => [message];
}

/// Estado de operación en progreso
class ITTicketOperationInProgress extends ITTicketState {
  final String operation;
  final String? ticketId;

  const ITTicketOperationInProgress({
    required this.operation,
    this.ticketId,
  });

  @override
  List<Object?> get props => [operation, ticketId];
}
