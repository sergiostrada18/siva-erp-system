import 'package:dartz/dartz.dart' hide Task;
import '../../../../core/error/failures.dart';
import '../entities/task.dart';
import '../entities/task_comment.dart';

/// Repositorio de tareas - interfaz
abstract class TaskRepository {
  /// Crear una nueva tarea
  Future<Either<Failure, Task>> createTask({
    required String title,
    required String description,
    required String assignedTo,
    required DateTime dueDate,
    required TaskPriority priority,
    String? department,
    bool requiresApproval = false,
    List<String> tags = const [],
  });

  /// Obtener todas las tareas
  Future<Either<Failure, List<Task>>> getAllTasks();

  /// Obtener tarea por ID
  Future<Either<Failure, Task?>> getTaskById(String id);

  /// Obtener tareas por estado
  Future<Either<Failure, List<Task>>> getTasksByStatus(TaskStatus status);

  /// Obtener tareas por asignado
  Future<Either<Failure, List<Task>>> getTasksByAssignee(String assigneeId);

  /// Buscar tareas
  Future<Either<Failure, List<Task>>> searchTasks(String query);

  /// Actualizar tarea
  Future<Either<Failure, Task>> updateTask(Task task);

  /// Eliminar tarea
  Future<Either<Failure, void>> deleteTask(String id);

  /// Obtener comentarios de una tarea
  Future<Either<Failure, List<TaskComment>>> getTaskComments(String taskId);

  /// Agregar comentario a una tarea
  Future<Either<Failure, TaskComment>> addTaskComment({
    required String taskId,
    required String content,
    required String authorId,
    required String authorName,
  });
}
