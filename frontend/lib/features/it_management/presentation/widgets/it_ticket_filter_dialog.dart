// 🔽 IT Management Module - IT Ticket Filter Dialog
// Diálogo para filtrar tickets por múltiples criterios

import 'package:flutter/material.dart';
import '../../domain/entities/it_ticket.dart';
import '../../../../core/theme/app_colors.dart';

class ITTicketFilterDialog extends StatefulWidget {
  final Map<String, dynamic> currentFilters;

  const ITTicketFilterDialog({
    super.key,
    required this.currentFilters,
  });

  @override
  State<ITTicketFilterDialog> createState() => _ITTicketFilterDialogState();
}

class _ITTicketFilterDialogState extends State<ITTicketFilterDialog> {
  late Map<String, dynamic> _filters;
  DateTime? _dateFrom;
  DateTime? _dateTo;

  @override
  void initState() {
    super.initState();
    _filters = Map.from(widget.currentFilters);
    _dateFrom = _filters['dateFrom'];
    _dateTo = _filters['dateTo'];
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 20),
            _buildStatusFilter(),
            const SizedBox(height: 16),
            _buildPriorityFilter(),
            const SizedBox(height: 16),
            _buildTypeFilter(),
            const SizedBox(height: 16),
            _buildCategoryFilter(),
            const SizedBox(height: 16),
            _buildDateRangeFilter(),
            const SizedBox(height: 24),
            _buildActions(),
          ],
        ),
      ),
    );
  }

  /// Header del diálogo
  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          Icons.filter_list,
          color: AppColors.primary,
          size: 28,
        ),
        const SizedBox(width: 12),
        const Text(
          'Filtrar Tickets',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const Spacer(),
        IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }

  /// Filtro por estado
  Widget _buildStatusFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Estado',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: TicketStatus.values.map((status) {
            final isSelected = _filters['status'] == status;
            return FilterChip(
              label: Text(_getStatusText(status)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _filters['status'] = status;
                  } else {
                    _filters.remove('status');
                  }
                });
              },
              selectedColor: _getStatusColor(status).withValues(alpha: 0.2),
              checkmarkColor: _getStatusColor(status),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Filtro por prioridad
  Widget _buildPriorityFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Prioridad',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: TicketPriority.values.map((priority) {
            final isSelected = _filters['priority'] == priority;
            return FilterChip(
              label: Text(_getPriorityText(priority)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _filters['priority'] = priority;
                  } else {
                    _filters.remove('priority');
                  }
                });
              },
              selectedColor: _getPriorityColor(priority).withValues(alpha: 0.2),
              checkmarkColor: _getPriorityColor(priority),
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Filtro por tipo
  Widget _buildTypeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tipo',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: TicketType.values.map((type) {
            final isSelected = _filters['type'] == type;
            return FilterChip(
              label: Text(_getTypeText(type)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _filters['type'] = type;
                  } else {
                    _filters.remove('type');
                  }
                });
              },
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              checkmarkColor: AppColors.primary,
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Filtro por categoría
  Widget _buildCategoryFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Categoría',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: IncidentCategory.values.map((category) {
            final isSelected = _filters['category'] == category;
            return FilterChip(
              label: Text(_getCategoryText(category)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  if (selected) {
                    _filters['category'] = category;
                  } else {
                    _filters.remove('category');
                  }
                });
              },
              selectedColor: AppColors.secondary.withValues(alpha: 0.2),
              checkmarkColor: AppColors.secondary,
            );
          }).toList(),
        ),
      ],
    );
  }

  /// Filtro por rango de fechas
  Widget _buildDateRangeFilter() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Rango de Fechas',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => _selectDateFrom(),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        _dateFrom != null
                            ? '${_dateFrom!.day}/${_dateFrom!.month}/${_dateFrom!.year}'
                            : 'Desde',
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: () => _selectDateTo(),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        _dateTo != null
                            ? '${_dateTo!.day}/${_dateTo!.month}/${_dateTo!.year}'
                            : 'Hasta',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_dateFrom != null || _dateTo != null) ...[
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: _clearDateRange,
            icon: const Icon(Icons.clear, size: 16),
            label: const Text('Limpiar fechas'),
          ),
        ],
      ],
    );
  }

  /// Acciones del diálogo
  Widget _buildActions() {
    return Row(
      children: [
        // Contador de filtros activos
        if (_filters.isNotEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${_filters.length} filtro${_filters.length == 1 ? '' : 's'}',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        const Spacer(),
        
        // Botón limpiar
        TextButton(
          onPressed: _clearAllFilters,
          child: const Text('Limpiar Todo'),
        ),
        const SizedBox(width: 8),
        
        // Botón cancelar
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        const SizedBox(width: 8),
        
        // Botón aplicar
        ElevatedButton(
          onPressed: _applyFilters,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Aplicar'),
        ),
      ],
    );
  }

  // Event Handlers

  void _selectDateFrom() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateFrom ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() {
        _dateFrom = date;
        _filters['dateFrom'] = date;
      });
    }
  }

  void _selectDateTo() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _dateTo ?? DateTime.now(),
      firstDate: _dateFrom ?? DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() {
        _dateTo = date;
        _filters['dateTo'] = date;
      });
    }
  }

  void _clearDateRange() {
    setState(() {
      _dateFrom = null;
      _dateTo = null;
      _filters.remove('dateFrom');
      _filters.remove('dateTo');
    });
  }

  void _clearAllFilters() {
    setState(() {
      _filters.clear();
      _dateFrom = null;
      _dateTo = null;
    });
  }

  void _applyFilters() {
    Navigator.of(context).pop(_filters);
  }

  // Helpers

  String _getStatusText(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return 'Abierto';
      case TicketStatus.assigned:
        return 'Asignado';
      case TicketStatus.inProgress:
        return 'En Progreso';
      case TicketStatus.pendingUser:
        return 'Pendiente Usuario';
      case TicketStatus.pendingTechnician:
        return 'Pendiente Técnico';
      case TicketStatus.resolved:
        return 'Resuelto';
      case TicketStatus.closed:
        return 'Cerrado';
      case TicketStatus.cancelled:
        return 'Cancelado';
      case TicketStatus.escalated:
        return 'Escalado';
    }
  }

  Color _getStatusColor(TicketStatus status) {
    switch (status) {
      case TicketStatus.open:
        return Colors.blue;
      case TicketStatus.assigned:
        return Colors.indigo;
      case TicketStatus.inProgress:
        return Colors.orange;
      case TicketStatus.pendingUser:
        return Colors.amber;
      case TicketStatus.pendingTechnician:
        return Colors.purple;
      case TicketStatus.resolved:
        return Colors.green;
      case TicketStatus.closed:
        return Colors.grey;
      case TicketStatus.cancelled:
        return Colors.red;
      case TicketStatus.escalated:
        return Colors.deepOrange;
    }
  }

  String _getPriorityText(TicketPriority priority) {
    switch (priority) {
      case TicketPriority.low:
        return 'Baja';
      case TicketPriority.medium:
        return 'Media';
      case TicketPriority.high:
        return 'Alta';
      case TicketPriority.critical:
        return 'Crítica';
      case TicketPriority.urgent:
        return 'Urgente';
    }
  }

  Color _getPriorityColor(TicketPriority priority) {
    switch (priority) {
      case TicketPriority.low:
        return Colors.green;
      case TicketPriority.medium:
        return Colors.orange;
      case TicketPriority.high:
        return Colors.red;
      case TicketPriority.critical:
        return Colors.red[900]!;
      case TicketPriority.urgent:
        return Colors.purple;
    }
  }

  String _getTypeText(TicketType type) {
    switch (type) {
      case TicketType.incident:
        return 'Incidente';
      case TicketType.request:
        return 'Solicitud';
      case TicketType.problem:
        return 'Problema';
      case TicketType.change:
        return 'Cambio';
      case TicketType.maintenance:
        return 'Mantenimiento';
      case TicketType.consultation:
        return 'Consulta';
      case TicketType.installation:
        return 'Instalación';
      case TicketType.configuration:
        return 'Configuración';
    }
  }

  String _getCategoryText(IncidentCategory category) {
    switch (category) {
      case IncidentCategory.hardware:
        return 'Hardware';
      case IncidentCategory.software:
        return 'Software';
      case IncidentCategory.network:
        return 'Red';
      case IncidentCategory.email:
        return 'Email';
      case IncidentCategory.phone:
        return 'Teléfono';
      case IncidentCategory.printer:
        return 'Impresora';
      case IncidentCategory.security:
        return 'Seguridad';
      case IncidentCategory.access:
        return 'Acceso';
      case IncidentCategory.data:
        return 'Datos';
      case IncidentCategory.backup:
        return 'Respaldo';
      case IncidentCategory.performance:
        return 'Rendimiento';
      case IncidentCategory.other:
        return 'Otro';
    }
  }
}
