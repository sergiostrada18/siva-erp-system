/// 🏗️ CLEAN ARCHITECTURE - Domain Layer
/// 📋 Entidad Task y enums relacionados
/// 
/// Define la estructura de una tarea y sus estados posibles.

enum TaskPriority {
  low('low', 'Baja'),
  medium('medium', 'Media'),
  high('high', 'Alta'),
  critical('critical', 'Crítica');

  const TaskPriority(this.value, this.displayName);
  final String value;
  final String displayName;
}

enum TaskStatus {
  pending('pending', 'Pendiente'),
  inProgress('in_progress', 'En Progreso'),
  completed('completed', 'Completada'),
  cancelled('cancelled', 'Cancelada'),
  overdue('overdue', 'Vencida');

  const TaskStatus(this.value, this.displayName);
  final String value;
  final String displayName;
}

enum EscalationLevel {
  supervisor('supervisor', 'Supervisor'),
  management('management', 'Gerencia'),
  executive('executive', 'Ejecutivo');

  const EscalationLevel(this.value, this.displayName);
  final String value;
  final String displayName;
}

enum ApprovalStatus {
  pending('pending', 'Pendiente'),
  approved('approved', 'Aprobada'),
  rejected('rejected', 'Rechazada');

  const ApprovalStatus(this.value, this.displayName);
  final String value;
  final String displayName;
}

class Task {
  final String id;
  final String taskId;
  final String title;
  final String? description;
  final String assignedTo;
  final String? assignedToName;
  final String createdBy;
  final String? createdByName;
  final String? department;
  final DateTime dueDate;
  final DateTime? startDate;
  final DateTime? completionDate;
  final TaskStatus status;
  final TaskPriority priority;
  final int progressPercentage;
  final EscalationLevel escalationLevel;
  final DateTime? escalatedAt;
  final String? escalatedTo;
  final bool requiresApproval;
  final ApprovalStatus? approvalStatus;
  final String? approvedBy;
  final DateTime? approvalDate;
  final List<String> tags;
  final List<String> attachments;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Task({
    required this.id,
    required this.taskId,
    required this.title,
    this.description,
    required this.assignedTo,
    this.assignedToName,
    required this.createdBy,
    this.createdByName,
    this.department,
    required this.dueDate,
    this.startDate,
    this.completionDate,
    required this.status,
    required this.priority,
    required this.progressPercentage,
    required this.escalationLevel,
    this.escalatedAt,
    this.escalatedTo,
    required this.requiresApproval,
    this.approvalStatus,
    this.approvedBy,
    this.approvalDate,
    required this.tags,
    required this.attachments,
    required this.createdAt,
    required this.updatedAt,
  });

  Task copyWith({
    String? id,
    String? taskId,
    String? title,
    String? description,
    String? assignedTo,
    String? assignedToName,
    String? createdBy,
    String? createdByName,
    String? department,
    DateTime? dueDate,
    DateTime? startDate,
    DateTime? completionDate,
    TaskStatus? status,
    TaskPriority? priority,
    int? progressPercentage,
    EscalationLevel? escalationLevel,
    DateTime? escalatedAt,
    String? escalatedTo,
    bool? requiresApproval,
    ApprovalStatus? approvalStatus,
    String? approvedBy,
    DateTime? approvalDate,
    List<String>? tags,
    List<String>? attachments,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Task(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      title: title ?? this.title,
      description: description ?? this.description,
      assignedTo: assignedTo ?? this.assignedTo,
      assignedToName: assignedToName ?? this.assignedToName,
      createdBy: createdBy ?? this.createdBy,
      createdByName: createdByName ?? this.createdByName,
      department: department ?? this.department,
      dueDate: dueDate ?? this.dueDate,
      startDate: startDate ?? this.startDate,
      completionDate: completionDate ?? this.completionDate,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      progressPercentage: progressPercentage ?? this.progressPercentage,
      escalationLevel: escalationLevel ?? this.escalationLevel,
      escalatedAt: escalatedAt ?? this.escalatedAt,
      escalatedTo: escalatedTo ?? this.escalatedTo,
      requiresApproval: requiresApproval ?? this.requiresApproval,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      approvedBy: approvedBy ?? this.approvedBy,
      approvalDate: approvalDate ?? this.approvalDate,
      tags: tags ?? this.tags,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isOverdue => DateTime.now().isAfter(dueDate) && status != TaskStatus.completed;
  bool get isApprovalPending => requiresApproval && approvalStatus == null;
  bool get isDueSoon => !isOverdue && dueDate.difference(DateTime.now()).inHours <= 24;
  
  double get urgencyScore {
    double score = 0;
    
    // Prioridad base
    switch (priority) {
      case TaskPriority.critical:
        score += 4;
      case TaskPriority.high:
        score += 3;
      case TaskPriority.medium:
        score += 2;
      case TaskPriority.low:
        score += 1;
    }
    
    // Factor de tiempo
    final hoursUntilDue = dueDate.difference(DateTime.now()).inHours;
    if (hoursUntilDue <= 24) score += 2;
    if (hoursUntilDue <= 8) score += 3;
    if (isOverdue) score += 5;
    
    // Factor de escalación
    switch (escalationLevel) {
      case EscalationLevel.executive:
        score += 3;
      case EscalationLevel.management:
        score += 2;
      case EscalationLevel.supervisor:
        score += 1;
    }
    
    return score;
  }
}



class TaskEscalation {
  final String id;
  final String taskId;
  final EscalationLevel fromLevel;
  final EscalationLevel toLevel;
  final String escalatedBy;
  final String escalatedTo;
  final String reason;
  final DateTime escalationDate;
  final bool resolved;
  final DateTime? resolutionDate;

  const TaskEscalation({
    required this.id,
    required this.taskId,
    required this.fromLevel,
    required this.toLevel,
    required this.escalatedBy,
    required this.escalatedTo,
    required this.reason,
    required this.escalationDate,
    required this.resolved,
    this.resolutionDate,
  });
}

class DashboardMetrics {
  final int totalTasks;
  final int pendingTasks;
  final int inProgressTasks;
  final int completedTasks;
  final int overdueTasks;
  final int escalatedTasks;
  final int resolvedEscalations;
  final int pendingApprovals;
  final double onTimeCompletionRate;
  final double averageCompletionTimeHours;
  final Map<TaskPriority, int> tasksByPriority;

  const DashboardMetrics({
    required this.totalTasks,
    required this.pendingTasks,
    required this.inProgressTasks,
    required this.completedTasks,
    required this.overdueTasks,
    required this.escalatedTasks,
    required this.resolvedEscalations,
    required this.pendingApprovals,
    required this.onTimeCompletionRate,
    required this.averageCompletionTimeHours,
    required this.tasksByPriority,
  });
}
