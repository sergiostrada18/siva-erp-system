/// 🏗️ CLEAN ARCHITECTURE - Presentation Layer
/// 📊 Dashboard de gestión de tareas
/// 
/// Panel principal con métricas, resúmenes y acceso rápido
/// a las funcionalidades de gestión de tareas.

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

// Domain
import '../../domain/entities/task.dart';

// Presentation
import '../bloc/task_bloc.dart';
import '../widgets/task_status_indicator.dart';
import '../widgets/task_priority_badge.dart';

/// Dashboard principal de gestión de tareas
class TaskDashboardPage extends StatefulWidget {
  const TaskDashboardPage({super.key});

  @override
  State<TaskDashboardPage> createState() => _TaskDashboardPageState();
}

class _TaskDashboardPageState extends State<TaskDashboardPage> {
  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  /// Carga los datos del dashboard
  void _loadDashboardData() {
    context.read<TaskBloc>().add(const LoadDashboardMetrics());
    context.read<TaskBloc>().add(const LoadMyTasks());
    context.read<TaskBloc>().add(const LoadOverdueTasks());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: RefreshIndicator(
        onRefresh: () async => _loadDashboardData(),
        child: BlocBuilder<TaskBloc, TaskState>(
          builder: (context, state) {
            if (state is TaskLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            
            return _buildDashboard();
          },
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  /// Construye la AppBar
  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text('Dashboard de Tareas'),
      actions: [
        IconButton(
          onPressed: () => _navigateToAllTasks(),
          icon: const Icon(Icons.list),
          tooltip: 'Ver todas las tareas',
        ),
        IconButton(
          onPressed: _loadDashboardData,
          icon: const Icon(Icons.refresh),
          tooltip: 'Actualizar',
        ),
      ],
    );
  }

  /// Construye el dashboard principal
  Widget _buildDashboard() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Métricas principales
          _buildMetricsSection(),
          const SizedBox(height: 24),
          
          // Tareas críticas
          _buildCriticalTasksSection(),
          const SizedBox(height: 24),
          
          // Resumen por estado
          _buildStatusSummarySection(),
          const SizedBox(height: 24),
          
          // Acciones rápidas
          _buildQuickActionsSection(),
          const SizedBox(height: 24),
          
          // Tareas recientes
          _buildRecentTasksSection(),
        ],
      ),
    );
  }

  /// Sección de métricas principales
  Widget _buildMetricsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Resumen General',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.5,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          children: [
            _buildMetricCard(
              'Mis Tareas',
              '12',
              Icons.assignment_ind,
              Colors.blue,
              onTap: () => _navigateToMyTasks(),
            ),
            _buildMetricCard(
              'Vencidas',
              '3',
              Icons.warning,
              Colors.red,
              onTap: () => _navigateToOverdueTasks(),
            ),
            _buildMetricCard(
              'En Progreso',
              '8',
              Icons.play_circle_outline,
              Colors.orange,
              onTap: () => _navigateToInProgressTasks(),
            ),
            _buildMetricCard(
              'Completadas',
              '24',
              Icons.check_circle,
              Colors.green,
              onTap: () => _navigateToCompletedTasks(),
            ),
          ],
        ),
      ],
    );
  }

  /// Construye una tarjeta de métrica
  Widget _buildMetricCard(
    String title,
    String value,
    IconData icon,
    Color color, {
    VoidCallback? onTap,
  }) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 32,
                color: color,
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Sección de tareas críticas
  Widget _buildCriticalTasksSection() {
    // Mock data - en producción vendría del BLoC
    final criticalTasks = [
      _MockTask(
        id: '1',
        title: 'Reparación sistema crítico',
        dueDate: DateTime.now().add(const Duration(hours: 2)),
        priority: TaskPriority.critical,
        status: TaskStatus.inProgress,
      ),
      _MockTask(
        id: '2',
        title: 'Revisión seguridad servidor',
        dueDate: DateTime.now().add(const Duration(days: 1)),
        priority: TaskPriority.high,
        status: TaskStatus.pending,
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Tareas Críticas',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => _navigateToCriticalTasks(),
              child: const Text('Ver todas'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        if (criticalTasks.isEmpty)
          _buildEmptyState('No hay tareas críticas', Icons.verified)
        else
          ...criticalTasks.map((task) => _buildCriticalTaskCard(task)),
      ],
    );
  }

  /// Construye una tarjeta de tarea crítica
  Widget _buildCriticalTaskCard(_MockTask task) {
    final isOverdue = task.dueDate.isBefore(DateTime.now());
    
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: isOverdue 
          ? Colors.red.withOpacity(0.1)
          : Theme.of(context).colorScheme.surface,
      child: ListTile(
        leading: TaskPriorityBadge(priority: task.priority, compact: true),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: isOverdue ? Colors.red.shade700 : null,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TaskStatusIndicator(status: task.status),
            const SizedBox(height: 4),
            Text(
              'Vence: ${_formatDueDate(task.dueDate)}',
              style: TextStyle(
                color: isOverdue ? Colors.red.shade700 : null,
                fontWeight: isOverdue ? FontWeight.w600 : null,
              ),
            ),
          ],
        ),
        trailing: Icon(
          isOverdue ? Icons.warning : Icons.schedule,
          color: isOverdue ? Colors.red : Colors.orange,
        ),
        onTap: () => _navigateToTaskDetail(task.id),
      ),
    );
  }

  /// Sección de resumen por estado
  Widget _buildStatusSummarySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Distribución por Estado',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        
        Row(
          children: [
            Expanded(
              child: _buildStatusCard(TaskStatus.pending, 5),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatusCard(TaskStatus.inProgress, 8),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildStatusCard(TaskStatus.completed, 24),
            ),
          ],
        ),
      ],
    );
  }

  /// Construye una tarjeta de estado
  Widget _buildStatusCard(TaskStatus status, int count) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TaskStatusIndicator(status: status, showLabel: false, size: 32),
            const SizedBox(height: 8),
            Text(
              count.toString(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              status.displayName,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  /// Sección de acciones rápidas
  Widget _buildQuickActionsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Acciones Rápidas',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          childAspectRatio: 1.2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          children: [
            _buildActionCard(
              'Nueva Tarea',
              Icons.add_task,
              Colors.blue,
              () => _navigateToCreateTask(),
            ),
            _buildActionCard(
              'Mis Tareas',
              Icons.assignment_ind,
              Colors.green,
              () => _navigateToMyTasks(),
            ),
            _buildActionCard(
              'Reportes',
              Icons.analytics,
              Colors.purple,
              () => _navigateToReports(),
            ),
          ],
        ),
      ],
    );
  }

  /// Construye una tarjeta de acción
  Widget _buildActionCard(
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 32, color: color),
              const SizedBox(height: 8),
              Text(
                title,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Sección de tareas recientes
  Widget _buildRecentTasksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Actividad Reciente',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => _navigateToAllTasks(),
              child: const Text('Ver todas'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        
        _buildRecentActivityList(),
      ],
    );
  }

  /// Construye la lista de actividad reciente
  Widget _buildRecentActivityList() {
    // Mock data - en producción vendría del BLoC
    final recentTasks = [
      _MockRecentActivity(
        'Tarea "Mantenimiento servidor" completada',
        DateTime.now().subtract(const Duration(minutes: 30)),
        Icons.check_circle,
        Colors.green,
      ),
      _MockRecentActivity(
        'Nueva tarea "Actualizar documentación" asignada',
        DateTime.now().subtract(const Duration(hours: 2)),
        Icons.assignment,
        Colors.blue,
      ),
      _MockRecentActivity(
        'Tarea "Revisión seguridad" escalada',
        DateTime.now().subtract(const Duration(hours: 4)),
        Icons.trending_up,
        Colors.orange,
      ),
    ];

    return Column(
      children: recentTasks.map((activity) => _buildActivityItem(activity)).toList(),
    );
  }

  /// Construye un elemento de actividad
  Widget _buildActivityItem(_MockRecentActivity activity) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: activity.color.withOpacity(0.1),
        child: Icon(activity.icon, color: activity.color),
      ),
      title: Text(activity.description),
      subtitle: Text(_formatTimeAgo(activity.timestamp)),
      contentPadding: EdgeInsets.zero,
    );
  }

  /// Estado vacío genérico
  Widget _buildEmptyState(String message, IconData icon) {
    return Center(
      child: Column(
        children: [
          Icon(
            icon,
            size: 64,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  /// Construye el FAB
  Widget _buildFAB() {
    return FloatingActionButton.extended(
      onPressed: () => _navigateToCreateTask(),
      icon: const Icon(Icons.add),
      label: const Text('Nueva Tarea'),
    );
  }

  // ========================================
  // MÉTODOS DE NAVEGACIÓN
  // ========================================

  void _navigateToCreateTask() {
    context.go('/tasks');
  }

  void _navigateToMyTasks() {
    context.go('/tasks');
  }

  void _navigateToAllTasks() {
    context.go('/tasks');
  }

  void _navigateToOverdueTasks() {
    context.go('/tasks');
  }

  void _navigateToInProgressTasks() {
    context.go('/tasks');
  }

  void _navigateToCompletedTasks() {
    context.go('/tasks');
  }

  void _navigateToCriticalTasks() {
    context.go('/tasks');
  }

  void _navigateToTaskDetail(String taskId) {
    context.go('/tasks');
  }

  void _navigateToReports() {
    context.go('/tasks');
  }

  // ========================================
  // MÉTODOS UTILITARIOS
  // ========================================

  /// Formatea la fecha de vencimiento
  String _formatDueDate(DateTime date) {
    final now = DateTime.now();
    final difference = date.difference(now);
    
    if (difference.isNegative) {
      final days = difference.inDays.abs();
      if (days == 0) {
        return 'Vencida hoy';
      } else if (days == 1) {
        return 'Vencida ayer';
      } else {
        return 'Vencida hace $days días';
      }
    } else {
      final days = difference.inDays;
      if (days == 0) {
        final hours = difference.inHours;
        return hours == 0 ? 'Vence pronto' : 'Vence en $hours horas';
      } else if (days == 1) {
        return 'Vence mañana';
      } else {
        return 'Vence en $days días';
      }
    }
  }

  /// Formatea tiempo relativo
  String _formatTimeAgo(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    
    if (difference.inMinutes < 60) {
      return 'Hace ${difference.inMinutes} minutos';
    } else if (difference.inHours < 24) {
      return 'Hace ${difference.inHours} horas';
    } else {
      return 'Hace ${difference.inDays} días';
    }
  }
}

// ========================================
// CLASES MOCK (TEMPORAL)
// ========================================

class _MockTask {
  final String id;
  final String title;
  final DateTime dueDate;
  final TaskPriority priority;
  final TaskStatus status;

  _MockTask({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.priority,
    required this.status,
  });
}

class _MockRecentActivity {
  final String description;
  final DateTime timestamp;
  final IconData icon;
  final Color color;

  _MockRecentActivity(
    this.description,
    this.timestamp,
    this.icon,
    this.color,
  );
}
