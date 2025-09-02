import 'package:flutter/material.dart';
import '../../domain/entities/task.dart';

/// Widget card para mostrar información de una tarea
class TaskCard extends StatelessWidget {
  final Task task;
  final VoidCallback? onTap;
  final Function(int progress)? onProgressUpdate;
  final Function(TaskStatus status)? onStatusChange;
  final VoidCallback? onEscalate;
  final bool isOverdue;

  const TaskCard({
    Key? key,
    required this.task,
    this.onTap,
    this.onProgressUpdate,
    this.onStatusChange,
    this.onEscalate,
    this.isOverdue = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isOverdueTask = isOverdue || _isTaskOverdue();
    
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      color: isOverdueTask ? Colors.red[50] : null,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header con título y prioridad
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isOverdueTask ? Colors.red[700] : null,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  _buildPriorityChip(),
                ],
              ),
              
              // Descripción
              if (task.description != null && task.description!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  task.description!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
              
              const SizedBox(height: 12),
              
              // Información de asignación y fechas
              Row(
                children: [
                  Icon(Icons.person, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      task.assignedTo,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 4),
                  Text(
                    _formatDate(task.dueDate),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isOverdueTask ? Colors.red[700] : Colors.grey[600],
                      fontWeight: isOverdueTask ? FontWeight.bold : null,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Barra de progreso
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Progreso',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${task.progressPercentage}%',
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _getProgressColor(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: task.progressPercentage / 100,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(_getProgressColor()),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Footer con estado y acciones
              Row(
                children: [
                  _buildStatusChip(),
                  const Spacer(),
                  if (task.requiresApproval && task.approvalStatus == null)
                    const Icon(Icons.approval, color: Colors.orange, size: 16),
                  if (task.escalationLevel != EscalationLevel.supervisor)
                    const Icon(Icons.trending_up, color: Colors.red, size: 16),
                  const SizedBox(width: 8),
                  _buildActionButtons(context),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityChip() {
    Color color;
    String label;
    
    switch (task.priority) {
      case TaskPriority.critical:
        color = Colors.red;
        label = 'Crítica';
        break;
      case TaskPriority.high:
        color = Colors.orange;
        label = 'Alta';
        break;
      case TaskPriority.medium:
        color = Colors.blue;
        label = 'Media';
        break;
      case TaskPriority.low:
        color = Colors.green;
        label = 'Baja';
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatusChip() {
    Color color;
    String label;
    IconData icon;
    
    switch (task.status) {
      case TaskStatus.pending:
        color = Colors.grey;
        label = 'Pendiente';
        icon = Icons.pending;
        break;
      case TaskStatus.inProgress:
        color = Colors.blue;
        label = 'En Progreso';
        icon = Icons.play_arrow;
        break;
      case TaskStatus.completed:
        color = Colors.green;
        label = 'Completada';
        icon = Icons.check_circle;
        break;
      case TaskStatus.cancelled:
        color = Colors.red;
        label = 'Cancelada';
        icon = Icons.cancel;
        break;
      case TaskStatus.overdue:
        color = Colors.red;
        label = 'Vencida';
        icon = Icons.warning;
        break;
    }
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Botón de progreso rápido
        if (task.status != TaskStatus.completed && task.status != TaskStatus.cancelled)
          InkWell(
            onTap: () => _showProgressDialog(context),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.trending_up, size: 16, color: Colors.blue),
            ),
          ),
        
        // Botón de escalación
        if (onEscalate != null && task.status != TaskStatus.completed)
          InkWell(
            onTap: onEscalate,
            borderRadius: BorderRadius.circular(20),
            child: Container(
              padding: const EdgeInsets.all(8),
              child: const Icon(Icons.priority_high, size: 16, color: Colors.orange),
            ),
          ),
        
        // Más opciones
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, size: 16),
          onSelected: (value) => _handleMenuAction(context, value),
          itemBuilder: (context) => [
            if (task.status != TaskStatus.completed)
              const PopupMenuItem(
                value: 'complete',
                child: Row(
                  children: [
                    Icon(Icons.check_circle, size: 16),
                    SizedBox(width: 8),
                    Text('Completar'),
                  ],
                ),
              ),
            if (task.status == TaskStatus.completed)
              const PopupMenuItem(
                value: 'reopen',
                child: Row(
                  children: [
                    Icon(Icons.replay, size: 16),
                    SizedBox(width: 8),
                    Text('Reabrir'),
                  ],
                ),
              ),
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, size: 16),
                  SizedBox(width: 8),
                  Text('Editar'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showProgressDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _ProgressUpdateDialog(
        currentProgress: task.progressPercentage,
        onProgressUpdate: onProgressUpdate,
      ),
    );
  }

  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'complete':
        onStatusChange?.call(TaskStatus.completed);
        break;
      case 'reopen':
        onStatusChange?.call(TaskStatus.pending);
        break;
      case 'edit':
        // Navegar a pantalla de edición
        break;
    }
  }

  Color _getProgressColor() {
    if (task.progressPercentage == 100) return Colors.green;
    if (task.progressPercentage >= 75) return Colors.blue;
    if (task.progressPercentage >= 50) return Colors.orange;
    return Colors.red;
  }

  bool _isTaskOverdue() {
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

class _ProgressUpdateDialog extends StatefulWidget {
  final int currentProgress;
  final Function(int progress)? onProgressUpdate;

  const _ProgressUpdateDialog({
    Key? key,
    required this.currentProgress,
    this.onProgressUpdate,
  }) : super(key: key);

  @override
  State<_ProgressUpdateDialog> createState() => _ProgressUpdateDialogState();
}

class _ProgressUpdateDialogState extends State<_ProgressUpdateDialog> {
  late double _progress;

  @override
  void initState() {
    super.initState();
    _progress = widget.currentProgress.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Actualizar Progreso'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${_progress.round()}%',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _getProgressColor(),
            ),
          ),
          const SizedBox(height: 16),
          Slider(
            value: _progress,
            min: 0,
            max: 100,
            divisions: 20,
            label: '${_progress.round()}%',
            onChanged: (value) {
              setState(() {
                _progress = value;
              });
            },
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: _progress / 100,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(_getProgressColor()),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onProgressUpdate?.call(_progress.round());
            Navigator.of(context).pop();
          },
          child: const Text('Actualizar'),
        ),
      ],
    );
  }

  Color _getProgressColor() {
    if (_progress == 100) return Colors.green;
    if (_progress >= 75) return Colors.blue;
    if (_progress >= 50) return Colors.orange;
    return Colors.red;
  }
}
