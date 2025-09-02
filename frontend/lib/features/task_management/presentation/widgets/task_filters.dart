/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// 📋 Widget de filtros para tareas
/// 
/// Proporciona interfaz para filtrar tareas por estado, prioridad,
/// fecha y otros criterios siguiendo Material Design 3.

import 'package:flutter/material.dart';

// Domain
import '../../domain/entities/task.dart';

/// Widget de filtros para la lista de tareas
class TaskFilters extends StatelessWidget {
  final TaskStatus? selectedStatus;
  final TaskPriority? selectedPriority;
  final ValueChanged<TaskStatus?> onStatusChanged;
  final ValueChanged<TaskPriority?> onPriorityChanged;
  final VoidCallback onClearFilters;

  const TaskFilters({
    super.key,
    this.selectedStatus,
    this.selectedPriority,
    required this.onStatusChanged,
    required this.onPriorityChanged,
    required this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header con título y botón limpiar
        Row(
          children: [
            Text(
              'Filtros',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            if (selectedStatus != null || selectedPriority != null)
              TextButton.icon(
                onPressed: onClearFilters,
                icon: const Icon(Icons.clear, size: 18),
                label: const Text('Limpiar'),
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
          ],
        ),
        
        const SizedBox(height: 12),
        
        // Filtros de estado
        _buildStatusFilters(context),
        
        const SizedBox(height: 16),
        
        // Filtros de prioridad
        _buildPriorityFilters(context),
      ],
    );
  }

  /// Construye los filtros de estado
  Widget _buildStatusFilters(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Estado',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            _buildStatusChip(context, null, 'Todos'),
            ...TaskStatus.values.map(
              (status) => _buildStatusChip(context, status, status.displayName),
            ),
          ],
        ),
      ],
    );
  }

  /// Construye un chip de estado
  Widget _buildStatusChip(BuildContext context, TaskStatus? status, String label) {
    final isSelected = selectedStatus == status;
    
    Color? backgroundColor;
    Color? foregroundColor;
    
    if (isSelected) {
      switch (status) {
        case TaskStatus.pending:
          backgroundColor = Colors.orange.shade100;
          foregroundColor = Colors.orange.shade800;
          break;
        case TaskStatus.inProgress:
          backgroundColor = Colors.blue.shade100;
          foregroundColor = Colors.blue.shade800;
          break;
        case TaskStatus.completed:
          backgroundColor = Colors.green.shade100;
          foregroundColor = Colors.green.shade800;
          break;
        case TaskStatus.cancelled:
          backgroundColor = Colors.red.shade100;
          foregroundColor = Colors.red.shade800;
          break;
        case null:
          backgroundColor = Theme.of(context).colorScheme.primaryContainer;
          foregroundColor = Theme.of(context).colorScheme.onPrimaryContainer;
          break;
      }
    }

    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        onStatusChanged(selected ? status : null);
      },
      backgroundColor: backgroundColor,
      selectedColor: backgroundColor,
      labelStyle: TextStyle(
        color: isSelected ? foregroundColor : null,
        fontWeight: isSelected ? FontWeight.w600 : null,
      ),
      showCheckmark: false,
    );
  }

  /// Construye los filtros de prioridad
  Widget _buildPriorityFilters(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Prioridad',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            _buildPriorityChip(context, null, 'Todas'),
            ...TaskPriority.values.map(
              (priority) => _buildPriorityChip(context, priority, priority.displayName),
            ),
          ],
        ),
      ],
    );
  }

  /// Construye un chip de prioridad
  Widget _buildPriorityChip(BuildContext context, TaskPriority? priority, String label) {
    final isSelected = selectedPriority == priority;
    
    Color? backgroundColor;
    Color? foregroundColor;
    IconData? icon;
    
    if (isSelected) {
      switch (priority) {
        case TaskPriority.low:
          backgroundColor = Colors.grey.shade200;
          foregroundColor = Colors.grey.shade700;
          icon = Icons.keyboard_arrow_down;
          break;
        case TaskPriority.medium:
          backgroundColor = Colors.yellow.shade100;
          foregroundColor = Colors.yellow.shade800;
          icon = Icons.remove;
          break;
        case TaskPriority.high:
          backgroundColor = Colors.orange.shade100;
          foregroundColor = Colors.orange.shade800;
          icon = Icons.keyboard_arrow_up;
          break;
        case TaskPriority.urgent:
          backgroundColor = Colors.red.shade100;
          foregroundColor = Colors.red.shade800;
          icon = Icons.priority_high;
          break;
        case null:
          backgroundColor = Theme.of(context).colorScheme.primaryContainer;
          foregroundColor = Theme.of(context).colorScheme.onPrimaryContainer;
          break;
      }
    }

    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null && isSelected) ...[
            Icon(icon, size: 16, color: foregroundColor),
            const SizedBox(width: 4),
          ],
          Text(label),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        onPriorityChanged(selected ? priority : null);
      },
      backgroundColor: backgroundColor,
      selectedColor: backgroundColor,
      labelStyle: TextStyle(
        color: isSelected ? foregroundColor : null,
        fontWeight: isSelected ? FontWeight.w600 : null,
      ),
      showCheckmark: false,
    );
  }
}

/// Widget de filtros expandido con más opciones
class ExpandedTaskFilters extends StatefulWidget {
  final TaskStatus? selectedStatus;
  final TaskPriority? selectedPriority;
  final DateTime? selectedDateFrom;
  final DateTime? selectedDateTo;
  final String? selectedAssignee;
  final ValueChanged<TaskStatus?> onStatusChanged;
  final ValueChanged<TaskPriority?> onPriorityChanged;
  final ValueChanged<DateTime?> onDateFromChanged;
  final ValueChanged<DateTime?> onDateToChanged;
  final ValueChanged<String?> onAssigneeChanged;
  final VoidCallback onClearFilters;

  const ExpandedTaskFilters({
    super.key,
    this.selectedStatus,
    this.selectedPriority,
    this.selectedDateFrom,
    this.selectedDateTo,
    this.selectedAssignee,
    required this.onStatusChanged,
    required this.onPriorityChanged,
    required this.onDateFromChanged,
    required this.onDateToChanged,
    required this.onAssigneeChanged,
    required this.onClearFilters,
  });

  @override
  State<ExpandedTaskFilters> createState() => _ExpandedTaskFiltersState();
}

class _ExpandedTaskFiltersState extends State<ExpandedTaskFilters> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Filtros básicos (reutilizar TaskFilters)
        TaskFilters(
          selectedStatus: widget.selectedStatus,
          selectedPriority: widget.selectedPriority,
          onStatusChanged: widget.onStatusChanged,
          onPriorityChanged: widget.onPriorityChanged,
          onClearFilters: widget.onClearFilters,
        ),
        
        const SizedBox(height: 16),
        const Divider(),
        const SizedBox(height: 16),
        
        // Filtros de fecha
        _buildDateFilters(context),
        
        const SizedBox(height: 16),
        
        // Filtro de asignado
        _buildAssigneeFilter(context),
      ],
    );
  }

  /// Construye los filtros de fecha
  Widget _buildDateFilters(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Rango de Fechas',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _selectDate(context, true),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Desde',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    widget.selectedDateFrom != null
                        ? '${widget.selectedDateFrom!.day}/${widget.selectedDateFrom!.month}/${widget.selectedDateFrom!.year}'
                        : 'Seleccionar',
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: InkWell(
                onTap: () => _selectDate(context, false),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Hasta',
                    suffixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    widget.selectedDateTo != null
                        ? '${widget.selectedDateTo!.day}/${widget.selectedDateTo!.month}/${widget.selectedDateTo!.year}'
                        : 'Seleccionar',
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Construye el filtro de asignado
  Widget _buildAssigneeFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Asignado a',
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: widget.selectedAssignee,
          decoration: const InputDecoration(
            hintText: 'Seleccionar persona',
            prefixIcon: Icon(Icons.person),
          ),
          items: const [
            DropdownMenuItem(value: null, child: Text('Todos')),
            DropdownMenuItem(value: 'me', child: Text('Mis tareas')),
            DropdownMenuItem(value: 'unassigned', child: Text('Sin asignar')),
            // Aquí se pueden agregar más empleados dinámicamente
          ],
          onChanged: widget.onAssigneeChanged,
        ),
      ],
    );
  }

  /// Selecciona una fecha
  Future<void> _selectDate(BuildContext context, bool isFromDate) async {
    final initialDate = isFromDate 
        ? widget.selectedDateFrom ?? DateTime.now()
        : widget.selectedDateTo ?? DateTime.now();
    
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (selectedDate != null) {
      if (isFromDate) {
        widget.onDateFromChanged(selectedDate);
      } else {
        widget.onDateToChanged(selectedDate);
      }
    }
  }
}
