// 🔧 IT Management Module - Maintenance Domain Entity
// Entidad para mantenimientos de activos IT

import 'package:equatable/equatable.dart';

/// Tipos de mantenimiento
enum MaintenanceType {
  preventive,
  corrective,
  upgrade,
  installation,
  cleaning,
  calibration,
  replacement
}

/// Estados del mantenimiento
enum MaintenanceStatus {
  scheduled,
  inProgress,
  completed,
  cancelled,
  pending
}

/// Prioridad del mantenimiento
enum MaintenancePriority {
  low,
  medium,
  high,
  critical
}

/// Entidad de mantenimiento
class ITMaintenance extends Equatable {
  final String id;
  final String assetId;
  final String assetName;
  final MaintenanceType type;
  final MaintenanceStatus status;
  final MaintenancePriority priority;
  final String title;
  final String description;
  final DateTime scheduledDate;
  final DateTime? completedDate;
  final String? assignedTechnicianId;
  final String? assignedTechnicianName;
  final List<MaintenanceChecklistItem> checklist;
  final List<String> partsUsed;
  final List<String> observationsImages;
  final double? cost;
  final String? notes;
  final bool upsProtectionVerified;
  final bool regulatorProtectionVerified;
  final bool cleaningPerformed;
  final bool cablesAndPeripheralsChecked;
  final bool thermalPasteChanged;
  final Map<String, dynamic> additionalChecks;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String createdBy;
  final String? lastModifiedBy;

  const ITMaintenance({
    required this.id,
    required this.assetId,
    required this.assetName,
    required this.type,
    required this.status,
    required this.priority,
    required this.title,
    required this.description,
    required this.scheduledDate,
    this.completedDate,
    this.assignedTechnicianId,
    this.assignedTechnicianName,
    this.checklist = const [],
    this.partsUsed = const [],
    this.observationsImages = const [],
    this.cost,
    this.notes,
    this.upsProtectionVerified = false,
    this.regulatorProtectionVerified = false,
    this.cleaningPerformed = false,
    this.cablesAndPeripheralsChecked = false,
    this.thermalPasteChanged = false,
    this.additionalChecks = const {},
    required this.createdAt,
    required this.updatedAt,
    required this.createdBy,
    this.lastModifiedBy,
  });

  /// Factory para mantenimiento preventivo
  factory ITMaintenance.preventive({
    required String id,
    required String assetId,
    required String assetName,
    required DateTime scheduledDate,
    required String createdBy,
    String? assignedTechnicianId,
    String? assignedTechnicianName,
    MaintenancePriority priority = MaintenancePriority.medium,
  }) {
    return ITMaintenance(
      id: id,
      assetId: assetId,
      assetName: assetName,
      type: MaintenanceType.preventive,
      status: MaintenanceStatus.scheduled,
      priority: priority,
      title: 'Mantenimiento Preventivo - $assetName',
      description: 'Mantenimiento preventivo programado para el activo $assetName',
      scheduledDate: scheduledDate,
      assignedTechnicianId: assignedTechnicianId,
      assignedTechnicianName: assignedTechnicianName,
      checklist: _getDefaultPreventiveChecklist(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      createdBy: createdBy,
    );
  }

  /// Factory para mantenimiento correctivo
  factory ITMaintenance.corrective({
    required String id,
    required String assetId,
    required String assetName,
    required String issueDescription,
    required DateTime scheduledDate,
    required String createdBy,
    String? assignedTechnicianId,
    String? assignedTechnicianName,
    MaintenancePriority priority = MaintenancePriority.high,
  }) {
    return ITMaintenance(
      id: id,
      assetId: assetId,
      assetName: assetName,
      type: MaintenanceType.corrective,
      status: MaintenanceStatus.scheduled,
      priority: priority,
      title: 'Mantenimiento Correctivo - $assetName',
      description: issueDescription,
      scheduledDate: scheduledDate,
      assignedTechnicianId: assignedTechnicianId,
      assignedTechnicianName: assignedTechnicianName,
      checklist: _getDefaultCorrectiveChecklist(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      createdBy: createdBy,
    );
  }

  /// Checklist por defecto para mantenimiento preventivo
  static List<MaintenanceChecklistItem> _getDefaultPreventiveChecklist() {
    return [
      const MaintenanceChecklistItem(
        id: '1',
        description: 'Verificar protección por UPS o Regulador',
        isCompleted: false,
        isRequired: true,
      ),
      const MaintenanceChecklistItem(
        id: '2',
        description: 'Realizar limpieza externa e interna',
        isCompleted: false,
        isRequired: true,
      ),
      const MaintenanceChecklistItem(
        id: '3',
        description: 'Verificar estado de cables y periféricos',
        isCompleted: false,
        isRequired: true,
      ),
      const MaintenanceChecklistItem(
        id: '4',
        description: 'Cambio de pasta térmica (si aplica)',
        isCompleted: false,
        isRequired: false,
      ),
      const MaintenanceChecklistItem(
        id: '5',
        description: 'Verificar funcionamiento general',
        isCompleted: false,
        isRequired: true,
      ),
      const MaintenanceChecklistItem(
        id: '6',
        description: 'Actualizar software/drivers',
        isCompleted: false,
        isRequired: false,
      ),
    ];
  }

  /// Checklist por defecto para mantenimiento correctivo
  static List<MaintenanceChecklistItem> _getDefaultCorrectiveChecklist() {
    return [
      const MaintenanceChecklistItem(
        id: '1',
        description: 'Diagnosticar problema reportado',
        isCompleted: false,
        isRequired: true,
      ),
      const MaintenanceChecklistItem(
        id: '2',
        description: 'Identificar componentes defectuosos',
        isCompleted: false,
        isRequired: true,
      ),
      const MaintenanceChecklistItem(
        id: '3',
        description: 'Reemplazar/reparar componentes',
        isCompleted: false,
        isRequired: true,
      ),
      const MaintenanceChecklistItem(
        id: '4',
        description: 'Verificar funcionamiento post-reparación',
        isCompleted: false,
        isRequired: true,
      ),
      const MaintenanceChecklistItem(
        id: '5',
        description: 'Documentar cambios realizados',
        isCompleted: false,
        isRequired: true,
      ),
    ];
  }

  /// Copia con modificaciones
  ITMaintenance copyWith({
    String? id,
    String? assetId,
    String? assetName,
    MaintenanceType? type,
    MaintenanceStatus? status,
    MaintenancePriority? priority,
    String? title,
    String? description,
    DateTime? scheduledDate,
    DateTime? completedDate,
    String? assignedTechnicianId,
    String? assignedTechnicianName,
    List<MaintenanceChecklistItem>? checklist,
    List<String>? partsUsed,
    List<String>? observationsImages,
    double? cost,
    String? notes,
    bool? upsProtectionVerified,
    bool? regulatorProtectionVerified,
    bool? cleaningPerformed,
    bool? cablesAndPeripheralsChecked,
    bool? thermalPasteChanged,
    Map<String, dynamic>? additionalChecks,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    String? lastModifiedBy,
  }) {
    return ITMaintenance(
      id: id ?? this.id,
      assetId: assetId ?? this.assetId,
      assetName: assetName ?? this.assetName,
      type: type ?? this.type,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      title: title ?? this.title,
      description: description ?? this.description,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      completedDate: completedDate ?? this.completedDate,
      assignedTechnicianId: assignedTechnicianId ?? this.assignedTechnicianId,
      assignedTechnicianName: assignedTechnicianName ?? this.assignedTechnicianName,
      checklist: checklist ?? this.checklist,
      partsUsed: partsUsed ?? this.partsUsed,
      observationsImages: observationsImages ?? this.observationsImages,
      cost: cost ?? this.cost,
      notes: notes ?? this.notes,
      upsProtectionVerified: upsProtectionVerified ?? this.upsProtectionVerified,
      regulatorProtectionVerified: regulatorProtectionVerified ?? this.regulatorProtectionVerified,
      cleaningPerformed: cleaningPerformed ?? this.cleaningPerformed,
      cablesAndPeripheralsChecked: cablesAndPeripheralsChecked ?? this.cablesAndPeripheralsChecked,
      thermalPasteChanged: thermalPasteChanged ?? this.thermalPasteChanged,
      additionalChecks: additionalChecks ?? this.additionalChecks,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      lastModifiedBy: lastModifiedBy ?? this.lastModifiedBy,
    );
  }

  /// Verificar si el mantenimiento está vencido
  bool get isOverdue => 
      status != MaintenanceStatus.completed && 
      DateTime.now().isAfter(scheduledDate);

  /// Verificar si el checklist está completo
  bool get isChecklistComplete => 
      checklist.where((item) => item.isRequired).every((item) => item.isCompleted);

  /// Obtener progreso del checklist como porcentaje
  double get checklistProgress {
    if (checklist.isEmpty) return 0.0;
    final completedItems = checklist.where((item) => item.isCompleted).length;
    return completedItems / checklist.length;
  }

  @override
  List<Object?> get props => [
        id,
        assetId,
        assetName,
        type,
        status,
        priority,
        title,
        description,
        scheduledDate,
        completedDate,
        assignedTechnicianId,
        assignedTechnicianName,
        checklist,
        partsUsed,
        observationsImages,
        cost,
        notes,
        upsProtectionVerified,
        regulatorProtectionVerified,
        cleaningPerformed,
        cablesAndPeripheralsChecked,
        thermalPasteChanged,
        additionalChecks,
        createdAt,
        updatedAt,
        createdBy,
        lastModifiedBy,
      ];

  @override
  String toString() {
    return 'ITMaintenance(id: $id, assetName: $assetName, type: $type, status: $status)';
  }
}

/// Item del checklist de mantenimiento
class MaintenanceChecklistItem extends Equatable {
  final String id;
  final String description;
  final bool isCompleted;
  final bool isRequired;
  final String? notes;
  final DateTime? completedDate;
  final String? completedBy;

  const MaintenanceChecklistItem({
    required this.id,
    required this.description,
    required this.isCompleted,
    this.isRequired = false,
    this.notes,
    this.completedDate,
    this.completedBy,
  });

  MaintenanceChecklistItem copyWith({
    String? id,
    String? description,
    bool? isCompleted,
    bool? isRequired,
    String? notes,
    DateTime? completedDate,
    String? completedBy,
  }) {
    return MaintenanceChecklistItem(
      id: id ?? this.id,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      isRequired: isRequired ?? this.isRequired,
      notes: notes ?? this.notes,
      completedDate: completedDate ?? this.completedDate,
      completedBy: completedBy ?? this.completedBy,
    );
  }

  @override
  List<Object?> get props => [
        id,
        description,
        isCompleted,
        isRequired,
        notes,
        completedDate,
        completedBy,
      ];
}
