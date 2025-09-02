import 'package:flutter/material.dart';
import '../../domain/entities/task.dart';

/// Delegado para búsqueda de tareas
class TaskSearchDelegate extends SearchDelegate<Task?> {
  final List<Task> tasks;
  final Function(Task) onTaskSelected;

  TaskSearchDelegate({
    required this.tasks,
    required this.onTaskSelected,
  }) : super(
          searchFieldLabel: 'Buscar tareas...',
          searchFieldStyle: const TextStyle(fontSize: 16),
        );

  @override
  String get searchFieldLabel => 'Buscar tareas...';

  @override
  List<Widget> buildActions(BuildContext context) {
    return [
      if (query.isNotEmpty)
        IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            query = '';
            showSuggestions(context);
          },
        ),
    ];
  }

  @override
  Widget buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () => close(context, null),
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    final results = _filterTasks(query);
    
    if (results.isEmpty) {
      return _buildEmptyState();
    }
    
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final task = results[index];
        return _buildTaskListTile(context, task);
      },
    );
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    if (query.isEmpty) {
      return _buildRecentTasks();
    }
    
    final suggestions = _filterTasks(query);
    
    if (suggestions.isEmpty) {
      return _buildEmptyState();
    }
    
    return ListView.builder(
      itemCount: suggestions.length,
      itemBuilder: (context, index) {
        final task = suggestions[index];
        return _buildTaskListTile(context, task);
      },
    );
  }

  Widget _buildTaskListTile(BuildContext context, Task task) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: _getPriorityColor(task.priority).withOpacity(0.2),
        child: Icon(
          _getStatusIcon(task.status),
          color: _getPriorityColor(task.priority),
          size: 20,
        ),
      ),
      title: Text(
        task.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          fontWeight: FontWeight.w500,
          decoration: task.status == TaskStatus.completed
              ? TextDecoration.lineThrough
              : null,
        ),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (task.description != null && task.description!.isNotEmpty)
            Text(
              task.description!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: Colors.grey[600]),
            ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(Icons.person, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                task.assignedTo,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                ),
              ),
              const SizedBox(width: 12),
              Icon(Icons.calendar_today, size: 14, color: Colors.grey[500]),
              const SizedBox(width: 4),
              Text(
                _formatDate(task.dueDate),
                style: TextStyle(
                  fontSize: 12,
                  color: _isOverdue(task) ? Colors.red : Colors.grey[500],
                  fontWeight: _isOverdue(task) ? FontWeight.bold : null,
                ),
              ),
            ],
          ),
        ],
      ),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildStatusChip(task.status),
          const SizedBox(height: 4),
          Text(
            '${task.progressPercentage}%',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: _getProgressColor(task.progressPercentage),
            ),
          ),
        ],
      ),
      onTap: () {
        close(context, task);
        onTaskSelected(task);
      },
    );
  }

  Widget _buildRecentTasks() {
    // Mostrar las tareas más recientes cuando no hay búsqueda
    final recentTasks = tasks
        .where((task) => task.status != TaskStatus.completed)
        .take(5)
        .toList();
    
    if (recentTasks.isEmpty) {
      return _buildEmptyState();
    }
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Tareas Recientes',
            style: Theme.of(query as BuildContext).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.grey[700],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: recentTasks.length,
            itemBuilder: (context, index) {
              final task = recentTasks[index];
              return _buildTaskListTile(context, task);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            query.isEmpty 
                ? 'No hay tareas disponibles'
                : 'No se encontraron tareas',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          if (query.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Intenta con otros términos de búsqueda',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusChip(TaskStatus status) {
    Color color;
    String label;
    
    switch (status) {
      case TaskStatus.pending:
        color = Colors.grey;
        label = 'Pendiente';
        break;
      case TaskStatus.inProgress:
        color = Colors.blue;
        label = 'En Progreso';
        break;
      case TaskStatus.completed:
        color = Colors.green;
        label = 'Completada';
        break;
      case TaskStatus.cancelled:
        color = Colors.red;
        label = 'Cancelada';
        break;
      case TaskStatus.overdue:
        color = Colors.red;
        label = 'Vencida';
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  List<Task> _filterTasks(String searchQuery) {
    if (searchQuery.isEmpty) return tasks;
    
    final lowerQuery = searchQuery.toLowerCase();
    
    return tasks.where((task) {
      // Buscar en título
      if (task.title.toLowerCase().contains(lowerQuery)) return true;
      
      // Buscar en descripción
      if (task.description != null && 
          task.description!.toLowerCase().contains(lowerQuery)) return true;
      
      // Buscar en usuario asignado
      if (task.assignedTo.toLowerCase().contains(lowerQuery)) return true;
      
      // Buscar en departamento
      if (task.department != null && 
          task.department!.toLowerCase().contains(lowerQuery)) return true;
      
      // Buscar en tags
      if (task.tags.any((tag) => tag.toLowerCase().contains(lowerQuery))) return true;
      
      return false;
    }).toList();
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return Colors.green;
      case TaskPriority.medium:
        return Colors.blue;
      case TaskPriority.high:
        return Colors.orange;
      case TaskPriority.critical:
        return Colors.red;
    }
  }

  IconData _getStatusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return Icons.pending;
      case TaskStatus.inProgress:
        return Icons.play_arrow;
      case TaskStatus.completed:
        return Icons.check_circle;
      case TaskStatus.cancelled:
        return Icons.cancel;
      case TaskStatus.overdue:
        return Icons.warning;
    }
  }

  Color _getProgressColor(int progress) {
    if (progress == 100) return Colors.green;
    if (progress >= 75) return Colors.blue;
    if (progress >= 50) return Colors.orange;
    return Colors.red;
  }

  bool _isOverdue(Task task) {
    final now = DateTime.now();
    return task.dueDate.isBefore(now) && task.status != TaskStatus.completed;
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now).inDays;
    
    if (difference == 0) {
      return 'Hoy';
    } else if (difference == 1) {
      return 'Mañana';
    } else if (difference == -1) {
      return 'Ayer';
    } else if (difference > 0) {
      return 'En $difference días';
    } else {
      return 'Hace ${-difference} días';
    }
  }
}
