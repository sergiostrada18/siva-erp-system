/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// 🔄 BLoC para gestión de tareas
/// 
/// Maneja el estado y eventos relacionados con tareas
/// siguiendo el patrón BLoC y Clean Architecture.

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_comment.dart';
import '../../domain/repositories/task_repository.dart';
import '../../../../core/error/failures.dart';

part 'task_event.dart';
part 'task_state.dart';

/// BLoC para gestión de tareas siguiendo Clean Architecture
class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository taskRepository;

  TaskBloc({required this.taskRepository}) : super(const TaskInitial()) {
    // Registrar manejadores de eventos
    on<LoadMyTasks>(_onLoadMyTasks);
    on<LoadAllTasks>(_onLoadAllTasks);
    on<LoadTaskById>(_onLoadTaskById);
    on<LoadTaskComments>(_onLoadTaskComments);
    on<AddTaskComment>(_onAddTaskComment);
    on<CreateTask>(_onCreateTask);
    on<UpdateTaskProgress>(_onUpdateTaskProgress);
    on<EscalateTask>(_onEscalateTask);
    on<ApproveTask>(_onApproveTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
    on<LoadOverdueTasks>(_onLoadOverdueTasks);
    on<LoadDashboardMetrics>(_onLoadDashboardMetrics);
  }

  /// Cargar mis tareas
  Future<void> _onLoadMyTasks(LoadMyTasks event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    
    final result = await taskRepository.getAllTasks();
    
    result.fold(
      (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
      (tasks) {
        final filteredTasks = event.status != null 
            ? tasks.where((task) => task.status == event.status).toList()
            : tasks;
        emit(TasksLoaded(tasks: filteredTasks));
      },
    );
  }

  /// Cargar todas las tareas
  Future<void> _onLoadAllTasks(LoadAllTasks event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    
    final result = await taskRepository.getAllTasks();
    
    result.fold(
      (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
      (tasks) {
        var filteredTasks = tasks;
        
        // Aplicar filtros
        if (event.status != null) {
          filteredTasks = filteredTasks.where((task) => task.status == event.status).toList();
        }
        if (event.priority != null) {
          filteredTasks = filteredTasks.where((task) => task.priority == event.priority).toList();
        }
        if (event.department != null) {
          filteredTasks = filteredTasks.where((task) => task.department == event.department).toList();
        }
        if (event.assignedTo != null) {
          filteredTasks = filteredTasks.where((task) => task.assignedTo == event.assignedTo).toList();
        }
        
        emit(TasksLoaded(tasks: filteredTasks));
      },
    );
  }

  /// Cargar tarea por ID
  Future<void> _onLoadTaskById(LoadTaskById event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    
    final result = await taskRepository.getTaskById(event.taskId);
    
    result.fold(
      (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
      (task) {
        if (task != null) {
          emit(TaskLoaded(task: task));
        } else {
          emit(const TaskError(message: 'Tarea no encontrada'));
        }
      },
    );
  }

  /// Cargar comentarios de una tarea
  Future<void> _onLoadTaskComments(LoadTaskComments event, Emitter<TaskState> emit) async {
    emit(TaskLoading());
    // TODO: Implementar cuando tengamos comentarios en el repository
    emit(TaskCommentsLoaded(taskId: event.taskId, comments: []));
  }

  /// Agregar comentario a una tarea
  Future<void> _onAddTaskComment(AddTaskComment event, Emitter<TaskState> emit) async {
    final result = await taskRepository.addTaskComment(
      taskId: event.taskId,
      content: event.comment,
      authorId: 'current_user', // TODO: Obtener del contexto
      authorName: 'Usuario Actual', // TODO: Obtener del contexto
    );
    
    result.fold(
      (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
      (comment) => emit(TaskCommentAdded(comment: comment)),
    );
  }

  /// Crear nueva tarea
  Future<void> _onCreateTask(CreateTask event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    
    final result = await taskRepository.createTask(
      title: event.title,
      description: event.description,
      assignedTo: event.assignedTo,
      dueDate: event.dueDate,
      priority: event.priority,
      department: event.department,
      requiresApproval: event.requiresApproval,
      tags: event.tags,
    );
    
    result.fold(
      (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
      (task) => emit(TaskCreated(task: task)),
    );
  }

  /// Actualizar progreso de tarea
  Future<void> _onUpdateTaskProgress(UpdateTaskProgress event, Emitter<TaskState> emit) async {
    final result = await taskRepository.getTaskById(event.taskId);
    
    result.fold(
      (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
      (task) async {
        if (task != null) {
          final updatedTask = task.copyWith(
            progressPercentage: event.progressPercentage,
            status: event.progressPercentage == 100 ? TaskStatus.completed : TaskStatus.inProgress,
            completionDate: event.progressPercentage == 100 ? DateTime.now() : null,
            updatedAt: DateTime.now(),
          );
          
          final updateResult = await taskRepository.updateTask(updatedTask);
          
          updateResult.fold(
            (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
            (task) => emit(TaskUpdated(task: task)),
          );
        }
      },
    );
  }

  /// Escalar tarea
  Future<void> _onEscalateTask(EscalateTask event, Emitter<TaskState> emit) async {
    final result = await taskRepository.getTaskById(event.taskId);
    
    result.fold(
      (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
      (task) async {
        if (task != null) {
          final currentLevel = task.escalationLevel;
          final nextLevel = currentLevel == EscalationLevel.supervisor 
              ? EscalationLevel.management
              : currentLevel == EscalationLevel.management
                  ? EscalationLevel.executive
                  : EscalationLevel.executive;
          
          final updatedTask = task.copyWith(
            escalationLevel: nextLevel,
            escalatedAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          
          final updateResult = await taskRepository.updateTask(updatedTask);
          
          updateResult.fold(
            (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
            (task) => emit(TaskUpdated(task: task)),
          );
        }
      },
    );
  }

  /// Aprobar tarea
  Future<void> _onApproveTask(ApproveTask event, Emitter<TaskState> emit) async {
    final result = await taskRepository.getTaskById(event.taskId);
    
    result.fold(
      (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
      (task) async {
        if (task != null) {
          final updatedTask = task.copyWith(
            approvalStatus: event.approved ? ApprovalStatus.approved : ApprovalStatus.rejected,
            approvedBy: 'current_user', // TODO: Obtener del contexto
            approvalDate: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          
          final updateResult = await taskRepository.updateTask(updatedTask);
          
          updateResult.fold(
            (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
            (task) => emit(TaskUpdated(task: task)),
          );
        }
      },
    );
  }

  /// Actualizar tarea
  Future<void> _onUpdateTask(UpdateTask event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    
    final result = await taskRepository.updateTask(event.task);
    
    result.fold(
      (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
      (task) => emit(TaskUpdated(task: task)),
    );
  }

  /// Eliminar tarea
  Future<void> _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    
    final result = await taskRepository.deleteTask(event.taskId);
    
    result.fold(
      (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
      (_) => emit(const TaskDeleted()),
    );
  }

  /// Cargar tareas vencidas
  Future<void> _onLoadOverdueTasks(LoadOverdueTasks event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    
    final result = await taskRepository.getTasksByStatus(TaskStatus.overdue);
    
    result.fold(
      (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
      (tasks) {
        var filteredTasks = tasks;
        if (event.department != null) {
          filteredTasks = tasks.where((task) => task.department == event.department).toList();
        }
        emit(OverdueTasksLoaded(tasks: filteredTasks));
      },
    );
  }

  /// Cargar métricas del dashboard
  Future<void> _onLoadDashboardMetrics(LoadDashboardMetrics event, Emitter<TaskState> emit) async {
    emit(const TaskLoading());
    
    final result = await taskRepository.getAllTasks();
    
    result.fold(
      (failure) => emit(TaskError(message: _mapFailureToMessage(failure))),
      (tasks) {
        // Calcular métricas básicas
        final totalTasks = tasks.length;
        final pendingTasks = tasks.where((task) => task.status == TaskStatus.pending).length;
        final inProgressTasks = tasks.where((task) => task.status == TaskStatus.inProgress).length;
        final completedTasks = tasks.where((task) => task.status == TaskStatus.completed).length;
        final overdueTasks = tasks.where((task) => task.status == TaskStatus.overdue).length;
        
        // Crear métricas básicas
        final metrics = DashboardMetrics(
          totalTasks: totalTasks,
          pendingTasks: pendingTasks,
          inProgressTasks: inProgressTasks,
          completedTasks: completedTasks,
          overdueTasks: overdueTasks,
          escalatedTasks: 0, // TODO: Implementar lógica de escalación
          resolvedEscalations: 0, // TODO: Implementar lógica de escalación
          pendingApprovals: tasks.where((task) => task.requiresApproval && task.approvalStatus == ApprovalStatus.pending).length,
          onTimeCompletionRate: 85.0, // TODO: Calcular basado en datos reales
          averageCompletionTimeHours: 24.0, // TODO: Calcular basado en datos reales
          tasksByPriority: {
            TaskPriority.low: tasks.where((task) => task.priority == TaskPriority.low).length,
            TaskPriority.medium: tasks.where((task) => task.priority == TaskPriority.medium).length,
            TaskPriority.high: tasks.where((task) => task.priority == TaskPriority.high).length,
            TaskPriority.critical: tasks.where((task) => task.priority == TaskPriority.critical).length,
          },
        );
        
        emit(DashboardMetricsLoaded(metrics: metrics));
      },
    );
  }

  /// Mapear fallas a mensajes de error
  String _mapFailureToMessage(Failure failure) {
    if (failure is ServerFailure) {
      return failure.message;
    }
    return 'Error inesperado';
  }
}
