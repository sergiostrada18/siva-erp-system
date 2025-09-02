import 'package:flutter/material.dart';
import '../../domain/entities/task.dart';

/// Bottom sheet para filtrar tareas
class TaskFilterBottomSheet extends StatefulWidget {
  final TaskStatus? currentStatus;
  final TaskPriority? currentPriority;
  final Function(TaskStatus?, TaskPriority?) onFiltersApplied;
  final VoidCallback onFiltersCleared;

  const TaskFilterBottomSheet({
    Key? key,
    this.currentStatus,
    this.currentPriority,
    required this.onFiltersApplied,
    required this.onFiltersCleared,
  }) : super(key: key);

  @override
  State<TaskFilterBottomSheet> createState() => _TaskFilterBottomSheetState();
}

class _TaskFilterBottomSheetState extends State<TaskFilterBottomSheet> {
  TaskStatus? _selectedStatus;
  TaskPriority? _selectedPriority;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.currentStatus;
    _selectedPriority = widget.currentPriority;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Text(
                'Filtrar Tareas',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Filtro por Estado
          Text(
            'Estado',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildStatusFilters(),
          
          const SizedBox(height: 24),
          
          // Filtro por Prioridad
          Text(
            'Prioridad',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          _buildPriorityFilters(),
          
          const SizedBox(height: 32),
          
          // Botones de acción
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    widget.onFiltersCleared();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Limpiar Filtros'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    widget.onFiltersApplied(_selectedStatus, _selectedPriority);
                    Navigator.of(context).pop();
                  },
                  child: const Text('Aplicar Filtros'),
                ),
              ),
            ],
          ),
          
          // Espacio adicional para pantallas con navegación gestual
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }

  Widget _buildStatusFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildStatusChip(null, 'Todos'),
        ...TaskStatus.values.map((status) => _buildStatusChip(status, status.displayName)),
      ],
    );
  }

  Widget _buildStatusChip(TaskStatus? status, String label) {
    final isSelected = _selectedStatus == status;
    
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = selected ? status : null;
        });
      },
      selectedColor: _getStatusColor(status)?.withOpacity(0.2),
      checkmarkColor: _getStatusColor(status),
      side: BorderSide(
        color: isSelected 
          ? (_getStatusColor(status) ?? Colors.blue)
          : Colors.grey[300]!,
      ),
    );
  }

  Widget _buildPriorityFilters() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildPriorityChip(null, 'Todas'),
        ...TaskPriority.values.map((priority) => _buildPriorityChip(priority, priority.displayName)),
      ],
    );
  }

  Widget _buildPriorityChip(TaskPriority? priority, String label) {
    final isSelected = _selectedPriority == priority;
    
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedPriority = selected ? priority : null;
        });
      },
      selectedColor: _getPriorityColor(priority)?.withOpacity(0.2),
      checkmarkColor: _getPriorityColor(priority),
      side: BorderSide(
        color: isSelected 
          ? (_getPriorityColor(priority) ?? Colors.blue)
          : Colors.grey[300]!,
      ),
    );
  }

  Color? _getStatusColor(TaskStatus? status) {
    if (status == null) return null;
    
    switch (status) {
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

  Color? _getPriorityColor(TaskPriority? priority) {
    if (priority == null) return null;
    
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
}
