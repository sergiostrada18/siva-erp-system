// 🎫 IT Management Module - IT Ticket Domain Entity
// Entidad para tickets de incidencias y requerimientos

import 'package:equatable/equatable.dart';

/// Tipos de ticket
enum TicketType {
  incident,
  request,
  problem,
  change,
  maintenance,
  consultation,
  installation,
  configuration
}

/// Prioridades del ticket
enum TicketPriority {
  low,
  medium,
  high,
  critical,
  urgent
}

/// Estados del ticket
enum TicketStatus {
  open,
  assigned,
  inProgress,
  pendingUser,
  pendingTechnician,
  resolved,
  closed,
  cancelled,
  escalated
}

/// Categorías de incidencias
enum IncidentCategory {
  hardware,
  software,
  network,
  email,
  phone,
  printer,
  security,
  access,
  data,
  backup,
  performance,
  other
}

/// Severidad del impacto
enum ImpactSeverity {
  minimal,
  low,
  medium,
  high,
  critical
}

/// Entidad principal del ticket IT
class ITTicket extends Equatable {
  final String id;
  final String ticketNumber;
  final String title;
  final String description;
  final TicketType type;
  final TicketPriority priority;
  final TicketStatus status;
  final IncidentCategory category;
  final ImpactSeverity impact;
  final String reportedById;
  final String reportedByName;
  final String reportedByEmail;
  final String? assignedToTechnicianId;
  final String? assignedToTechnicianName;
  final String? relatedAssetId;
  final String? relatedAssetName;
  final String? location;
  final List<TicketComment> comments;
  final List<TicketAttachment> attachments;
  final List<String> relatedTicketIds;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? assignedAt;
  final DateTime? firstResponseAt;
  final DateTime? resolvedAt;
  final DateTime? closedAt;
  final DateTime? dueDate;
  final String? resolution;
  final String? rootCause;
  final List<String> actionsTaken;
  final Map<String, dynamic> customFields;
  final double? estimatedHours;
  final double? actualHours;
  final bool isEscalated;
  final String? escalatedTo;
  final DateTime? escalatedAt;
  final String? knowledgeBaseArticleId;

  const ITTicket({
    required this.id,
    required this.ticketNumber,
    required this.title,
    required this.description,
    required this.type,
    required this.priority,
    required this.status,
    required this.category,
    required this.impact,
    required this.reportedById,
    required this.reportedByName,
    required this.reportedByEmail,
    this.assignedToTechnicianId,
    this.assignedToTechnicianName,
    this.relatedAssetId,
    this.relatedAssetName,
    this.location,
    this.comments = const [],
    this.attachments = const [],
    this.relatedTicketIds = const [],
    required this.createdAt,
    required this.updatedAt,
    this.assignedAt,
    this.firstResponseAt,
    this.resolvedAt,
    this.closedAt,
    this.dueDate,
    this.resolution,
    this.rootCause,
    this.actionsTaken = const [],
    this.customFields = const {},
    this.estimatedHours,
    this.actualHours,
    this.isEscalated = false,
    this.escalatedTo,
    this.escalatedAt,
    this.knowledgeBaseArticleId,
  });

  /// Factory para crear un ticket de incidencia
  factory ITTicket.incident({
    required String id,
    required String title,
    required String description,
    required IncidentCategory category,
    required ImpactSeverity impact,
    required String reportedById,
    required String reportedByName,
    required String reportedByEmail,
    String? relatedAssetId,
    String? relatedAssetName,
    String? location,
    TicketPriority priority = TicketPriority.medium,
  }) {
    final now = DateTime.now();
    return ITTicket(
      id: id,
      ticketNumber: 'INC-${now.millisecondsSinceEpoch}',
      title: title,
      description: description,
      type: TicketType.incident,
      priority: priority,
      status: TicketStatus.open,
      category: category,
      impact: impact,
      reportedById: reportedById,
      reportedByName: reportedByName,
      reportedByEmail: reportedByEmail,
      relatedAssetId: relatedAssetId,
      relatedAssetName: relatedAssetName,
      location: location,
      createdAt: now,
      updatedAt: now,
      dueDate: _calculateDueDate(priority, impact),
    );
  }

  /// Factory para crear un ticket de requerimiento
  factory ITTicket.request({
    required String id,
    required String title,
    required String description,
    required IncidentCategory category,
    required String reportedById,
    required String reportedByName,
    required String reportedByEmail,
    String? location,
    TicketPriority priority = TicketPriority.low,
    double? estimatedHours,
  }) {
    final now = DateTime.now();
    return ITTicket(
      id: id,
      ticketNumber: 'REQ-${now.millisecondsSinceEpoch}',
      title: title,
      description: description,
      type: TicketType.request,
      priority: priority,
      status: TicketStatus.open,
      category: category,
      impact: ImpactSeverity.low,
      reportedById: reportedById,
      reportedByName: reportedByName,
      reportedByEmail: reportedByEmail,
      location: location,
      estimatedHours: estimatedHours,
      createdAt: now,
      updatedAt: now,
      dueDate: _calculateDueDate(priority, ImpactSeverity.low),
    );
  }

  /// Calcular fecha de vencimiento basada en prioridad e impacto
  static DateTime _calculateDueDate(TicketPriority priority, ImpactSeverity impact) {
    final now = DateTime.now();
    int hoursToAdd = 72; // Por defecto 3 días

    // Ajustar basado en prioridad
    switch (priority) {
      case TicketPriority.critical:
      case TicketPriority.urgent:
        hoursToAdd = 4; // 4 horas
        break;
      case TicketPriority.high:
        hoursToAdd = 24; // 1 día
        break;
      case TicketPriority.medium:
        hoursToAdd = 48; // 2 días
        break;
      case TicketPriority.low:
        hoursToAdd = 120; // 5 días
        break;
    }

    // Ajustar basado en impacto
    if (impact == ImpactSeverity.critical) {
      hoursToAdd = (hoursToAdd * 0.5).round(); // Reducir a la mitad
    } else if (impact == ImpactSeverity.high) {
      hoursToAdd = (hoursToAdd * 0.75).round(); // Reducir 25%
    }

    return now.add(Duration(hours: hoursToAdd));
  }

  /// Copia con modificaciones
  ITTicket copyWith({
    String? id,
    String? ticketNumber,
    String? title,
    String? description,
    TicketType? type,
    TicketPriority? priority,
    TicketStatus? status,
    IncidentCategory? category,
    ImpactSeverity? impact,
    String? reportedById,
    String? reportedByName,
    String? reportedByEmail,
    String? assignedToTechnicianId,
    String? assignedToTechnicianName,
    String? relatedAssetId,
    String? relatedAssetName,
    String? location,
    List<TicketComment>? comments,
    List<TicketAttachment>? attachments,
    List<String>? relatedTicketIds,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? assignedAt,
    DateTime? firstResponseAt,
    DateTime? resolvedAt,
    DateTime? closedAt,
    DateTime? dueDate,
    String? resolution,
    String? rootCause,
    List<String>? actionsTaken,
    Map<String, dynamic>? customFields,
    double? estimatedHours,
    double? actualHours,
    bool? isEscalated,
    String? escalatedTo,
    DateTime? escalatedAt,
    String? knowledgeBaseArticleId,
  }) {
    return ITTicket(
      id: id ?? this.id,
      ticketNumber: ticketNumber ?? this.ticketNumber,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      status: status ?? this.status,
      category: category ?? this.category,
      impact: impact ?? this.impact,
      reportedById: reportedById ?? this.reportedById,
      reportedByName: reportedByName ?? this.reportedByName,
      reportedByEmail: reportedByEmail ?? this.reportedByEmail,
      assignedToTechnicianId: assignedToTechnicianId ?? this.assignedToTechnicianId,
      assignedToTechnicianName: assignedToTechnicianName ?? this.assignedToTechnicianName,
      relatedAssetId: relatedAssetId ?? this.relatedAssetId,
      relatedAssetName: relatedAssetName ?? this.relatedAssetName,
      location: location ?? this.location,
      comments: comments ?? this.comments,
      attachments: attachments ?? this.attachments,
      relatedTicketIds: relatedTicketIds ?? this.relatedTicketIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      assignedAt: assignedAt ?? this.assignedAt,
      firstResponseAt: firstResponseAt ?? this.firstResponseAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      closedAt: closedAt ?? this.closedAt,
      dueDate: dueDate ?? this.dueDate,
      resolution: resolution ?? this.resolution,
      rootCause: rootCause ?? this.rootCause,
      actionsTaken: actionsTaken ?? this.actionsTaken,
      customFields: customFields ?? this.customFields,
      estimatedHours: estimatedHours ?? this.estimatedHours,
      actualHours: actualHours ?? this.actualHours,
      isEscalated: isEscalated ?? this.isEscalated,
      escalatedTo: escalatedTo ?? this.escalatedTo,
      escalatedAt: escalatedAt ?? this.escalatedAt,
      knowledgeBaseArticleId: knowledgeBaseArticleId ?? this.knowledgeBaseArticleId,
    );
  }

  /// Verificar si el ticket está vencido
  bool get isOverdue => 
      dueDate != null && 
      DateTime.now().isAfter(dueDate!) && 
      status != TicketStatus.resolved && 
      status != TicketStatus.closed;

  /// Verificar si el ticket está próximo a vencer (dentro de 4 horas)
  bool get isDueSoon => 
      dueDate != null && 
      DateTime.now().add(const Duration(hours: 4)).isAfter(dueDate!) &&
      !isOverdue &&
      status != TicketStatus.resolved && 
      status != TicketStatus.closed;

  /// Obtener tiempo transcurrido desde la creación
  Duration get ageInDuration => DateTime.now().difference(createdAt);

  /// Obtener tiempo de resolución
  Duration? get resolutionTime => 
      resolvedAt?.difference(createdAt);

  /// Obtener tiempo de primera respuesta
  Duration? get firstResponseTime => 
      firstResponseAt?.difference(createdAt);

  /// Verificar si requiere primera respuesta
  bool get needsFirstResponse => 
      firstResponseAt == null && 
      status != TicketStatus.closed &&
      status != TicketStatus.resolved;

  /// Obtener SLA restante en horas
  double? get slaRemainingHours {
    if (dueDate == null) return null;
    final remaining = dueDate!.difference(DateTime.now());
    return remaining.inMinutes / 60.0;
  }

  /// Verificar si el ticket es crítico
  bool get isCritical => 
      priority == TicketPriority.critical || 
      priority == TicketPriority.urgent ||
      impact == ImpactSeverity.critical;

  @override
  List<Object?> get props => [
        id,
        ticketNumber,
        title,
        description,
        type,
        priority,
        status,
        category,
        impact,
        reportedById,
        reportedByName,
        reportedByEmail,
        assignedToTechnicianId,
        assignedToTechnicianName,
        relatedAssetId,
        relatedAssetName,
        location,
        comments,
        attachments,
        relatedTicketIds,
        createdAt,
        updatedAt,
        assignedAt,
        firstResponseAt,
        resolvedAt,
        closedAt,
        dueDate,
        resolution,
        rootCause,
        actionsTaken,
        customFields,
        estimatedHours,
        actualHours,
        isEscalated,
        escalatedTo,
        escalatedAt,
        knowledgeBaseArticleId,
      ];

  @override
  String toString() {
    return 'ITTicket(ticketNumber: $ticketNumber, title: $title, status: $status, priority: $priority)';
  }
}

/// Comentario en un ticket
class TicketComment extends Equatable {
  final String id;
  final String authorId;
  final String authorName;
  final String content;
  final bool isInternal;
  final bool isSystemGenerated;
  final DateTime createdAt;
  final List<String> attachmentUrls;

  const TicketComment({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.content,
    this.isInternal = false,
    this.isSystemGenerated = false,
    required this.createdAt,
    this.attachmentUrls = const [],
  });

  @override
  List<Object?> get props => [
        id,
        authorId,
        authorName,
        content,
        isInternal,
        isSystemGenerated,
        createdAt,
        attachmentUrls,
      ];
}

/// Archivo adjunto a un ticket
class TicketAttachment extends Equatable {
  final String id;
  final String fileName;
  final String fileUrl;
  final String fileType;
  final int fileSize;
  final String uploadedById;
  final String uploadedByName;
  final DateTime uploadedAt;

  const TicketAttachment({
    required this.id,
    required this.fileName,
    required this.fileUrl,
    required this.fileType,
    required this.fileSize,
    required this.uploadedById,
    required this.uploadedByName,
    required this.uploadedAt,
  });

  @override
  List<Object?> get props => [
        id,
        fileName,
        fileUrl,
        fileType,
        fileSize,
        uploadedById,
        uploadedByName,
        uploadedAt,
      ];
}
