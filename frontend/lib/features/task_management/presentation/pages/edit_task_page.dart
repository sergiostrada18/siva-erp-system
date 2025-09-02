/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// ✏️ Página de edición de tarea
/// 
/// Formulario para editar una tarea existente con validaciones
/// y carga de datos previos.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Domain
import '../../domain/entities/task.dart';

// Presentation
import '../bloc/task_bloc.dart';
import '../widgets/task_priority_badge.dart';
import '../widgets/task_status_indicator.dart';

/// Página para editar una tarea existente
class EditTaskPage extends StatefulWidget {
  final Task task;

  const EditTaskPage({
    super.key,
    required this.task,
  });

  @override
  State<EditTaskPage> createState() => _EditTaskPageState();
}

class _EditTaskPageState extends State<EditTaskPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _departmentController;
  final _tagsController = TextEditingController();
  
  late DateTime _selectedDueDate;
  DateTime? _selectedStartDate;
  late TaskPriority _selectedPriority;
  late TaskStatus _selectedStatus;
  late String _selectedAssignee;
  late bool _requiresApproval;
  late List<String> _tags;
  late int _progressPercentage;
  
  // Datos mock para asignados (en producción vendrían del repositorio)
  final List<Map<String, String>> _availableUsers = [
    {'id': '1', 'name': 'Juan Pérez', 'department': 'IT'},
    {'id': '2', 'name': 'María García', 'department': 'RRHH'},
    {'id': '3', 'name': 'Carlos López', 'department': 'Logística'},
    {'id': '4', 'name': 'Ana Martínez', 'department': 'Finanzas'},
    {'id': '5', 'name': 'Luis Rodríguez', 'department': 'Operaciones'},
  ];

  @override
  void initState() {
    super.initState();
    _initializeFormData();
  }

  /// Inicializa los datos del formulario con la tarea existente
  void _initializeFormData() {
    _titleController = TextEditingController(text: widget.task.title);
    _descriptionController = TextEditingController(text: widget.task.description ?? '');
    _departmentController = TextEditingController(text: widget.task.department ?? '');
    
    _selectedDueDate = widget.task.dueDate;
    _selectedStartDate = widget.task.startDate;
    _selectedPriority = widget.task.priority;
    _selectedStatus = widget.task.status;
    _selectedAssignee = widget.task.assignedTo;
    _requiresApproval = widget.task.requiresApproval;
    _tags = List<String>.from(widget.task.tags);
    _progressPercentage = widget.task.progressPercentage;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _departmentController.dispose();
    _tagsController.dispose();
    super.dispose();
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
              const SnackBar(
                content: Text('Tarea actualizada exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop(state.task);
          }
        },
        builder: (context, state) {
          return _buildForm(state is TaskLoading);
        },
      ),
    );
  }

  /// Construye la AppBar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Editar Tarea'),
      actions: [
        TextButton(
          onPressed: _saveTask,
          child: const Text('GUARDAR'),
        ),
      ],
    );
  }

  /// Construye el formulario principal
  Widget _buildForm(bool isLoading) {
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Estado actual
            _buildCurrentStatusSection(),
            const SizedBox(height: 24),
            
            // Información básica
            _buildBasicInfoSection(),
            const SizedBox(height: 24),
            
            // Asignación
            _buildAssignmentSection(),
            const SizedBox(height: 24),
            
            // Fechas
            _buildDatesSection(),
            const SizedBox(height: 24),
            
            // Estado y progreso
            _buildStatusProgressSection(),
            const SizedBox(height: 24),
            
            // Prioridad y configuración
            _buildPrioritySection(),
            const SizedBox(height: 24),
            
            // Etiquetas
            _buildTagsSection(),
            const SizedBox(height: 24),
            
            // Configuración adicional
            _buildAdditionalConfigSection(),
            const SizedBox(height: 32),
            
            // Botones de acción
            _buildActionButtons(isLoading),
          ],
        ),
      ),
    );
  }

  /// Sección de estado actual
  Widget _buildCurrentStatusSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estado Actual',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: TaskStatusIndicator(status: widget.task.status),
                ),
                const SizedBox(width: 16),
                TaskPriorityBadge(priority: widget.task.priority),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Información de fechas
            _buildInfoRow(
              'Creado',
              '${widget.task.createdAt.day}/${widget.task.createdAt.month}/${widget.task.createdAt.year}',
              Icons.calendar_today,
            ),
            
            _buildInfoRow(
              'Creado por',
              widget.task.createdByName ?? 'Usuario ${widget.task.createdBy}',
              Icons.person_outline,
            ),
            
            if (widget.task.completionDate != null)
              _buildInfoRow(
                'Completado',
                '${widget.task.completionDate!.day}/${widget.task.completionDate!.month}/${widget.task.completionDate!.year}',
                Icons.check_circle,
                color: Colors.green,
              ),
          ],
        ),
      ),
    );
  }

  /// Construye una fila de información
  Widget _buildInfoRow(String label, String value, IconData icon, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color ?? Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Text(
            '$label:',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Sección de información básica
  Widget _buildBasicInfoSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Información Básica',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            // Título
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Título *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El título es obligatorio';
                }
                if (value.trim().length < 3) {
                  return 'El título debe tener al menos 3 caracteres';
                }
                return null;
              },
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 16),
            
            // Descripción
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Descripción',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 16),
            
            // Departamento
            TextFormField(
              controller: _departmentController,
              decoration: const InputDecoration(
                labelText: 'Departamento',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.business),
              ),
              textCapitalization: TextCapitalization.words,
            ),
          ],
        ),
      ),
    );
  }

  /// Sección de asignación
  Widget _buildAssignmentSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Asignación',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            DropdownButtonFormField<String>(
              value: _selectedAssignee,
              decoration: const InputDecoration(
                labelText: 'Asignar a *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Debe asignar la tarea a alguien';
                }
                return null;
              },
              items: _availableUsers.map((user) {
                return DropdownMenuItem<String>(
                  value: user['id'],
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user['name']!),
                      Text(
                        user['department']!,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedAssignee = value!;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Sección de fechas
  Widget _buildDatesSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Fechas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                // Fecha de inicio
                Expanded(
                  child: InkWell(
                    onTap: () => _selectStartDate(context),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Fecha de inicio',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.calendar_today),
                      ),
                      child: Text(
                        _selectedStartDate != null
                            ? '${_selectedStartDate!.day}/${_selectedStartDate!.month}/${_selectedStartDate!.year}'
                            : 'Seleccionar fecha',
                        style: TextStyle(
                          color: _selectedStartDate != null
                              ? Theme.of(context).colorScheme.onSurface
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                
                // Fecha de vencimiento
                Expanded(
                  child: InkWell(
                    onTap: () => _selectDueDate(context),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Vencimiento *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.schedule),
                      ),
                      child: Text(
                        '${_selectedDueDate.day}/${_selectedDueDate.month}/${_selectedDueDate.year}',
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Sección de estado y progreso
  Widget _buildStatusProgressSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estado y Progreso',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            // Estado
            DropdownButtonFormField<TaskStatus>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Estado',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.flag),
              ),
              items: TaskStatus.values.map((status) {
                return DropdownMenuItem<TaskStatus>(
                  value: status,
                  child: Row(
                    children: [
                      TaskStatusIndicator(status: status, showLabel: false, size: 20),
                      const SizedBox(width: 12),
                      Text(status.displayName),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedStatus = value!;
                  
                  // Ajustar progreso automáticamente
                  switch (value) {
                    case TaskStatus.pending:
                      _progressPercentage = 0;
                      break;
                    case TaskStatus.inProgress:
                      if (_progressPercentage == 0) _progressPercentage = 25;
                      break;
                    case TaskStatus.completed:
                      _progressPercentage = 100;
                      break;
                    case TaskStatus.cancelled:
                      // Mantener progreso actual
                      break;
                    case TaskStatus.overdue:
                      // Mantener progreso actual
                      break;
                  }
                });
              },
            ),
            const SizedBox(height: 16),
            
            // Progreso
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progreso',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '$_progressPercentage%',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Slider(
                  value: _progressPercentage.toDouble(),
                  min: 0,
                  max: 100,
                  divisions: 20,
                  label: '$_progressPercentage%',
                  onChanged: _selectedStatus != TaskStatus.cancelled
                      ? (value) {
                          setState(() {
                            _progressPercentage = value.round();
                          });
                        }
                      : null,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Sección de prioridad
  Widget _buildPrioritySection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Prioridad',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: TaskPriority.values.map((priority) {
                final isSelected = _selectedPriority == priority;
                
                return ChoiceChip(
                  selected: isSelected,
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TaskPriorityBadge(priority: priority, compact: true),
                      const SizedBox(width: 8),
                      Text(priority.displayName),
                    ],
                  ),
                  onSelected: (selected) {
                    if (selected) {
                      setState(() {
                        _selectedPriority = priority;
                      });
                    }
                  },
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  /// Sección de etiquetas
  Widget _buildTagsSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Etiquetas',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _tagsController,
                    decoration: const InputDecoration(
                      labelText: 'Agregar etiqueta',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.label),
                    ),
                    onSubmitted: _addTag,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () => _addTag(_tagsController.text),
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ],
            ),
            
            if (_tags.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _tags.map((tag) => Chip(
                  label: Text(tag),
                  deleteIcon: const Icon(Icons.close, size: 18),
                  onDeleted: () => _removeTag(tag),
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                  labelStyle: TextStyle(
                    color: Theme.of(context).colorScheme.onPrimaryContainer,
                  ),
                )).toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// Sección de configuración adicional
  Widget _buildAdditionalConfigSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Configuración Adicional',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            
            SwitchListTile(
              title: const Text('Requiere Aprobación'),
              subtitle: const Text('La tarea necesitará aprobación antes de ser marcada como completada'),
              value: _requiresApproval,
              onChanged: (value) {
                setState(() {
                  _requiresApproval = value;
                });
              },
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  /// Botones de acción
  Widget _buildActionButtons(bool isLoading) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: isLoading ? null : () => Navigator.of(context).pop(),
            child: const Text('CANCELAR'),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton(
            onPressed: isLoading ? null : _saveTask,
            child: isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('GUARDAR CAMBIOS'),
          ),
        ),
      ],
    );
  }

  // ========================================
  // MÉTODOS DE ACCIÓN
  // ========================================

  /// Selecciona fecha de inicio
  Future<void> _selectStartDate(BuildContext context) async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedStartDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: _selectedDueDate.subtract(const Duration(days: 1)),
    );
    
    if (date != null) {
      setState(() {
        _selectedStartDate = date;
      });
    }
  }

  /// Selecciona fecha de vencimiento
  Future<void> _selectDueDate(BuildContext context) async {
    final minDate = _selectedStartDate ?? DateTime.now();
    
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate,
      firstDate: minDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() {
        _selectedDueDate = date;
      });
    }
  }

  /// Agrega una etiqueta
  void _addTag(String tag) {
    final trimmedTag = tag.trim().toLowerCase();
    
    if (trimmedTag.isNotEmpty && !_tags.contains(trimmedTag)) {
      setState(() {
        _tags.add(trimmedTag);
        _tagsController.clear();
      });
    }
  }

  /// Remueve una etiqueta
  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
  }

  /// Guarda los cambios de la tarea
  void _saveTask() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Crear tarea actualizada
    final updatedTask = widget.task.copyWith(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim().isNotEmpty 
          ? _descriptionController.text.trim() 
          : null,
      assignedTo: _selectedAssignee,
      department: _departmentController.text.trim().isNotEmpty 
          ? _departmentController.text.trim() 
          : null,
      dueDate: _selectedDueDate,
      startDate: _selectedStartDate,
      status: _selectedStatus,
      priority: _selectedPriority,
      progressPercentage: _progressPercentage,
      requiresApproval: _requiresApproval,
      tags: _tags,
      updatedAt: DateTime.now(),
    );

    // Enviar evento al BLoC
    context.read<TaskBloc>().add(UpdateTask(task: updatedTask));
  }
}
