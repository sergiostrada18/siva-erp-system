/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// ➕ Página de creación de tarea
/// 
/// Formulario completo para crear una nueva tarea con validaciones
/// y selección de asignados, fechas y prioridades.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Domain
import '../../domain/entities/task.dart';

// Presentation
import '../bloc/task_bloc.dart';
import '../widgets/task_priority_badge.dart';

/// Página para crear una nueva tarea
class CreateTaskPage extends StatefulWidget {
  const CreateTaskPage({super.key});

  @override
  State<CreateTaskPage> createState() => _CreateTaskPageState();
}

class _CreateTaskPageState extends State<CreateTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _departmentController = TextEditingController();
  final _tagsController = TextEditingController();
  
  DateTime? _selectedDueDate;
  DateTime? _selectedStartDate;
  TaskPriority _selectedPriority = TaskPriority.medium;
  String? _selectedAssignee;
  bool _requiresApproval = false;
  final List<String> _tags = [];
  
  // Datos mock para asignados (en producción vendrían del repositorio)
  final List<Map<String, String>> _availableUsers = [
    {'id': '1', 'name': 'Juan Pérez', 'department': 'IT'},
    {'id': '2', 'name': 'María García', 'department': 'RRHH'},
    {'id': '3', 'name': 'Carlos López', 'department': 'Logística'},
    {'id': '4', 'name': 'Ana Martínez', 'department': 'Finanzas'},
    {'id': '5', 'name': 'Luis Rodríguez', 'department': 'Operaciones'},
  ];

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
          
          if (state is TaskCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Tarea creada exitosamente'),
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
      title: const Text('Nueva Tarea'),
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
            // Información básica
            _buildBasicInfoSection(),
            const SizedBox(height: 24),
            
            // Asignación
            _buildAssignmentSection(),
            const SizedBox(height: 24),
            
            // Fechas
            _buildDatesSection(),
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
                hintText: 'Ingresa el título de la tarea',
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
                hintText: 'Describe los detalles de la tarea',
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
                hintText: 'Departamento responsable',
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
                  _selectedAssignee = value;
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
                      decoration: InputDecoration(
                        labelText: 'Vencimiento *',
                        border: const OutlineInputBorder(),
                        prefixIcon: const Icon(Icons.schedule),
                        errorText: _selectedDueDate == null ? 'Requerido' : null,
                      ),
                      child: Text(
                        _selectedDueDate != null
                            ? '${_selectedDueDate!.day}/${_selectedDueDate!.month}/${_selectedDueDate!.year}'
                            : 'Seleccionar fecha',
                        style: TextStyle(
                          color: _selectedDueDate != null
                              ? Theme.of(context).colorScheme.onSurface
                              : Theme.of(context).colorScheme.onSurfaceVariant,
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
                      hintText: 'Ej: urgente, mantenimiento, cliente',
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
                : const Text('CREAR TAREA'),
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
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (date != null) {
      setState(() {
        _selectedStartDate = date;
        
        // Si la fecha de vencimiento es anterior, ajustarla
        if (_selectedDueDate != null && _selectedDueDate!.isBefore(date)) {
          _selectedDueDate = date.add(const Duration(days: 1));
        }
      });
    }
  }

  /// Selecciona fecha de vencimiento
  Future<void> _selectDueDate(BuildContext context) async {
    final minDate = _selectedStartDate ?? DateTime.now();
    
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? minDate.add(const Duration(days: 1)),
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

  /// Guarda la tarea
  void _saveTask() {
    if (!_formKey.currentState!.validate() || _selectedDueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor completa todos los campos obligatorios'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Crear evento para el BLoC
    context.read<TaskBloc>().add(CreateTask(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      assignedTo: _selectedAssignee!,
      dueDate: _selectedDueDate!,
      priority: _selectedPriority,
      department: _departmentController.text.trim().isNotEmpty 
          ? _departmentController.text.trim() 
          : null,
      requiresApproval: _requiresApproval,
      tags: _tags,
    ));
  }
}
