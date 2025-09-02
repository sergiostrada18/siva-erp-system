import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/task_bloc.dart';
import '../../domain/entities/task.dart';

/// Pantalla de detalles de una tarea específica
class TaskDetailScreen extends StatefulWidget {
  final Task task;

  const TaskDetailScreen({Key? key, required this.task}) : super(key: key);

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late Task _currentTask;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _currentTask = widget.task;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_currentTask.title),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
            onPressed: () => setState(() => _isEditing = !_isEditing),
          ),
          PopupMenuButton<String>(
            onSelected: _handleMenuAction,
            itemBuilder: (context) => [
              if (_currentTask.status != TaskStatus.completed)
                const PopupMenuItem(
                  value: 'complete',
                  child: Row(
                    children: [
                      Icon(Icons.check_circle),
                      SizedBox(width: 8),
                      Text('Completar'),
                    ],
                  ),
                ),
              if (_currentTask.status == TaskStatus.completed)
                const PopupMenuItem(
                  value: 'reopen',
                  child: Row(
                    children: [
                      Icon(Icons.replay),
                      SizedBox(width: 8),
                      Text('Reabrir'),
                    ],
                  ),
                ),
              const PopupMenuItem(
                value: 'escalate',
                child: Row(
                  children: [
                    Icon(Icons.trending_up),
                    SizedBox(width: 8),
                    Text('Escalar'),
                  ],
                ),
              ),
              if (_currentTask.requiresApproval && _currentTask.approvalStatus == null)
                const PopupMenuItem(
                  value: 'approve',
                  child: Row(
                    children: [
                      Icon(Icons.approval),
                      SizedBox(width: 8),
                      Text('Aprobar'),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskUpdated || state is TaskCompleted || state is TaskReopened) {
            final task = state is TaskUpdated ? state.task
                      : state is TaskCompleted ? state.task
                      : (state as TaskReopened).task;
            
            setState(() {
              _currentTask = task;
              _isEditing = false;
            });
            
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Tarea actualizada exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is TaskEscalated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Tarea escalada exitosamente'),
                backgroundColor: Colors.orange,
              ),
            );
          } else if (state is TaskApproved) {
            setState(() => _currentTask = state.task);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Tarea aprobada exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is TaskError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatusHeader(),
              const SizedBox(height: 24),
              _buildTaskInfo(),
              const SizedBox(height: 24),
              _buildProgressSection(),
              const SizedBox(height: 24),
              _buildDatesSection(),
              const SizedBox(height: 24),
              _buildTagsSection(),
              const SizedBox(height: 24),
              _buildApprovalSection(),
              const SizedBox(height: 24),
              _buildEscalationSection(),
              const SizedBox(height: 24),
              _buildActionsSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _getStatusColor().withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Icon(
            _getStatusIcon(),
            color: _getStatusColor(),
            size: 32,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _currentTask.status.displayName,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: _getStatusColor(),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Prioridad: ${_currentTask.priority.displayName}',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: _getPriorityColor(),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _getPriorityColor().withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _currentTask.priority.displayName,
              style: TextStyle(
                color: _getPriorityColor(),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskInfo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.info_outline),
                const SizedBox(width: 8),
                Text(
                  'Información de la Tarea',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            _buildInfoRow('Título', _currentTask.title),
            if (_currentTask.description != null && _currentTask.description!.isNotEmpty)
              _buildInfoRow('Descripción', _currentTask.description!),
            _buildInfoRow('Asignado a', _currentTask.assignedTo),
            _buildInfoRow('Creado por', _currentTask.createdBy),
            if (_currentTask.department != null)
              _buildInfoRow('Departamento', _currentTask.department!),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.timeline),
                    const SizedBox(width: 8),
                    Text(
                      'Progreso',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  '${_currentTask.progressPercentage}%',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: _getProgressColor(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: _currentTask.progressPercentage / 100,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(_getProgressColor()),
              minHeight: 8,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _currentTask.status != TaskStatus.completed
                        ? () => _showProgressUpdateDialog()
                        : null,
                    icon: const Icon(Icons.update, size: 18),
                    label: const Text('Actualizar Progreso'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDatesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.calendar_today),
                const SizedBox(width: 8),
                Text(
                  'Fechas Importantes',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            _buildDateRow('Creada', _currentTask.createdAt),
            _buildDateRow('Vencimiento', _currentTask.dueDate, isDeadline: true),
            if (_currentTask.startDate != null)
              _buildDateRow('Iniciada', _currentTask.startDate!),
            if (_currentTask.completionDate != null)
              _buildDateRow('Completada', _currentTask.completionDate!),
            _buildDateRow('Última actualización', _currentTask.updatedAt),
          ],
        ),
      ),
    );
  }

  Widget _buildTagsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.label),
                const SizedBox(width: 8),
                Text(
                  'Etiquetas',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_currentTask.tags.isEmpty)
              Text(
                'Sin etiquetas',
                style: TextStyle(color: Colors.grey[600]),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _currentTask.tags.map((tag) {
                  return Chip(
                    label: Text(tag),
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    side: BorderSide(
                      color: Theme.of(context).primaryColor.withOpacity(0.3),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildApprovalSection() {
    if (!_currentTask.requiresApproval) return const SizedBox.shrink();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.approval),
                const SizedBox(width: 8),
                Text(
                  'Aprobación',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            if (_currentTask.approvalStatus == null)
              const Text('Pendiente de aprobación')
            else ...[
              _buildInfoRow('Estado', _currentTask.approvalStatus!.displayName),
              if (_currentTask.approvedBy != null)
                _buildInfoRow('Aprobado por', _currentTask.approvedBy!),
              if (_currentTask.approvalDate != null)
                _buildDateRow('Fecha de aprobación', _currentTask.approvalDate!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEscalationSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.trending_up),
                const SizedBox(width: 8),
                Text(
                  'Escalación',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            _buildInfoRow('Nivel', _currentTask.escalationLevel.displayName),
            if (_currentTask.escalatedAt != null)
              _buildDateRow('Escalada el', _currentTask.escalatedAt!),
            if (_currentTask.escalatedTo != null)
              _buildInfoRow('Escalada a', _currentTask.escalatedTo!),
          ],
        ),
      ),
    );
  }

  Widget _buildActionsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.settings),
                const SizedBox(width: 8),
                Text(
                  'Acciones',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (_currentTask.status != TaskStatus.completed &&
                    _currentTask.status != TaskStatus.cancelled)
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _completeTask(),
                      icon: const Icon(Icons.check_circle),
                      label: const Text('Completar'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                if (_currentTask.status == TaskStatus.completed) ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _reopenTask(),
                      icon: const Icon(Icons.replay),
                      label: const Text('Reabrir'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            if (_currentTask.status != TaskStatus.completed &&
                _currentTask.status != TaskStatus.cancelled) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _escalateTask(),
                      icon: const Icon(Icons.priority_high),
                      label: const Text('Escalar'),
                    ),
                  ),
                  if (_currentTask.requiresApproval && _currentTask.approvalStatus == null) ...[
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _approveTask(),
                        icon: const Icon(Icons.approval),
                        label: const Text('Aprobar'),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRow(String label, DateTime date, {bool isDeadline = false}) {
    final isOverdue = isDeadline && 
                     date.isBefore(DateTime.now()) && 
                     _currentTask.status != TaskStatus.completed;
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            child: Text(
              _formatDate(date),
              style: TextStyle(
                color: isOverdue ? Colors.red : null,
                fontWeight: isOverdue ? FontWeight.bold : null,
              ),
            ),
          ),
          if (isOverdue)
            const Icon(Icons.warning, color: Colors.red, size: 16),
        ],
      ),
    );
  }

  void _handleMenuAction(String action) {
    switch (action) {
      case 'complete':
        _completeTask();
        break;
      case 'reopen':
        _reopenTask();
        break;
      case 'escalate':
        _escalateTask();
        break;
      case 'approve':
        _approveTask();
        break;
    }
  }

  void _showProgressUpdateDialog() {
    showDialog(
      context: context,
      builder: (context) => _ProgressUpdateDialog(
        currentProgress: _currentTask.progressPercentage,
        onProgressUpdate: (progress) {
          context.read<TaskBloc>().add(UpdateTaskProgress(
            taskId: _currentTask.id,
            progressPercentage: progress,
          ));
        },
      ),
    );
  }

  void _completeTask() {
    context.read<TaskBloc>().add(CompleteTask(taskId: _currentTask.id));
  }

  void _reopenTask() {
    showDialog(
      context: context,
      builder: (context) => _ReopenTaskDialog(
        onReopen: (reason) {
          context.read<TaskBloc>().add(ReopenTask(
            taskId: _currentTask.id,
            reason: reason,
          ));
        },
      ),
    );
  }

  void _escalateTask() {
    showDialog(
      context: context,
      builder: (context) => _EscalationDialog(
        onEscalate: (reason) {
          context.read<TaskBloc>().add(EscalateTask(
            taskId: _currentTask.id,
            reason: reason,
          ));
        },
      ),
    );
  }

  void _approveTask() {
    showDialog(
      context: context,
      builder: (context) => _ApprovalDialog(
        onApprove: (approved, comments) {
          context.read<TaskBloc>().add(ApproveTask(
            taskId: _currentTask.id,
            approved: approved,
            comments: comments,
          ));
        },
      ),
    );
  }

  Color _getStatusColor() {
    switch (_currentTask.status) {
      case TaskStatus.pending:
        return Colors.grey;
      case TaskStatus.inProgress:
        return Colors.blue;
      case TaskStatus.completed:
        return Colors.green;
      case TaskStatus.cancelled:
        return Colors.red;
      case TaskStatus.overdue:
        return Colors.red;
    }
  }

  IconData _getStatusIcon() {
    switch (_currentTask.status) {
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

  Color _getPriorityColor() {
    switch (_currentTask.priority) {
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

  Color _getProgressColor() {
    if (_currentTask.progressPercentage == 100) return Colors.green;
    if (_currentTask.progressPercentage >= 75) return Colors.blue;
    if (_currentTask.progressPercentage >= 50) return Colors.orange;
    return Colors.red;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}

// Dialogs auxiliares
class _ProgressUpdateDialog extends StatefulWidget {
  final int currentProgress;
  final Function(int) onProgressUpdate;

  const _ProgressUpdateDialog({
    required this.currentProgress,
    required this.onProgressUpdate,
  });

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
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Slider(
            value: _progress,
            min: 0,
            max: 100,
            divisions: 20,
            onChanged: (value) => setState(() => _progress = value),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onProgressUpdate(_progress.round());
            Navigator.pop(context);
          },
          child: const Text('Actualizar'),
        ),
      ],
    );
  }
}

class _ReopenTaskDialog extends StatefulWidget {
  final Function(String) onReopen;

  const _ReopenTaskDialog({required this.onReopen});

  @override
  State<_ReopenTaskDialog> createState() => _ReopenTaskDialogState();
}

class _ReopenTaskDialogState extends State<_ReopenTaskDialog> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reabrir Tarea'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Motivo para reabrir',
          hintText: 'Describe por qué necesitas reabrir esta tarea...',
        ),
        maxLines: 3,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _controller.text.trim().isNotEmpty
              ? () {
                  widget.onReopen(_controller.text.trim());
                  Navigator.pop(context);
                }
              : null,
          child: const Text('Reabrir'),
        ),
      ],
    );
  }
}

class _EscalationDialog extends StatefulWidget {
  final Function(String) onEscalate;

  const _EscalationDialog({required this.onEscalate});

  @override
  State<_EscalationDialog> createState() => _EscalationDialogState();
}

class _EscalationDialogState extends State<_EscalationDialog> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Escalar Tarea'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Motivo de escalación',
          hintText: 'Describe por qué necesitas escalar esta tarea...',
        ),
        maxLines: 3,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: _controller.text.trim().isNotEmpty
              ? () {
                  widget.onEscalate(_controller.text.trim());
                  Navigator.pop(context);
                }
              : null,
          child: const Text('Escalar'),
        ),
      ],
    );
  }
}

class _ApprovalDialog extends StatefulWidget {
  final Function(bool, String?) onApprove;

  const _ApprovalDialog({required this.onApprove});

  @override
  State<_ApprovalDialog> createState() => _ApprovalDialogState();
}

class _ApprovalDialogState extends State<_ApprovalDialog> {
  final _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Aprobar Tarea'),
      content: TextField(
        controller: _controller,
        decoration: const InputDecoration(
          labelText: 'Comentarios (opcional)',
          hintText: 'Agrega comentarios sobre la aprobación...',
        ),
        maxLines: 3,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        OutlinedButton(
          onPressed: () {
            widget.onApprove(false, _controller.text.trim());
            Navigator.pop(context);
          },
          child: const Text('Rechazar'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onApprove(true, _controller.text.trim());
            Navigator.pop(context);
          },
          child: const Text('Aprobar'),
        ),
      ],
    );
  }
}
