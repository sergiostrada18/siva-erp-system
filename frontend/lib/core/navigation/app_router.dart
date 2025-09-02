import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Screens
import '../features/task_management/presentation/screens/dashboard_screen.dart';
import '../features/task_management/presentation/screens/task_list_screen.dart';
import '../features/task_management/presentation/screens/task_detail_screen.dart';
import '../features/task_management/presentation/screens/task_creation_screen.dart';
import '../features/task_management/presentation/screens/safety_incidents_screen.dart';
import '../features/task_management/presentation/screens/ppe_management_screen.dart';

// Domain entities
import '../features/task_management/domain/entities/task.dart';

/// Configuración de rutas y navegación de la aplicación
class AppRouter {
  static const String dashboard = '/dashboard';
  static const String tasks = '/tasks';
  static const String taskDetail = '/tasks/:id';
  static const String taskCreate = '/tasks/create';
  static const String safetyIncidents = '/safety-incidents';
  static const String ppeManagement = '/ppe-management';
  static const String login = '/login';

  static final _router = GoRouter(
    initialLocation: dashboard,
    debugLogDiagnostics: true,
    routes: [
      // Dashboard Principal
      GoRoute(
        path: dashboard,
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),

      // Gestión de Tareas
      GoRoute(
        path: tasks,
        name: 'tasks',
        builder: (context, state) => const TaskListScreen(),
        routes: [
          // Crear nueva tarea
          GoRoute(
            path: 'create',
            name: 'task-create',
            builder: (context, state) => const TaskCreationScreen(),
          ),
          // Detalles de tarea
          GoRoute(
            path: ':id',
            name: 'task-detail',
            builder: (context, state) {
              final taskId = state.pathParameters['id']!;
              // En implementación real, obtener tarea por ID
              final task = _getMockTask(taskId);
              return TaskDetailScreen(task: task);
            },
          ),
        ],
      ),

      // Incidentes de Seguridad
      GoRoute(
        path: safetyIncidents,
        name: 'safety-incidents',
        builder: (context, state) => const SafetyIncidentsScreen(),
      ),

      // Gestión de EPP
      GoRoute(
        path: ppeManagement,
        name: 'ppe-management',
        builder: (context, state) => const PPEManagementScreen(),
      ),

      // Login (placeholder)
      GoRoute(
        path: login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
    ],
    errorBuilder: (context, state) => ErrorScreen(error: state.error),
  );

  static GoRouter get router => _router;

  // Helpers para navegación
  static void goToDashboard(BuildContext context) {
    context.go(dashboard);
  }

  static void goToTasks(BuildContext context) {
    context.go(tasks);
  }

  static void goToTaskDetail(BuildContext context, String taskId) {
    context.go('/tasks/$taskId');
  }

  static void goToTaskCreate(BuildContext context) {
    context.go('$tasks/create');
  }

  static void goToSafetyIncidents(BuildContext context) {
    context.go(safetyIncidents);
  }

  static void goToPPEManagement(BuildContext context) {
    context.go(ppeManagement);
  }

  // Mock task para navegación (en implementación real obtener del repositorio)
  static Task _getMockTask(String id) {
    return Task(
      id: id,
      title: 'Tarea de ejemplo',
      description: 'Descripción de la tarea de ejemplo',
      assignedTo: 'Usuario de prueba',
      createdBy: 'Sistema',
      priority: TaskPriority.medium,
      status: TaskStatus.inProgress,
      dueDate: DateTime.now().add(const Duration(days: 7)),
      createdAt: DateTime.now().subtract(const Duration(days: 1)),
      updatedAt: DateTime.now(),
      progressPercentage: 45,
      escalationLevel: EscalationLevel.none,
      requiresApproval: false,
      tags: ['ejemplo', 'demo'],
    );
  }
}

/// Pantalla de error personalizada
class ErrorScreen extends StatelessWidget {
  final Exception? error;

  const ErrorScreen({Key? key, this.error}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Error'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            const Text(
              'Oops! Algo salió mal',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error?.toString() ?? 'Error desconocido',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go(AppRouter.dashboard),
              child: const Text('Volver al Dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Pantalla de login placeholder
class LoginScreen extends StatelessWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.business,
                  size: 64,
                  color: Colors.blue,
                ),
                const SizedBox(height: 24),
                const Text(
                  'SIVA ERP',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Sistema de Gestión Empresarial',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 32),
                const TextField(
                  decoration: InputDecoration(
                    labelText: 'Usuario',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person),
                  ),
                ),
                const SizedBox(height: 16),
                const TextField(
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.lock),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => context.go(AppRouter.dashboard),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text('Iniciar Sesión'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Widget de navegación lateral (Drawer)
class AppDrawer extends StatelessWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.blue, Colors.blueAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.business,
                  color: Colors.white,
                  size: 48,
                ),
                SizedBox(height: 8),
                Text(
                  'SIVA ERP',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'v1.0.0',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.dashboard,
            title: 'Dashboard',
            onTap: () => AppRouter.goToDashboard(context),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.assignment,
            title: 'Gestión de Tareas',
            onTap: () => AppRouter.goToTasks(context),
          ),
          const Divider(),
          _buildDrawerSection('HSE (Salud, Seguridad y Ambiente)'),
          _buildDrawerItem(
            context,
            icon: Icons.warning,
            title: 'Incidentes de Seguridad',
            onTap: () => AppRouter.goToSafetyIncidents(context),
          ),
          _buildDrawerItem(
            context,
            icon: Icons.security,
            title: 'Gestión de EPP',
            onTap: () => AppRouter.goToPPEManagement(context),
          ),
          const Divider(),
          _buildDrawerSection('Configuración'),
          _buildDrawerItem(
            context,
            icon: Icons.settings,
            title: 'Configuración',
            onTap: () {},
          ),
          _buildDrawerItem(
            context,
            icon: Icons.help,
            title: 'Ayuda',
            onTap: () {},
          ),
          _buildDrawerItem(
            context,
            icon: Icons.logout,
            title: 'Cerrar Sesión',
            onTap: () => context.go(AppRouter.login),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerSection(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      onTap: () {
        Navigator.pop(context); // Cerrar drawer
        onTap();
      },
    );
  }
}

/// Bottom Navigation Bar para navegación rápida
class AppBottomNavigationBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const AppBottomNavigationBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BottomNavigationBar(
      type: BottomNavigationBarType.fixed,
      currentIndex: currentIndex,
      onTap: onTap,
      items: const [
        BottomNavigationBarItem(
          icon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.assignment),
          label: 'Tareas',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.warning),
          label: 'Incidentes',
        ),
        BottomNavigationBarItem(
          icon: Icon(Icons.security),
          label: 'EPP',
        ),
      ],
    );
  }
}

/// Extensiones para navegación más fácil
extension NavigationExtension on BuildContext {
  void goToDashboard() => AppRouter.goToDashboard(this);
  void goToTasks() => AppRouter.goToTasks(this);
  void goToTaskDetail(String taskId) => AppRouter.goToTaskDetail(this, taskId);
  void goToTaskCreate() => AppRouter.goToTaskCreate(this);
  void goToSafetyIncidents() => AppRouter.goToSafetyIncidents(this);
  void goToPPEManagement() => AppRouter.goToPPEManagement(this);
}
