/// 🏗️ CLEAN ARCHITECTURE - Domain Layer
/// 📝 Entidad TaskComment
/// 
/// Representa un comentario en una tarea con información
/// del autor y fecha de creación.

/// Comentario de una tarea
class TaskComment {
  final String id;
  final String taskId;
  final String content;
  final String authorId;
  final String authorName;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const TaskComment({
    required this.id,
    required this.taskId,
    required this.content,
    required this.authorId,
    required this.authorName,
    required this.createdAt,
    this.updatedAt,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TaskComment &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'TaskComment{id: $id, taskId: $taskId, content: $content, '
           'authorId: $authorId, authorName: $authorName, '
           'createdAt: $createdAt}';
  }

  TaskComment copyWith({
    String? id,
    String? taskId,
    String? content,
    String? authorId,
    String? authorName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskComment(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      content: content ?? this.content,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
