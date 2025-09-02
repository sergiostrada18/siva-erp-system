part of 'task_bloc.dart';

/// Estados para el Task BLoC
abstract class TaskState extends Equatable {
  const TaskState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class TaskInitial extends TaskState {
  const TaskInitial();
}

/// Estado de carga
class TaskLoading extends TaskState {
  const TaskLoading();
}

/// Estado de error
class TaskError extends TaskState {
  final String message;
  final String? code;

  const TaskError({
    required this.message,
    this.code,
  });

  @override
  List<Object?> get props => [message, code];
}

/// Estado cuando se cargan múltiples tareas
class TasksLoaded extends TaskState {
  final List<Task> tasks;

  const TasksLoaded({required this.tasks});

  @override
  List<Object?> get props => [tasks];
}

/// Estado cuando se carga una tarea específica
class TaskLoaded extends TaskState {
  final Task task;

  const TaskLoaded({required this.task});

  @override
  List<Object?> get props => [task];
}

/// Estado cuando se crea una nueva tarea
class TaskCreated extends TaskState {
  final Task task;

  const TaskCreated({required this.task});

  @override
  List<Object?> get props => [task];
}

/// Estado cuando se actualiza una tarea
class TaskUpdated extends TaskState {
  final Task task;

  const TaskUpdated({required this.task});

  @override
  List<Object?> get props => [task];
}

/// Estado cuando se elimina una tarea
class TaskDeleted extends TaskState {
  const TaskDeleted();
}

/// Estado cuando se cargan comentarios de una tarea
class TaskCommentsLoaded extends TaskState {
  final String taskId;
  final List<TaskComment> comments;

  const TaskCommentsLoaded({
    required this.taskId,
    required this.comments,
  });

  @override
  List<Object?> get props => [taskId, comments];
}

/// Estado cuando se agrega un comentario
class TaskCommentAdded extends TaskState {
  final TaskComment comment;

  const TaskCommentAdded({required this.comment});

  @override
  List<Object?> get props => [comment];
}

/// Estado cuando se escala una tarea
class TaskEscalated extends TaskState {
  final TaskEscalation escalation;

  const TaskEscalated({required this.escalation});

  @override
  List<Object?> get props => [escalation];
}

/// Estado cuando se aprueba/rechaza una tarea
class TaskApproved extends TaskState {
  final Task task;

  const TaskApproved({required this.task});

  @override
  List<Object?> get props => [task];
}

/// Estado cuando se cargan tareas vencidas
class OverdueTasksLoaded extends TaskState {
  final List<Task> tasks;

  const OverdueTasksLoaded({required this.tasks});

  @override
  List<Object?> get props => [tasks];
}

/// Estado cuando se cargan métricas del dashboard
class DashboardMetricsLoaded extends TaskState {
  final DashboardMetrics metrics;

  const DashboardMetricsLoaded({required this.metrics});

  @override
  List<Object?> get props => [metrics];
}

/// Estado cuando se encuentran violaciones de fecha límite
class DeadlineViolationsFound extends TaskState {
  final List<Task> violations;

  const DeadlineViolationsFound({required this.violations});

  @override
  List<Object?> get props => [violations];
}

/// Estado cuando se filtran tareas localmente
class TasksFiltered extends TaskState {
  final List<Task> tasks;
  final List<Task> originalTasks;

  const TasksFiltered({
    required this.tasks,
    required this.originalTasks,
  });

  @override
  List<Object?> get props => [tasks, originalTasks];
}

/// Estado cuando se completa una tarea
class TaskCompleted extends TaskState {
  final Task task;

  const TaskCompleted({required this.task});

  @override
  List<Object?> get props => [task];
}

/// Estado cuando se reabre una tarea
class TaskReopened extends TaskState {
  final Task task;

  const TaskReopened({required this.task});

  @override
  List<Object?> get props => [task];
}

/// Estado para mostrar mensajes de éxito
class TaskSuccess extends TaskState {
  final String message;
  final Task? task;

  const TaskSuccess({
    required this.message,
    this.task,
  });

  @override
  List<Object?> get props => [message, task];
}

/// Estado para operaciones en progreso con mensaje personalizado
class TaskOperation extends TaskState {
  final String operation;
  final String? taskId;

  const TaskOperation({
    required this.operation,
    this.taskId,
  });

  @override
  List<Object?> get props => [operation, taskId];
}

/// Estado para búsqueda/filtrado en tiempo real
class TaskSearching extends TaskState {
  final String query;

  const TaskSearching({required this.query});

  @override
  List<Object?> get props => [query];
}

/// Estado cuando se cargan tareas con paginación
class TasksPaginated extends TaskState {
  final List<Task> tasks;
  final int currentPage;
  final int totalPages;
  final bool hasMore;

  const TasksPaginated({
    required this.tasks,
    required this.currentPage,
    required this.totalPages,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [tasks, currentPage, totalPages, hasMore];
}
