// 🎫 IT Management Module - IT Ticket Repository Interface
// Contrato del repositorio para gestión de tickets

import 'package:dartz/dartz.dart';
import '../entities/it_ticket.dart';
import '../../core/failure.dart';

/// Contrato del repositorio de tickets IT
abstract class ITTicketRepository {
  /// Obtener todos los tickets
  Future<Either<ITFailure, List<ITTicket>>> getAllTickets();

  /// Obtener ticket por ID
  Future<Either<ITFailure, ITTicket?>> getTicketById(String id);

  /// Obtener ticket por número
  Future<Either<ITFailure, ITTicket?>> getTicketByNumber(String ticketNumber);

  /// Obtener tickets por estado
  Future<Either<ITFailure, List<ITTicket>>> getTicketsByStatus(TicketStatus status);

  /// Obtener tickets por prioridad
  Future<Either<ITFailure, List<ITTicket>>> getTicketsByPriority(TicketPriority priority);

  /// Obtener tickets por tipo
  Future<Either<ITFailure, List<ITTicket>>> getTicketsByType(TicketType type);

  /// Obtener tickets por categoría
  Future<Either<ITFailure, List<ITTicket>>> getTicketsByCategory(IncidentCategory category);

  /// Obtener tickets reportados por un usuario
  Future<Either<ITFailure, List<ITTicket>>> getTicketsByReporter(String reporterId);

  /// Obtener tickets asignados a un técnico
  Future<Either<ITFailure, List<ITTicket>>> getTicketsByTechnician(String technicianId);

  /// Obtener tickets relacionados a un activo
  Future<Either<ITFailure, List<ITTicket>>> getTicketsByAsset(String assetId);

  /// Crear nuevo ticket
  Future<Either<ITFailure, ITTicket>> createTicket(ITTicket ticket);

  /// Actualizar ticket existente
  Future<Either<ITFailure, ITTicket>> updateTicket(String id, ITTicket ticket);

  /// Eliminar ticket
  Future<Either<ITFailure, void>> deleteTicket(String id);

  /// Asignar ticket a técnico
  Future<Either<ITFailure, ITTicket>> assignTicketToTechnician(
    String ticketId,
    String technicianId,
    String technicianName,
  );

  /// Cambiar estado del ticket
  Future<Either<ITFailure, ITTicket>> changeTicketStatus(
    String ticketId,
    TicketStatus newStatus,
    String? reason,
  );

  /// Cambiar prioridad del ticket
  Future<Either<ITFailure, ITTicket>> changeTicketPriority(
    String ticketId,
    TicketPriority newPriority,
    String reason,
  );

  /// Escalar ticket
  Future<Either<ITFailure, ITTicket>> escalateTicket(
    String ticketId,
    String escalatedTo,
    String reason,
  );

  /// Resolver ticket
  Future<Either<ITFailure, ITTicket>> resolveTicket(
    String ticketId,
    String resolution,
    String? rootCause,
    List<String> actionsTaken,
  );

  /// Cerrar ticket
  Future<Either<ITFailure, ITTicket>> closeTicket(
    String ticketId,
    String closureNotes,
  );

  /// Reabrir ticket
  Future<Either<ITFailure, ITTicket>> reopenTicket(
    String ticketId,
    String reason,
  );

  /// Agregar comentario al ticket
  Future<Either<ITFailure, ITTicket>> addComment(
    String ticketId,
    TicketComment comment,
  );

  /// Agregar archivo adjunto al ticket
  Future<Either<ITFailure, ITTicket>> addAttachment(
    String ticketId,
    TicketAttachment attachment,
  );

  /// Obtener tickets vencidos
  Future<Either<ITFailure, List<ITTicket>>> getOverdueTickets();

  /// Obtener tickets próximos a vencer
  Future<Either<ITFailure, List<ITTicket>>> getTicketsDueSoon(int hoursFromNow);

  /// Obtener tickets sin primera respuesta
  Future<Either<ITFailure, List<ITTicket>>> getTicketsNeedingFirstResponse();

  /// Obtener tickets sin asignar
  Future<Either<ITFailure, List<ITTicket>>> getUnassignedTickets();

  /// Buscar tickets por texto
  Future<Either<ITFailure, List<ITTicket>>> searchTickets(String query);

  /// Obtener estadísticas de tickets
  Future<Either<ITFailure, Map<String, dynamic>>> getTicketStatistics(
    DateTime startDate,
    DateTime endDate,
  );

  /// Obtener métricas SLA
  Future<Either<ITFailure, Map<String, dynamic>>> getSLAMetrics(
    DateTime startDate,
    DateTime endDate,
  );

  /// Obtener métricas de rendimiento por técnico
  Future<Either<ITFailure, Map<String, dynamic>>> getTechnicianTicketMetrics(
    String technicianId,
    DateTime startDate,
    DateTime endDate,
  );

  /// Obtener tickets por rango de fechas
  Future<Either<ITFailure, List<ITTicket>>> getTicketsByDateRange(
    DateTime startDate,
    DateTime endDate,
  );

  /// Exportar tickets a archivo
  Future<Either<ITFailure, String>> exportTicketsToFile(
    List<String> ticketIds,
    String format, // 'excel', 'csv', 'pdf'
  );

  /// Generar reporte de ticket
  Future<Either<ITFailure, String>> generateTicketReport(
    String ticketId,
    String format, // 'pdf', 'word'
  );

  /// Obtener dashboard de tickets para técnico
  Future<Either<ITFailure, Map<String, dynamic>>> getTechnicianDashboard(
    String technicianId,
  );

  /// Obtener tendencias de tickets
  Future<Either<ITFailure, Map<String, dynamic>>> getTicketTrends(
    DateTime startDate,
    DateTime endDate,
  );

  /// Relacionar ticket con artículo de base de conocimiento
  Future<Either<ITFailure, ITTicket>> linkToKnowledgeBase(
    String ticketId,
    String knowledgeBaseArticleId,
  );
}
