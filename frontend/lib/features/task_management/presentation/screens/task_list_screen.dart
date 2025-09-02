import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/task_bloc.dart';
import '../../domain/entities/task.dart';
import '../widgets/task_card.dart';
import '../widgets/task_filter_bottom_sheet.dart';
import '../widgets/task_search_delegate.dart';
import 'task_detail_screen.dart';
import 'task_creation_screen.dart';

/// Pantalla principal de lista de tareas
class TaskListScreen extends StatefulWidget {
  const TaskListScreen({Key? key}) : super(key: key);

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  TaskStatus? _selectedStatus;
  TaskPriority? _selectedPriority;
  String? _searchQuery;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    
    // Cargar tareas iniciales
    context.read<TaskBloc>().add(const LoadMyTasks());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Tareas'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: 'Todas'),
            Tab(icon: Icon(Icons.pending), text: 'Pendientes'),
            Tab(icon: Icon(Icons.play_arrow), text: 'En Progreso'),
            Tab(icon: Icon(Icons.warning), text: 'Vencidas'),
          ],
          onTap: (index) => _onTabChanged(index),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _showSearch(context),
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () => _showFilterBottomSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => _refreshTasks(),
          ),
        ],
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildTaskList(null), // Todas
          _buildTaskList(TaskStatus.pending), // Pendientes
          _buildTaskList(TaskStatus.inProgress), // En progreso
          _buildOverdueTaskList(), // Vencidas
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToCreateTask(context),
        child: const Icon(Icons.add),
        tooltip: 'Crear Nueva Tarea',
      ),
    );
  }

  Widget _buildTaskList(TaskStatus? status) {
    return BlocConsumer<TaskBloc, TaskState>(
      listener: (context, state) {
        if (state is TaskError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
              action: SnackBarAction(
                label: 'Reintentar',
                onPressed: () => _loadTasks(status),
              ),
            ),
          );
        } else if (state is TaskCreated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tarea creada exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          _refreshTasks();
        } else if (state is TaskUpdated) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Tarea actualizada exitosamente'),
              backgroundColor: Colors.green,
            ),
          );
          _refreshTasks();
        }
      },
      builder: (context, state) {
        if (state is TaskLoading) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        
        if (state is TasksLoaded || state is TasksFiltered) {
          final tasks = state is TasksLoaded ? state.tasks : (state as TasksFiltered).tasks;
          final filteredTasks = _filterTasksByStatus(tasks, status);
          
          if (filteredTasks.isEmpty) {
            return _buildEmptyState(status);
          }
          
          return RefreshIndicator(
            onRefresh: () async => _refreshTasks(),
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: filteredTasks.length,
              itemBuilder: (context, index) {
                final task = filteredTasks[index];
                return TaskCard(
                  task: task,
                  onTap: () => _navigateToTaskDetail(context, task),
                  onProgressUpdate: (progress) => _updateTaskProgress(task.id, progress),
                  onStatusChange: (newStatus) => _updateTaskStatus(task.id, newStatus),
                  onEscalate: () => _escalateTask(task),
                );
              },
            ),
          );
        }
        
        return _buildEmptyState(status);
      },
    );
  }

  Widget _buildOverdueTaskList() {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        if (state is TaskLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        
        if (state is OverdueTasksLoaded) {
          if (state.tasks.isEmpty) {
            return _buildEmptyState(TaskStatus.overdue);
          }
          
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.tasks.length,
            itemBuilder: (context, index) {
              final task = state.tasks[index];
              return TaskCard(
                task: task,
                isOverdue: true,
                onTap: () => _navigateToTaskDetail(context, task),
                onProgressUpdate: (progress) => _updateTaskProgress(task.id, progress),
                onStatusChange: (newStatus) => _updateTaskStatus(task.id, newStatus),
                onEscalate: () => _escalateTask(task),
              );
            },
          );
        }
        
        return _buildEmptyState(TaskStatus.overdue);
      },
    );
  }

  Widget _buildEmptyState(TaskStatus? status) {
    String message;
    IconData icon;
    
    switch (status) {
      case TaskStatus.pending:
        message = 'No tienes tareas pendientes';
        icon = Icons.check_circle_outline;
        break;
      case TaskStatus.inProgress:
        message = 'No tienes tareas en progreso';
        icon = Icons.play_circle_outline;
        break;
      case TaskStatus.overdue:
        message = 'No tienes tareas vencidas';
        icon = Icons.schedule;
        break;
      default:
        message = 'No tienes tareas asignadas';
        icon = Icons.assignment;
    }
    
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Crea una nueva tarea o actualiza los filtros',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () => _navigateToCreateTask(context),
            icon: const Icon(Icons.add),
            label: const Text('Crear Tarea'),
          ),
        ],
      ),
    );
  }

  List<Task> _filterTasksByStatus(List<Task> tasks, TaskStatus? status) {
    if (status == null) return tasks;
    return tasks.where((task) => task.status == status).toList();
  }

  void _onTabChanged(int index) {
    switch (index) {
      case 0:
        context.read<TaskBloc>().add(const LoadMyTasks());
        break;
      case 1:
        context.read<TaskBloc>().add(const LoadMyTasks(status: TaskStatus.pending));
        break;
      case 2:
        context.read<TaskBloc>().add(const LoadMyTasks(status: TaskStatus.inProgress));
        break;
      case 3:
        context.read<TaskBloc>().add(const LoadOverdueTasks());
        break;
    }
  }

  void _loadTasks(TaskStatus? status) {
    if (status == TaskStatus.overdue) {
      context.read<TaskBloc>().add(const LoadOverdueTasks());
    } else {
      context.read<TaskBloc>().add(LoadMyTasks(status: status));
    }
  }

  void _refreshTasks() {
    context.read<TaskBloc>().add(const RefreshTasks());
    _onTabChanged(_tabController.index);
  }

  void _showSearch(BuildContext context) {
    showSearch(
      context: context,
      delegate: TaskSearchDelegate(
        tasks: _getCurrentTasks(),
        onTaskSelected: (task) => _navigateToTaskDetail(context, task),
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => TaskFilterBottomSheet(
        currentStatus: _selectedStatus,
        currentPriority: _selectedPriority,
        onFiltersApplied: (status, priority) {
          setState(() {
            _selectedStatus = status;
            _selectedPriority = priority;
          });
          
          context.read<TaskBloc>().add(FilterTasks(
            status: status,
            priority: priority,
          ));
        },
        onFiltersCleared: () {
          setState(() {
            _selectedStatus = null;
            _selectedPriority = null;
          });
          _refreshTasks();
        },
      ),
    );
  }

  List<Task> _getCurrentTasks() {
    final state = context.read<TaskBloc>().state;
    if (state is TasksLoaded) return state.tasks;
    if (state is TasksFiltered) return state.tasks;
    if (state is OverdueTasksLoaded) return state.tasks;
    return [];
  }

  void _navigateToTaskDetail(BuildContext context, Task task) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => TaskDetailScreen(task: task),
      ),
    );
  }

  void _navigateToCreateTask(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const TaskCreationScreen(),
      ),
    );
  }

  void _updateTaskProgress(String taskId, int progress) {
    context.read<TaskBloc>().add(UpdateTaskProgress(
      taskId: taskId,
      progressPercentage: progress,
    ));
  }

  void _updateTaskStatus(String taskId, TaskStatus status) {
    // Por ahora, usar updateProgress para cambiar estado
    final progress = status == TaskStatus.completed ? 100 : 0;
    context.read<TaskBloc>().add(UpdateTaskProgress(
      taskId: taskId,
      progressPercentage: progress,
    ));
  }

  void _escalateTask(Task task) {
    showDialog(
      context: context,
      builder: (context) => _EscalationDialog(
        task: task,
        onEscalate: (reason) {
          context.read<TaskBloc>().add(EscalateTask(
            taskId: task.id,
            reason: reason,
          ));
        },
      ),
    );
  }
}

class _EscalationDialog extends StatefulWidget {
  final Task task;
  final Function(String reason) onEscalate;

  const _EscalationDialog({
    Key? key,
    required this.task,
    required this.onEscalate,
  }) : super(key: key);

  @override
  State<_EscalationDialog> createState() => _EscalationDialogState();
}

class _EscalationDialogState extends State<_EscalationDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Escalar Tarea'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tarea: ${widget.task.title}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          const Text('Motivo de la escalación:'),
          const SizedBox(height: 8),
          TextField(
            controller: _reasonController,
            maxLines: 3,
            decoration: const InputDecoration(
              hintText: 'Describe el motivo para escalar esta tarea...',
              border: OutlineInputBorder(),
            ),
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
            if (_reasonController.text.trim().isNotEmpty) {
              widget.onEscalate(_reasonController.text.trim());
              Navigator.of(context).pop();
            }
          },
          child: const Text('Escalar'),
        ),
      ],
    );
  }
}
