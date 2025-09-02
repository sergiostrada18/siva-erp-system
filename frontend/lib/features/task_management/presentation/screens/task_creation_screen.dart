import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/task_bloc.dart';
import '../../domain/entities/task.dart';

/// Pantalla para crear nuevas tareas
class TaskCreationScreen extends StatefulWidget {
  const TaskCreationScreen({Key? key}) : super(key: key);

  @override
  State<TaskCreationScreen> createState() => _TaskCreationScreenState();
}

class _TaskCreationScreenState extends State<TaskCreationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _assignedToController = TextEditingController();
  final _departmentController = TextEditingController();
  
  DateTime? _selectedDueDate;
  TaskPriority _selectedPriority = TaskPriority.medium;
  bool _requiresApproval = false;
  final List<String> _tags = [];
  final _tagController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _assignedToController.dispose();
    _departmentController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nueva Tarea'),
        actions: [
          TextButton(
            onPressed: _canSave() ? _saveTask : null,
            child: const Text(
              'GUARDAR',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: BlocListener<TaskBloc, TaskState>(
        listener: (context, state) {
          if (state is TaskCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Tarea creada exitosamente'),
                backgroundColor: Colors.green,
              ),
            );
            Navigator.of(context).pop();
          } else if (state is TaskError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Título
              _buildSectionTitle('Información Básica'),
              const SizedBox(height: 16),
              
              _buildTitleField(),
              const SizedBox(height: 16),
              
              _buildDescriptionField(),
              const SizedBox(height: 24),
              
              // Asignación
              _buildSectionTitle('Asignación'),
              const SizedBox(height: 16),
              
              _buildAssignedToField(),
              const SizedBox(height: 16),
              
              _buildDepartmentField(),
              const SizedBox(height: 24),
              
              // Configuración
              _buildSectionTitle('Configuración'),
              const SizedBox(height: 16),
              
              _buildDueDateField(),
              const SizedBox(height: 16),
              
              _buildPriorityField(),
              const SizedBox(height: 16),
              
              _buildApprovalField(),
              const SizedBox(height: 24),
              
              // Tags
              _buildSectionTitle('Etiquetas'),
              const SizedBox(height: 16),
              
              _buildTagsField(),
              const SizedBox(height: 16),
              
              _buildTagsList(),
              const SizedBox(height: 32),
              
              // Botón de guardar
              _buildSaveButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: Colors.grey[800],
      ),
    );
  }

  Widget _buildTitleField() {
    return TextFormField(
      controller: _titleController,
      decoration: const InputDecoration(
        labelText: 'Título de la tarea *',
        hintText: 'Ej: Revisar documentos de proyecto',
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
      onChanged: (value) => setState(() {}),
    );
  }

  Widget _buildDescriptionField() {
    return TextFormField(
      controller: _descriptionController,
      decoration: const InputDecoration(
        labelText: 'Descripción',
        hintText: 'Describe los detalles de la tarea...',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.description),
        alignLabelWithHint: true,
      ),
      maxLines: 4,
      validator: (value) {
        if (value != null && value.trim().isNotEmpty && value.trim().length < 10) {
          return 'La descripción debe tener al menos 10 caracteres';
        }
        return null;
      },
    );
  }

  Widget _buildAssignedToField() {
    return TextFormField(
      controller: _assignedToController,
      decoration: const InputDecoration(
        labelText: 'Asignado a *',
        hintText: 'Email del usuario asignado',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person),
      ),
      keyboardType: TextInputType.emailAddress,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'El usuario asignado es obligatorio';
        }
        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
          return 'Ingresa un email válido';
        }
        return null;
      },
      onChanged: (value) => setState(() {}),
    );
  }

  Widget _buildDepartmentField() {
    return TextFormField(
      controller: _departmentController,
      decoration: const InputDecoration(
        labelText: 'Departamento',
        hintText: 'Ej: Desarrollo, Ventas, RRHH',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.business),
      ),
    );
  }

  Widget _buildDueDateField() {
    return InkWell(
      onTap: _selectDueDate,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Fecha de vencimiento *',
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.calendar_today),
          suffixIcon: _selectedDueDate != null
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => setState(() => _selectedDueDate = null),
                )
              : null,
          errorText: _selectedDueDate == null ? 'Selecciona una fecha' : null,
        ),
        child: Text(
          _selectedDueDate != null
              ? _formatDate(_selectedDueDate!)
              : 'Seleccionar fecha',
          style: TextStyle(
            color: _selectedDueDate != null 
                ? Theme.of(context).textTheme.bodyLarge?.color
                : Colors.grey[600],
          ),
        ),
      ),
    );
  }

  Widget _buildPriorityField() {
    return DropdownButtonFormField<TaskPriority>(
      value: _selectedPriority,
      decoration: const InputDecoration(
        labelText: 'Prioridad',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.priority_high),
      ),
      items: TaskPriority.values.map((priority) {
        return DropdownMenuItem(
          value: priority,
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getPriorityColor(priority),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(priority.displayName),
            ],
          ),
        );
      }).toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() => _selectedPriority = value);
        }
      },
    );
  }

  Widget _buildApprovalField() {
    return Row(
      children: [
        Checkbox(
          value: _requiresApproval,
          onChanged: (value) {
            setState(() => _requiresApproval = value ?? false);
          },
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Requiere aprobación',
                style: TextStyle(fontWeight: FontWeight.w500),
              ),
              Text(
                'La tarea necesitará ser aprobada antes de ser completada',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTagsField() {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _tagController,
            decoration: const InputDecoration(
              labelText: 'Agregar etiqueta',
              hintText: 'Ej: urgente, cliente-vip',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.label),
            ),
            onFieldSubmitted: _addTag,
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: () => _addTag(_tagController.text),
          icon: const Icon(Icons.add),
          style: IconButton.styleFrom(
            backgroundColor: Theme.of(context).primaryColor,
            foregroundColor: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildTagsList() {
    if (_tags.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[300]!),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.label_outline, color: Colors.grey[400]),
            const SizedBox(width: 8),
            Text(
              'No hay etiquetas agregadas',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: _tags.map((tag) {
        return Chip(
          label: Text(tag),
          deleteIcon: const Icon(Icons.close, size: 18),
          onDeleted: () => _removeTag(tag),
          backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
          side: BorderSide(color: Theme.of(context).primaryColor.withOpacity(0.3)),
        );
      }).toList(),
    );
  }

  Widget _buildSaveButton() {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        final isLoading = state is TaskLoading;
        
        return ElevatedButton(
          onPressed: (isLoading || !_canSave()) ? null : _saveTask,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text(
                  'CREAR TAREA',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
        );
      },
    );
  }

  bool _canSave() {
    return _titleController.text.trim().isNotEmpty &&
           _assignedToController.text.trim().isNotEmpty &&
           _selectedDueDate != null;
  }

  void _selectDueDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Seleccionar fecha de vencimiento',
      cancelText: 'Cancelar',
      confirmText: 'Aceptar',
    );
    
    if (date != null) {
      setState(() => _selectedDueDate = date);
    }
  }

  void _addTag(String tag) {
    final trimmedTag = tag.trim().toLowerCase();
    if (trimmedTag.isNotEmpty && !_tags.contains(trimmedTag)) {
      setState(() {
        _tags.add(trimmedTag);
        _tagController.clear();
      });
    }
  }

  void _removeTag(String tag) {
    setState(() => _tags.remove(tag));
  }

  void _saveTask() {
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedDueDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Selecciona una fecha de vencimiento'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      context.read<TaskBloc>().add(CreateTask(
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        assignedTo: _assignedToController.text.trim(),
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

  String _formatDate(DateTime date) {
    final months = [
      'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
      'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
    ];
    
    return '${date.day} de ${months[date.month - 1]} ${date.year}';
  }
}
