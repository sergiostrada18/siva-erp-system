/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// 📋 Página de lista de tareas
/// 
/// Muestra la lista de tareas del usuario con funcionalidades de filtrado,
/// búsqueda y navegación siguiendo Material Design 3.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Core
import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';

// Domain
import '../../domain/entities/task.dart';

// Presentation
import '../bloc/task_bloc.dart';
import '../widgets/task_card.dart';
import '../widgets/task_filters.dart';
import '../widgets/task_search_delegate.dart';

/// Página principal de lista de tareas
class TaskListPage extends StatefulWidget {
  const TaskListPage({super.key});

  @override
  State<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends State<TaskListPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  
  // Estado de filtros
  TaskStatus? _selectedStatus;
  TaskPriority? _selectedPriority;
  bool _showFilters = false;

  @override
  void initState() {
    super.initState();
    _setupScrollListener();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  /// Configura el listener para scroll infinito
  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        // Cargar más tareas cuando se acerca al final
        context.read<TaskBloc>().add(const LoadMyTasks());
      }
    });
  }

  /// Aplica filtros a las tareas
  void _applyFilters() {
    context.read<TaskBloc>().add(FilterTasks(
      status: _selectedStatus,
      priority: _selectedPriority,
      searchText: _searchController.text.isNotEmpty 
          ? _searchController.text 
          : null,
    ));
  }

  /// Limpia todos los filtros
  void _clearFilters() {
    setState(() {
      _selectedStatus = null;
      _selectedPriority = null;
      _searchController.clear();
    });
    context.read<TaskBloc>().add(const ClearFilters());
  }

  /// Muestra el diálogo de creación de tarea
  void _showCreateTaskDialog() {
    AppRouter.navigateTo(context, AppRouter.createTask);
  }

  /// Refresca la lista de tareas
  Future<void> _refreshTasks() async {
    context.read<TaskBloc>().add(const RefreshTasks());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildBody(),
      floatingActionButton: _buildFAB(),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  /// Construye la AppBar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Mis Tareas'),
      elevation: 0,
      actions: [
        // Botón de búsqueda
        IconButton(
          icon: const Icon(Icons.search),
          onPressed: () {
            showSearch(
              context: context,
              delegate: TaskSearchDelegate(),
            );
          },
          tooltip: 'Buscar tareas',
        ),
        
        // Botón de filtros
        IconButton(
          icon: Badge(
            isLabelVisible: _selectedStatus != null || _selectedPriority != null,
            child: const Icon(Icons.filter_list),
          ),
          onPressed: () {
            setState(() {
              _showFilters = !_showFilters;
            });
          },
          tooltip: 'Filtros',
        ),
        
        // Menú de opciones
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert),
          onSelected: (value) {
            switch (value) {
              case 'dashboard':
                AppRouter.navigateToTaskDashboard(context);
                break;
              case 'refresh':
                _refreshTasks();
                break;
              case 'export':
                _showExportDialog();
                break;
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'dashboard',
              child: ListTile(
                leading: Icon(Icons.dashboard),
                title: Text('Dashboard'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'refresh',
              child: ListTile(
                leading: Icon(Icons.refresh),
                title: Text('Actualizar'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
            const PopupMenuItem(
              value: 'export',
              child: ListTile(
                leading: Icon(Icons.download),
                title: Text('Exportar'),
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Construye el cuerpo principal
  Widget _buildBody() {
    return Column(
      children: [
        // Panel de filtros (si está activo)
        if (_showFilters) _buildFiltersPanel(),
        
        // Lista de tareas
        Expanded(
          child: BlocConsumer<TaskBloc, TaskState>(
            listener: (context, state) {
              if (state is TaskError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Theme.of(context).colorScheme.error,
                    action: SnackBarAction(
                      label: 'Reintentar',
                      onPressed: _refreshTasks,
                    ),
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is TaskLoading) {
                return _buildLoadingIndicator();
              }
              
              if (state is TasksLoaded) {
                return _buildTasksList(state.tasks);
              }
              
              if (state is TasksFiltered) {
                return _buildTasksList(state.tasks);
              }
              
              if (state is TaskError) {
                return _buildErrorState(state);
              }
              
              return _buildEmptyState();
            },
          ),
        ),
      ],
    );
  }

  /// Construye el panel de filtros
  Widget _buildFiltersPanel() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.standardMargin),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        border: Border(
          bottom: BorderSide(
            color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
          ),
        ),
      ),
      child: TaskFilters(
        selectedStatus: _selectedStatus,
        selectedPriority: _selectedPriority,
        onStatusChanged: (status) {
          setState(() {
            _selectedStatus = status;
          });
          _applyFilters();
        },
        onPriorityChanged: (priority) {
          setState(() {
            _selectedPriority = priority;
          });
          _applyFilters();
        },
        onClearFilters: _clearFilters,
      ),
    );
  }

  /// Construye la lista de tareas
  Widget _buildTasksList(List<Task> tasks) {
    if (tasks.isEmpty) {
      return _buildEmptyState();
    }

    return RefreshIndicator(
      onRefresh: _refreshTasks,
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(AppConstants.standardMargin),
        itemCount: tasks.length,
        itemBuilder: (context, index) {
          final task = tasks[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: AppConstants.smallMargin),
            child: TaskCard(
              task: task,
              onTap: () => _navigateToTaskDetail(task),
              onStatusChanged: (status) => _updateTaskStatus(task, status),
              onEdit: () => _navigateToEditTask(task),
              onDelete: () => _showDeleteConfirmation(task),
            ),
          );
        },
      ),
    );
  }

  /// Construye el indicador de carga
  Widget _buildLoadingIndicator() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: AppConstants.standardMargin),
          Text('Cargando tareas...'),
        ],
      ),
    );
  }

  /// Construye el estado vacío
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.task_outlined,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: AppConstants.standardMargin),
          Text(
            'No hay tareas',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppConstants.smallMargin),
          Text(
            'Crea tu primera tarea para comenzar',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.largeMargin),
          ElevatedButton.icon(
            onPressed: _showCreateTaskDialog,
            icon: const Icon(Icons.add),
            label: const Text('Crear Tarea'),
          ),
        ],
      ),
    );
  }

  /// Construye el estado de error
  Widget _buildErrorState(TaskError state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: AppConstants.standardMargin),
          Text(
            'Error al cargar tareas',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Theme.of(context).colorScheme.error,
            ),
          ),
          const SizedBox(height: AppConstants.smallMargin),
          Text(
            state.message,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.largeMargin),
          ElevatedButton.icon(
            onPressed: _refreshTasks,
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  /// Construye el FAB
  Widget _buildFAB() {
    return FloatingActionButton(
      onPressed: _showCreateTaskDialog,
      tooltip: 'Crear nueva tarea',
      child: const Icon(Icons.add),
    );
  }

  /// Construye la navegación inferior
  Widget _buildBottomNav() {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: 0, // Tasks está seleccionado
      onTap: (index) {
        switch (index) {
          case 0:
            // Ya estamos en Tasks
            break;
          case 1:
            AppRouter.navigateToTaskDashboard(context);
            break;
          case 2:
            AppRouter.navigateToHSEDashboard(context);
            break;
          case 3:
            // Navigator.pushNamed(context, '/profile');
            break;
        }
      },
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.list),
          label: 'Tareas',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.security),
          label: 'HSE',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ],
    );
  }

  // ========================================
  // MÉTODOS DE NAVEGACIÓN Y ACCIONES
  // ========================================

  /// Navega al detalle de la tarea
  void _navigateToTaskDetail(Task task) {
    AppRouter.navigateToTaskDetail(context, task.id);
  }

  /// Navega a editar la tarea
  void _navigateToEditTask(Task task) {
    AppRouter.navigateToEditTask(context, task.id);
  }

  /// Actualiza el estado de una tarea
  void _updateTaskStatus(Task task, TaskStatus status) {
    context.read<TaskBloc>().add(UpdateTaskProgress(
      taskId: task.id,
      progressPercentage: status == TaskStatus.completed ? 100 : 0,
    ));
  }

  /// Muestra confirmación de eliminación
  void _showDeleteConfirmation(Task task) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Tarea'),
        content: Text('¿Estás seguro de que deseas eliminar "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<TaskBloc>().add(DeleteTask(taskId: task.id));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  /// Muestra diálogo de exportación
  void _showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exportar Tareas'),
        content: const Text('Selecciona el formato de exportación:'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<TaskBloc>().add(const ExportTasks(format: 'excel'));
            },
            child: const Text('Excel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              context.read<TaskBloc>().add(const ExportTasks(format: 'pdf'));
            },
            child: const Text('PDF'),
          ),
        ],
      ),
    );
  }
}
