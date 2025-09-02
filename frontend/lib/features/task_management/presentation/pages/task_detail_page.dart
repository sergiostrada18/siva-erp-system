/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// 📋 Página de detalle de tarea
/// 
/// Muestra información completa de una tarea individual con opciones
/// para editar, cambiar estado y gestionar comentarios.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Core
import '../../../../core/router/app_router.dart';

// Domain
import '../../domain/entities/task.dart';
import '../../domain/entities/task_comment.dart';

// Presentation
import '../bloc/task_bloc.dart';
import '../widgets/task_status_indicator.dart';
import '../widgets/task_priority_badge.dart';
import '../widgets/task_progress_indicator.dart';

/// Página de detalle de una tarea
class TaskDetailPage extends StatefulWidget {
  final String taskId;

  const TaskDetailPage({
    super.key,
    required this.taskId,
  });

  @override
  State<TaskDetailPage> createState() => _TaskDetailPageState();
}

class _TaskDetailPageState extends State<TaskDetailPage> {
  final TextEditingController _commentController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  
  @override
  void initState() {
    super.initState();
    _loadTaskDetails();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  /// Carga los detalles de la tarea
  void _loadTaskDetails() {
    context.read<TaskBloc>().add(LoadTaskById(taskId: widget.taskId));
    context.read<TaskBloc>().add(LoadTaskComments(taskId: widget.taskId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: BlocConsumer<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
          
          if (state is TaskUpdated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Tarea actualizada exitosamente')),
            );
            _loadTaskDetails(); // Recargar datos
          }
          
          if (state is TaskDeleted) {
            Navigator.of(context).pop();
          }
        },
        builder: (context, state) {
          if (state is TaskLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (state is TaskLoaded) {
            return _buildTaskDetail(state.task);
          }
          
          if (state is TaskError) {
            return _buildErrorState(state);
          }
          
          return _buildLoadingState();
        },
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  /// Construye la AppBar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Detalle de Tarea'),
      actions: [
        PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _navigateToEdit();
                break;
              case 'delete':
                _showDeleteConfirmation();
                break;
              case 'share':
                _shareTask();
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: ListTile(
                leading: Icon(Icons.edit),
                title: Text('Editar'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'share',
              child: ListTile(
                leading: Icon(Icons.share),
                title: Text('Compartir'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text('Eliminar', style: TextStyle(color: Colors.red)),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Construye el detalle de la tarea
  Widget _buildTaskDetail(Task task) {
    return SingleChildScrollView(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header con estado y prioridad
          _buildHeader(task),
          const SizedBox(height: 24),
          
          // Título y descripción
          _buildTitleSection(task),
          const SizedBox(height: 24),
          
          // Metadata (fechas, asignaciones, etc.)
          _buildMetadataSection(task),
          const SizedBox(height: 24),
          
          // Progreso
          if (task.progressPercentage > 0) ...[
            _buildProgressSection(task),
            const SizedBox(height: 24),
          ],
          
          // Etiquetas
          if (task.tags.isNotEmpty) ...[
            _buildTagsSection(task),
            const SizedBox(height: 24),
          ],
          
          // Acciones rápidas
          _buildQuickActions(task),
          const SizedBox(height: 24),
          
          // Comentarios
          _buildCommentsSection(task),
        ],
      ),
    );
  }

  /// Construye el header con estado y prioridad
  Widget _buildHeader(Task task) {
    return Row(
      children: [
        Expanded(
          child: TaskStatusIndicator(status: task.status),
        ),
        const SizedBox(width: 16),
        TaskPriorityBadge(priority: task.priority),
      ],
    );
  }

  /// Construye la sección de título y descripción
  Widget _buildTitleSection(Task task) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          task.title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            decoration: task.status == TaskStatus.completed 
                ? TextDecoration.lineThrough 
                : null,
          ),
        ),
        if (task.description != null && task.description!.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              task.description!,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ],
    );
  }

  /// Construye la sección de metadata
  Widget _buildMetadataSection(Task task) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            // Fechas
            _buildMetadataRow(
              'Creado',
              '${task.createdAt.day}/${task.createdAt.month}/${task.createdAt.year}',
              Icons.calendar_today,
            ),
            
            if (task.dueDate != null)
              _buildMetadataRow(
                'Vencimiento',
                '${task.dueDate!.day}/${task.dueDate!.month}/${task.dueDate!.year}',
                Icons.schedule,
                isOverdue: task.dueDate!.isBefore(DateTime.now()) &&
                          task.status != TaskStatus.completed,
              ),
            
            // Asignaciones
            _buildMetadataRow(
              'Creado por',
              task.createdByName ?? 'Usuario ${task.createdBy}',
              Icons.person_outline,
            ),
            
            if (task.assignedTo != null)
              _buildMetadataRow(
                'Asignado a',
                task.assignedToName ?? 'Usuario ${task.assignedTo}',
                Icons.person,
              ),
          ],
        ),
      ),
    );
  }

  /// Construye una fila de metadata
  Widget _buildMetadataRow(
    String label,
    String value,
    IconData icon, {
    bool isOverdue = false,
  }) {
    final color = isOverdue 
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: color,
                fontWeight: isOverdue ? FontWeight.w600 : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Construye la sección de progreso
  Widget _buildProgressSection(Task task) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Progreso',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            TaskProgressIndicator(
              progress: task.progressPercentage / 100,
              showPercentage: true,
            ),
          ],
        ),
      ),
    );
  }

  /// Construye la sección de etiquetas
  Widget _buildTagsSection(Task task) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Etiquetas',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: task.tags.map((tag) => Chip(
            label: Text(tag),
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            labelStyle: TextStyle(
              color: Theme.of(context).colorScheme.onPrimaryContainer,
            ),
          )).toList(),
        ),
      ],
    );
  }

  /// Construye las acciones rápidas
  Widget _buildQuickActions(Task task) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Acciones',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (task.status == TaskStatus.pending)
                  ElevatedButton.icon(
                    onPressed: () => _updateTaskStatus(TaskStatus.inProgress),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('Iniciar'),
                  ),
                
                if (task.status == TaskStatus.inProgress)
                  ElevatedButton.icon(
                    onPressed: () => _updateTaskStatus(TaskStatus.completed),
                    icon: const Icon(Icons.check),
                    label: const Text('Completar'),
                  ),
                
                OutlinedButton.icon(
                  onPressed: _navigateToEdit,
                  icon: const Icon(Icons.edit),
                  label: const Text('Editar'),
                ),
                
                if (task.status == TaskStatus.completed)
                  OutlinedButton.icon(
                    onPressed: () => _updateTaskStatus(TaskStatus.inProgress),
                    icon: const Icon(Icons.refresh),
                    label: const Text('Reabrir'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Construye la sección de comentarios
  Widget _buildCommentsSection(Task task) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comentarios',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        
        // Formulario para nuevo comentario
        _buildNewCommentForm(),
        const SizedBox(height: 16),
        
        // Lista de comentarios
        BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskCommentsLoaded && state.taskId == widget.taskId) {
              return _buildCommentsList(state.comments);
            }
            return const Text('No hay comentarios');
          },
        ),
      ],
    );
  }

  /// Construye el formulario para nuevo comentario
  Widget _buildNewCommentForm() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _commentController,
            decoration: const InputDecoration(
              hintText: 'Agregar comentario...',
              border: OutlineInputBorder(),
            ),
            maxLines: null,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _addComment,
          icon: const Icon(Icons.send),
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.primary,
            foregroundColor: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ],
    );
  }

  /// Construye la lista de comentarios
  Widget _buildCommentsList(List<TaskComment> comments) {
    if (comments.isEmpty) {
      return const Text('No hay comentarios aún');
    }

    return Column(
      children: comments.map((comment) => _buildCommentCard(comment)).toList(),
    );
  }

  /// Construye una tarjeta de comentario
  Widget _buildCommentCard(TaskComment comment) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  child: Text(comment.authorName?.substring(0, 1) ?? 'U'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        comment.authorName ?? 'Usuario',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${comment.createdAt.day}/${comment.createdAt.month}/${comment.createdAt.year}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(comment.content),
          ],
        ),
      ),
    );
  }

  /// Construye el estado de carga
  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('Cargando detalles...'),
        ],
      ),
    );
  }

  /// Construye el estado de error
  Widget _buildErrorState(TaskError state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 16),
          Text(
            'Error al cargar la tarea',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(state.message),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loadTaskDetails,
            child: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  /// Construye el FAB
  Widget _buildFAB() {
    return FloatingActionButton(
      onPressed: _navigateToEdit,
      tooltip: 'Editar tarea',
      child: const Icon(Icons.edit),
    );
  }

  // ========================================
  // MÉTODOS DE ACCIÓN
  // ========================================

  /// Navega a editar la tarea
  void _navigateToEdit() {
    // TODO: Implementar navegación a editar tarea
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Funcionalidad de editar próximamente')),
    );
  }

  /// Actualiza el estado de la tarea
  void _updateTaskStatus(TaskStatus status) {
    context.read<TaskBloc>().add(UpdateTaskProgress(
      taskId: widget.taskId,
      progressPercentage: status == TaskStatus.completed ? 100 : 50,
    ));
  }

  /// Agrega un comentario
  void _addComment() {
    if (_commentController.text.trim().isNotEmpty) {
      context.read<TaskBloc>().add(AddTaskComment(
        taskId: widget.taskId,
        comment: _commentController.text.trim(),
      ));
      _commentController.clear();
    }
  }

  /// Muestra confirmación de eliminación
  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Tarea'),
        content: const Text('¿Estás seguro de que deseas eliminar esta tarea? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<TaskBloc>().add(DeleteTask(widget.taskId));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  /// Comparte la tarea
  void _shareTask() {
    // TODO: Implementar funcionalidad de compartir
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Funcionalidad de compartir próximamente')),
    );
  }
}
