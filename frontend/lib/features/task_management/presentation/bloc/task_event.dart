part of 'task_bloc.dart';

/// Events para el Task BLoC
abstract class TaskEvent extends Equatable {
  const TaskEvent();

  @override
  List<Object?> get props => [];
}

/// Evento para cargar tareas del usuario actual
class LoadMyTasks extends TaskEvent {
  final TaskStatus? status;

  const LoadMyTasks({this.status});

  @override
  List<Object?> get props => [status];
}

/// Evento para cargar todas las tareas (supervisores/gerentes)
class LoadAllTasks extends TaskEvent {
  final TaskStatus? status;
  final TaskPriority? priority;
  final String? department;
  final String? assignedTo;

  const LoadAllTasks({
    this.status,
    this.priority,
    this.department,
    this.assignedTo,
  });

  @override
  List<Object?> get props => [status, priority, department, assignedTo];
}

/// Evento para cargar una tarea específica por ID
class LoadTaskById extends TaskEvent {
  final String taskId;

  const LoadTaskById(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

/// Evento para cargar comentarios de una tarea
class LoadTaskComments extends TaskEvent {
  final String taskId;

  const LoadTaskComments({required this.taskId});

  @override
  List<Object?> get props => [taskId];
}

/// Evento para agregar comentario a una tarea
class AddTaskComment extends TaskEvent {
  final String taskId;
  final String comment;

  const AddTaskComment({
    required this.taskId,
    required this.comment,
  });

  @override
  List<Object?> get props => [taskId, comment];
}

/// Evento para crear una nueva tarea
class CreateTask extends TaskEvent {
  final String title;
  final String description;
  final String assignedTo;
  final DateTime dueDate;
  final TaskPriority priority;
  final String? department;
  final bool requiresApproval;
  final List<String> tags;

  const CreateTask({
    required this.title,
    required this.description,
    required this.assignedTo,
    required this.dueDate,
    required this.priority,
    this.department,
    this.requiresApproval = false,
    this.tags = const [],
  });

  @override
  List<Object?> get props => [
        title,
        description,
        assignedTo,
        dueDate,
        priority,
        department,
        requiresApproval,
        tags,
      ];
}

/// Evento para actualizar el progreso de una tarea
class UpdateTaskProgress extends TaskEvent {
  final String taskId;
  final int progressPercentage;
  final String? notes;

  const UpdateTaskProgress({
    required this.taskId,
    required this.progressPercentage,
    this.notes,
  });

  @override
  List<Object?> get props => [taskId, progressPercentage, notes];
}

/// Evento para escalar una tarea
class EscalateTask extends TaskEvent {
  final String taskId;
  final String reason;

  const EscalateTask({
    required this.taskId,
    required this.reason,
  });

  @override
  List<Object?> get props => [taskId, reason];
}

/// Evento para aprobar/rechazar una tarea
class ApproveTask extends TaskEvent {
  final String taskId;
  final bool approved;
  final String? comments;

  const ApproveTask({
    required this.taskId,
    required this.approved,
    this.comments,
  });

  @override
  List<Object?> get props => [taskId, approved, comments];
}

/// Evento para actualizar información de una tarea
class UpdateTask extends TaskEvent {
  final Task task;

  const UpdateTask({required this.task});

  @override
  List<Object?> get props => [task];
}

/// Evento para eliminar una tarea
class DeleteTask extends TaskEvent {
  final String taskId;

  const DeleteTask(this.taskId);

  @override
  List<Object?> get props => [taskId];
}

/// Evento para cargar tareas vencidas
class LoadOverdueTasks extends TaskEvent {
  final String? department;

  const LoadOverdueTasks({this.department});

  @override
  List<Object?> get props => [department];
}

/// Evento para cargar métricas del dashboard
class LoadDashboardMetrics extends TaskEvent {
  final String? department;
  final int daysBack;

  const LoadDashboardMetrics({
    this.department,
    this.daysBack = 30,
  });

  @override
  List<Object?> get props => [department, daysBack];
}

/// Evento para verificar violaciones de fecha límite
class CheckDeadlineViolations extends TaskEvent {
  const CheckDeadlineViolations();
}

/// Evento para refrescar datos
class RefreshTasks extends TaskEvent {
  const RefreshTasks();
}

/// Evento para filtrar tareas localmente
class FilterTasks extends TaskEvent {
  final String? searchText;
  final TaskStatus? status;
  final TaskPriority? priority;
  final String? assignedTo;

  const FilterTasks({
    this.searchText,
    this.status,
    this.priority,
    this.assignedTo,
  });

  @override
  List<Object?> get props => [searchText, status, priority, assignedTo];
}

/// Evento para marcar tarea como completada
class CompleteTask extends TaskEvent {
  final String taskId;
  final String? notes;

  const CompleteTask({
    required this.taskId,
    this.notes,
  });

  @override
  List<Object?> get props => [taskId, notes];
}

/// Evento para reabrir una tarea completada
class ReopenTask extends TaskEvent {
  final String taskId;
  final String reason;

  const ReopenTask({
    required this.taskId,
    required this.reason,
  });

  @override
  List<Object?> get props => [taskId, reason];
}
