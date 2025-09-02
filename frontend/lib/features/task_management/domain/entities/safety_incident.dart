/// Entidades del dominio HSE (Health, Safety & Environment)
/// Estas entidades representan los conceptos de negocio fundamentales
/// para la gestión de seguridad, salud y medio ambiente

/// Entidad principal para incidentes de seguridad
class SafetyIncident {
  final String id;
  final String title;
  final String description;
  final IncidentSeverity severity;
  final IncidentStatus status;
  final String location;
  final DateTime occurredAt;
  final String reportedBy;
  final int injuredPersons;
  final List<String> witnesses;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? investigatedBy;
  final DateTime? investigationDate;
  final List<String> correctiveActions;
  final String? rootCause;

  const SafetyIncident({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.status,
    required this.location,
    required this.occurredAt,
    required this.reportedBy,
    required this.injuredPersons,
    required this.witnesses,
    required this.createdAt,
    required this.updatedAt,
    this.investigatedBy,
    this.investigationDate,
    this.correctiveActions = const [],
    this.rootCause,
  });

  SafetyIncident copyWith({
    String? id,
    String? title,
    String? description,
    IncidentSeverity? severity,
    IncidentStatus? status,
    String? location,
    DateTime? occurredAt,
    String? reportedBy,
    int? injuredPersons,
    List<String>? witnesses,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? investigatedBy,
    DateTime? investigationDate,
    List<String>? correctiveActions,
    String? rootCause,
  }) {
    return SafetyIncident(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      severity: severity ?? this.severity,
      status: status ?? this.status,
      location: location ?? this.location,
      occurredAt: occurredAt ?? this.occurredAt,
      reportedBy: reportedBy ?? this.reportedBy,
      injuredPersons: injuredPersons ?? this.injuredPersons,
      witnesses: witnesses ?? this.witnesses,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      investigatedBy: investigatedBy ?? this.investigatedBy,
      investigationDate: investigationDate ?? this.investigationDate,
      correctiveActions: correctiveActions ?? this.correctiveActions,
      rootCause: rootCause ?? this.rootCause,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SafetyIncident && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'SafetyIncident(id: $id, title: $title, severity: $severity, status: $status)';
  }
}

/// Severidad del incidente de seguridad
enum IncidentSeverity {
  low,
  medium,
  high,
  critical;

  String get displayName {
    switch (this) {
      case IncidentSeverity.low:
        return 'Baja';
      case IncidentSeverity.medium:
        return 'Media';
      case IncidentSeverity.high:
        return 'Alta';
      case IncidentSeverity.critical:
        return 'Crítica';
    }
  }

  int get priority {
    switch (this) {
      case IncidentSeverity.low:
        return 1;
      case IncidentSeverity.medium:
        return 2;
      case IncidentSeverity.high:
        return 3;
      case IncidentSeverity.critical:
        return 4;
    }
  }
}

/// Estado del incidente de seguridad
enum IncidentStatus {
  open,
  investigating,
  closed;

  String get displayName {
    switch (this) {
      case IncidentStatus.open:
        return 'Abierto';
      case IncidentStatus.investigating:
        return 'En Investigación';
      case IncidentStatus.closed:
        return 'Cerrado';
    }
  }
}

/// Entidad para equipo de protección personal (EPP)
class PPEAssignment {
  final String id;
  final String employeeId;
  final String employeeName;
  final String equipmentType;
  final String equipmentBrand;
  final String? serialNumber;
  final DateTime issuedDate;
  final DateTime? expiryDate;
  final PPEStatus status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const PPEAssignment({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.equipmentType,
    required this.equipmentBrand,
    this.serialNumber,
    required this.issuedDate,
    this.expiryDate,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isExpired {
    if (expiryDate == null) return false;
    return expiryDate!.isBefore(DateTime.now());
  }

  bool get isExpiringSoon {
    if (expiryDate == null) return false;
    final now = DateTime.now();
    final warningDate = now.add(const Duration(days: 30));
    return expiryDate!.isAfter(now) && expiryDate!.isBefore(warningDate);
  }

  PPEAssignment copyWith({
    String? id,
    String? employeeId,
    String? employeeName,
    String? equipmentType,
    String? equipmentBrand,
    String? serialNumber,
    DateTime? issuedDate,
    DateTime? expiryDate,
    PPEStatus? status,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PPEAssignment(
      id: id ?? this.id,
      employeeId: employeeId ?? this.employeeId,
      employeeName: employeeName ?? this.employeeName,
      equipmentType: equipmentType ?? this.equipmentType,
      equipmentBrand: equipmentBrand ?? this.equipmentBrand,
      serialNumber: serialNumber ?? this.serialNumber,
      issuedDate: issuedDate ?? this.issuedDate,
      expiryDate: expiryDate ?? this.expiryDate,
      status: status ?? this.status,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PPEAssignment && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'PPEAssignment(id: $id, employee: $employeeName, equipment: $equipmentType, status: $status)';
  }
}

/// Estado del EPP
enum PPEStatus {
  active,
  expired,
  damaged,
  returned;

  String get displayName {
    switch (this) {
      case PPEStatus.active:
        return 'Activo';
      case PPEStatus.expired:
        return 'Vencido';
      case PPEStatus.damaged:
        return 'Dañado';
      case PPEStatus.returned:
        return 'Devuelto';
    }
  }
}

/// Entidad para capacitaciones de seguridad
class SafetyTraining {
  final String id;
  final String title;
  final String description;
  final TrainingType type;
  final Duration duration;
  final DateTime scheduledDate;
  final String instructor;
  final List<String> attendeeIds;
  final TrainingStatus status;
  final int maxAttendees;
  final String location;
  final List<String> requiredCertifications;
  final DateTime createdAt;
  final DateTime updatedAt;

  const SafetyTraining({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.duration,
    required this.scheduledDate,
    required this.instructor,
    required this.attendeeIds,
    required this.status,
    required this.maxAttendees,
    required this.location,
    required this.requiredCertifications,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get hasAvailableSlots => attendeeIds.length < maxAttendees;
  int get availableSlots => maxAttendees - attendeeIds.length;

  SafetyTraining copyWith({
    String? id,
    String? title,
    String? description,
    TrainingType? type,
    Duration? duration,
    DateTime? scheduledDate,
    String? instructor,
    List<String>? attendeeIds,
    TrainingStatus? status,
    int? maxAttendees,
    String? location,
    List<String>? requiredCertifications,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SafetyTraining(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      type: type ?? this.type,
      duration: duration ?? this.duration,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      instructor: instructor ?? this.instructor,
      attendeeIds: attendeeIds ?? this.attendeeIds,
      status: status ?? this.status,
      maxAttendees: maxAttendees ?? this.maxAttendees,
      location: location ?? this.location,
      requiredCertifications: requiredCertifications ?? this.requiredCertifications,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SafetyTraining && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Tipo de capacitación
enum TrainingType {
  safety,
  firstAid,
  fireEvacuation,
  hazmat,
  workingAtHeight;

  String get displayName {
    switch (this) {
      case TrainingType.safety:
        return 'Seguridad General';
      case TrainingType.firstAid:
        return 'Primeros Auxilios';
      case TrainingType.fireEvacuation:
        return 'Evacuación por Incendio';
      case TrainingType.hazmat:
        return 'Materiales Peligrosos';
      case TrainingType.workingAtHeight:
        return 'Trabajo en Altura';
    }
  }
}

/// Estado de la capacitación
enum TrainingStatus {
  scheduled,
  inProgress,
  completed,
  cancelled;

  String get displayName {
    switch (this) {
      case TrainingStatus.scheduled:
        return 'Programada';
      case TrainingStatus.inProgress:
        return 'En Progreso';
      case TrainingStatus.completed:
        return 'Completada';
      case TrainingStatus.cancelled:
        return 'Cancelada';
    }
  }
}
