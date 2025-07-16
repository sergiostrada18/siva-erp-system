// 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
// ⚠️  CRÍTICO: Mapear _id a id, NO usar códigos de entidad para navegación

class ITTicket {
  final String id;
  final String ticketNumber;
  final String title;
  final String description;
  final String ticketType;
  final String category;
  final String priority;
  final String status;
  final String requesterId;
  final String requesterName;
  final String requesterEmail;
  final String? requesterPhone;
  final String requesterDepartment;
  final String? assignedTo;
  final String? assignedTeam;
  final List<String> relatedAssets;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? dueDate;
  final DateTime? resolvedAt;
  final DateTime? closedAt;
  final String? resolution;
  final int? resolutionTimeMinutes;
  final int? customerSatisfaction;
  final int? slaTargetMinutes;
  final DateTime? firstResponseAt;
  final bool escalated;
  final String? escalationReason;
  final List<String> attachments;
  final List<String> tags;
  final Map<String, dynamic> customFields;

  ITTicket({
    required this.id,
    required this.ticketNumber,
    required this.title,
    required this.description,
    required this.ticketType,
    required this.category,
    required this.priority,
    required this.status,
    required this.requesterId,
    required this.requesterName,
    required this.requesterEmail,
    this.requesterPhone,
    required this.requesterDepartment,
    this.assignedTo,
    this.assignedTeam,
    required this.relatedAssets,
    required this.createdAt,
    required this.updatedAt,
    this.dueDate,
    this.resolvedAt,
    this.closedAt,
    this.resolution,
    this.resolutionTimeMinutes,
    this.customerSatisfaction,
    this.slaTargetMinutes,
    this.firstResponseAt,
    required this.escalated,
    this.escalationReason,
    required this.attachments,
    required this.tags,
    required this.customFields,
  });

  factory ITTicket.fromJson(Map<String, dynamic> json) {
    return ITTicket(
      id: json['id'],
      ticketNumber: json['ticket_number'],
      title: json['title'],
      description: json['description'],
      ticketType: json['ticket_type'],
      category: json['category'],
      priority: json['priority'],
      status: json['status'],
      requesterId: json['requester_id'],
      requesterName: json['requester_name'],
      requesterEmail: json['requester_email'],
      requesterPhone: json['requester_phone'],
      requesterDepartment: json['requester_department'],
      assignedTo: json['assigned_to'],
      assignedTeam: json['assigned_team'],
      relatedAssets: List<String>.from(json['related_assets'] ?? []),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date']) : null,
      resolvedAt: json['resolved_at'] != null ? DateTime.parse(json['resolved_at']) : null,
      closedAt: json['closed_at'] != null ? DateTime.parse(json['closed_at']) : null,
      resolution: json['resolution'],
      resolutionTimeMinutes: json['resolution_time_minutes'],
      customerSatisfaction: json['customer_satisfaction'],
      slaTargetMinutes: json['sla_target_minutes'],
      firstResponseAt: json['first_response_at'] != null 
          ? DateTime.parse(json['first_response_at']) 
          : null,
      escalated: json['escalated'] ?? false,
      escalationReason: json['escalation_reason'],
      attachments: List<String>.from(json['attachments'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
      customFields: Map<String, dynamic>.from(json['custom_fields'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ticket_number': ticketNumber,
      'title': title,
      'description': description,
      'ticket_type': ticketType,
      'category': category,
      'priority': priority,
      'status': status,
      'requester_id': requesterId,
      'requester_name': requesterName,
      'requester_email': requesterEmail,
      'requester_phone': requesterPhone,
      'requester_department': requesterDepartment,
      'assigned_to': assignedTo,
      'assigned_team': assignedTeam,
      'related_assets': relatedAssets,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
      'due_date': dueDate?.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
      'closed_at': closedAt?.toIso8601String(),
      'resolution': resolution,
      'resolution_time_minutes': resolutionTimeMinutes,
      'customer_satisfaction': customerSatisfaction,
      'sla_target_minutes': slaTargetMinutes,
      'first_response_at': firstResponseAt?.toIso8601String(),
      'escalated': escalated,
      'escalation_reason': escalationReason,
      'attachments': attachments,
      'tags': tags,
      'custom_fields': customFields,
    };
  }

  String get priorityColor {
    switch (priority.toLowerCase()) {
      case 'critica':
        return '#FF0000'; // Rojo
      case 'alta':
        return '#FF8C00'; // Naranja
      case 'media':
        return '#FFD700'; // Amarillo
      case 'baja':
        return '#32CD32'; // Verde
      default:
        return '#808080'; // Gris
    }
  }

  String get statusColor {
    switch (status.toLowerCase()) {
      case 'nuevo':
        return '#007BFF'; // Azul
      case 'asignado':
        return '#FFC107'; // Amarillo
      case 'en_progreso':
        return '#17A2B8'; // Cyan
      case 'pendiente':
        return '#FD7E14'; // Naranja
      case 'resuelto':
        return '#28A745'; // Verde
      case 'cerrado':
        return '#6C757D'; // Gris
      case 'cancelado':
        return '#DC3545'; // Rojo
      default:
        return '#6C757D'; // Gris
    }
  }
}
