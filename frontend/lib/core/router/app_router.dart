import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../screens/login_screen.dart';
import '../../screens/dashboard_shell.dart';
import '../../screens/dashboard_screen.dart';
import '../../screens/employees_screen.dart';
import '../../screens/employee_form_screen.dart';
import '../../screens/employee_form_wrapper.dart';
import '../../screens/employee_detail_screen.dart';
import '../../screens/assets_screen_clean.dart';
import '../../screens/inventory_screen.dart';
import '../../screens/attendance_screen.dart';
import '../../screens/reports_screen.dart';
import '../../screens/custody_assignment_screen.dart';
// Clean Architecture custody module
import '../../features/custody/presentation/pages/custody_page.dart';
import '../../screens/audit_logs_screen.dart';
import '../../screens/it_dashboard_screen.dart';
import '../../features/it_management/presentation/pages/it_dashboard_page.dart';
import '../../features/it_management/presentation/pages/it_tickets_page.dart';
import '../../features/it_management/presentation/pages/it_assets_page.dart';
import '../../features/it_management/presentation/pages/it_maintenance_page.dart';
import '../../screens/procurement_main_screen.dart';
import '../../screens/hr_dashboard_screen.dart';
import '../../screens/hr/weekly_payroll_screen.dart';
import '../../screens/hr/loans_screen.dart';
import '../../screens/hr/bonuses_screen.dart';
import '../../screens/hr/overtime_screen.dart';
import '../../screens/lifting_calculator_screen.dart';
import '../../screens/lifting_simulation_screen.dart';
import '../../screens/lifting_equipment_management_screen.dart';
import '../../screens/role_permission_management_screen.dart';
import '../../screens/logistics/logistics_main_screen_bridge.dart';
import '../../screens/logistics/assets/logistics_assets_screen.dart';
import '../../screens/logistics/maintenance/maintenance_management_screen.dart';
import '../../screens/logistics/insurance/insurance_management_screen.dart';
import '../../features/logistics/presentation/pages/fuel_request_page.dart';
import '../../features/logistics/presentation/pages/logistics_page.dart';
// User Management Module imports
import '../../features/user_management/presentation/pages/user_management_page.dart';
// Task Management Module imports
import '../../features/task_management/presentation/pages/task_dashboard_page.dart';
// HSE Module imports
import '../../features/hse/presentation/pages/hse_dashboard_page.dart';
// TODO: Implement missing logistics screens
// import '../screens/logistics/assets/logistics_assets_screen.dart';
// import '../screens/logistics/fuel/fuel_requests_screen.dart';
// import '../screens/logistics/fuel/fuel_request_detail_screen.dart';
// import '../screens/logistics/maintenance/maintenance_management_screen.dart';
// import '../screens/logistics/insurance/insurance_management_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

// Funciones de animación personalizadas
class CustomTransitions {
  // Transición de deslizamiento desde la derecha (para navegación forward)
  static Page<void> slideFromRight<T extends Widget>(
    LocalKey key,
    T child, {
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  // Transición de deslizamiento desde la izquierda (para navegación back)
  static Page<void> slideFromLeft<T extends Widget>(
    LocalKey key,
    T child, {
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(-1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  // Transición de fade suave
  static Page<void> fadeTransition<T extends Widget>(
    LocalKey key,
    T child, {
    Duration duration = const Duration(milliseconds: 400),
  }) {
    return CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: CurveTween(curve: Curves.easeInOut).animate(animation),
          child: child,
        );
      },
    );
  }

  // Transición de escala con fade
  static Page<void> scaleTransition<T extends Widget>(
    LocalKey key,
    T child, {
    Duration duration = const Duration(milliseconds: 350),
  }) {
    return CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return ScaleTransition(
          scale: CurveTween(curve: Curves.elasticOut).animate(animation),
          child: FadeTransition(
            opacity: CurveTween(curve: Curves.easeIn).animate(animation),
            child: child,
          ),
        );
      },
    );
  }

  // Transición de deslizamiento desde abajo (para modales/diálogos)
  static Page<void> slideFromBottom<T extends Widget>(
    LocalKey key,
    T child, {
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return CustomTransitionPage<void>(
      key: key,
      child: child,
      transitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeInOut;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }
}

class AppRouter {
  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      navigatorKey: _rootNavigatorKey,
      debugLogDiagnostics: true,
      initialLocation: '/login',
      redirect: (context, state) {
        final isLoggedIn = authProvider.isAuthenticated;
        final isLoginPage = state.fullPath == '/login';

        // Si no está autenticado y no está en login, redirigir a login
        if (!isLoggedIn && !isLoginPage) {
          return '/login';
        }

        // Si está autenticado y está en login, redirigir a dashboard
        if (isLoggedIn && isLoginPage) {
          return '/dashboard';
        }

        return null; // No redireccionar
      },
      routes: [
        // Ruta de login con animación de fade
        GoRoute(
          path: '/login',
          name: 'login',
          pageBuilder: (context, state) => CustomTransitions.fadeTransition(
            state.pageKey,
            const LoginScreen(),
          ),
        ),

        // Shell route para el dashboard con navegación persistente
        ShellRoute(
          navigatorKey: _shellNavigatorKey,
          builder: (context, state, child) => DashboardShell(child: child),
          routes: [
            // Dashboard principal con animación de fade
            GoRoute(
              path: '/dashboard',
              name: 'dashboard',
              pageBuilder: (context, state) => CustomTransitions.fadeTransition(
                state.pageKey,
                const DashboardScreen(),
              ),
            ),

            // ========================================
            // GESTIÓN DE TAREAS
            // ========================================
            GoRoute(
              path: '/dashboard/tasks',
              name: 'tasks-dashboard',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const TaskDashboardPage(),
              ),
              routes: [
                GoRoute(
                  path: '/my',
                  name: 'my-tasks',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const TaskDashboardPage(), // TODO: Create MyTasksPage
                  ),
                ),
                GoRoute(
                  path: '/all',
                  name: 'all-tasks',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const TaskDashboardPage(), // TODO: Create AllTasksPage
                  ),
                ),
                GoRoute(
                  path: '/create',
                  name: 'create-task',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const TaskDashboardPage(), // TODO: Create CreateTaskPage
                  ),
                ),
              ],
            ),

            // ========================================
            // HSE (Health, Safety & Environment)
            // ========================================
            GoRoute(
              path: '/dashboard/hse',
              name: 'hse-dashboard',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const HSEDashboardPage(),
              ),
              routes: [
                GoRoute(
                  path: '/incidents',
                  name: 'hse-incidents',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const HSEDashboardPage(), // TODO: Create HSEIncidentsPage
                  ),
                ),
                GoRoute(
                  path: '/training',
                  name: 'hse-training',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const HSEDashboardPage(), // TODO: Create HSETrainingPage
                  ),
                ),
                GoRoute(
                  path: '/equipment',
                  name: 'hse-equipment',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const HSEDashboardPage(), // TODO: Create HSEEquipmentPage
                  ),
                ),
              ],
            ),

            // Módulo de empleados con deslizamiento
            GoRoute(
              path: '/dashboard/employees',
              name: 'employees',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const EmployeesScreen(),
              ),
              routes: [
                // Crear nuevo empleado con deslizamiento desde abajo
                GoRoute(
                  path: '/new',
                  name: 'employee-new',
                  pageBuilder: (context, state) => CustomTransitions.slideFromBottom(
                    state.pageKey,
                    const EmployeeFormScreen(isEdit: false),
                  ),
                ),
                // Editar empleado existente con deslizamiento
                GoRoute(
                  path: '/edit/:id',
                  name: 'employee-edit',
                  pageBuilder: (context, state) {
                    final employeeId = state.pathParameters['id']!;
                    return CustomTransitions.slideFromRight(
                      state.pageKey,
                      EmployeeFormWrapper(
                        employeeId: employeeId,
                        isEdit: true,
                      ),
                    );
                  },
                ),
                // Detalle de empleado con escala
                GoRoute(
                  path: '/detail/:id',
                  name: 'employee-detail',
                  pageBuilder: (context, state) {
                    final employeeId = state.pathParameters['id']!;
                    return CustomTransitions.scaleTransition(
                      state.pageKey,
                      EmployeeDetailScreen(
                        employeeId: employeeId,
                      ),
                    );
                  },
                ),
              ],
            ),

            // Módulo de activos con deslizamiento
            GoRoute(
              path: '/dashboard/assets',
              name: 'assets',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const AssetsScreenNew(),
              ),
            ),

            // Módulo de inventario/almacén con deslizamiento
            GoRoute(
              path: '/dashboard/inventory',
              name: 'inventory',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const InventoryScreen(),
              ),
            ),

            // Módulo de asistencia con deslizamiento
            GoRoute(
              path: '/dashboard/attendance',
              name: 'attendance',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const AttendanceScreen(),
              ),
            ),

            // Módulo de resguardos con Clean Architecture
            GoRoute(
              path: '/dashboard/custody',
              name: 'custody-management',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const CustodyPage(),
              ),
            ),

            // Asignación de resguardos
            GoRoute(
              path: '/dashboard/custody/assignment',
              name: 'custody-assignment',
              builder: (context, state) => const CustodyAssignmentScreen(),
            ),

            // Módulo de reportes
            GoRoute(
              path: '/dashboard/reports',
              name: 'reports',
              builder: (context, state) => const ReportsScreen(),
            ),

            // Módulo de Compras (Procurement)
            GoRoute(
              path: '/dashboard/procurement',
              name: 'procurement',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const ProcurementMainScreen(),
              ),
            ),

            // Módulo de Recursos Humanos (HR)
            GoRoute(
              path: '/dashboard/hr',
              name: 'hr',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const HRDashboardScreen(),
              ),
              routes: [
                // Nómina Semanal
                GoRoute(
                  path: '/weekly-payroll',
                  name: 'weekly-payroll',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const WeeklyPayrollScreen(),
                  ),
                ),
                // Préstamos
                GoRoute(
                  path: '/loans',
                  name: 'loans',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const LoansScreen(),
                  ),
                ),
                // Bonificaciones
                GoRoute(
                  path: '/bonuses',
                  name: 'bonuses',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const BonusesScreen(),
                  ),
                ),
                // Horas extras
                GoRoute(
                  path: '/overtime',
                  name: 'overtime',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const OvertimeScreen(),
                  ),
                ),
                // Asistencia
                GoRoute(
                  path: '/attendance',
                  name: 'hr-attendance',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const AttendanceScreen(),
                  ),
                ),
              ],
            ),

            // Auditoría
            GoRoute(
              path: '/dashboard/audit-logs',
              name: 'audit-logs',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const AuditLogsScreen(),
              ),
            ),

            // Gestión de Roles y Permisos
            GoRoute(
              path: '/dashboard/role-permissions',
              name: 'role-permissions',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const RolePermissionManagementScreen(),
              ),
            ),

            // Gestión de Usuarios
            GoRoute(
              path: '/dashboard/user-management',
              name: 'user-management',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const UserManagementPage(),
              ),
            ),

            // Módulo de TI
            GoRoute(
              path: '/dashboard/it',
              name: 'it-dashboard',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const ITDashboardScreen(),
              ),
            ),

            // Módulo de Gestión de TI - Dashboard Principal
            GoRoute(
              path: '/dashboard/it-management',
              name: 'it-management',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const ITDashboardPage(),
              ),
              routes: [
                // Tickets IT
                GoRoute(
                  path: '/tickets',
                  name: 'it-tickets',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const ITTicketsPage(),
                  ),
                  routes: [
                    // Detalles de ticket
                    GoRoute(
                      path: '/details',
                      name: 'it-tickets-details',
                      pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                        state.pageKey,
                        const ITTicketsPage(), // Por ahora usar la misma página
                      ),
                    ),
                  ],
                ),
                // Activos IT
                GoRoute(
                  path: '/assets',
                  name: 'it-assets',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const ITAssetsPage(),
                  ),
                ),
                // Mantenimientos IT
                GoRoute(
                  path: '/maintenance',
                  name: 'it-maintenance',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const ITMaintenancePage(),
                  ),
                ),
              ],
            ),

            // Módulo de Izaje
            GoRoute(
              path: '/dashboard/lifting',
              name: 'lifting',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const LiftingCalculatorScreen(),
              ),
            ),

            // Gestión de Equipos de Izaje
            GoRoute(
              path: '/dashboard/lifting/equipment',
              name: 'lifting-equipment',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const LiftingEquipmentManagementScreen(),
              ),
            ),

            // Simulación de Izaje
            GoRoute(
              path: '/dashboard/lifting/simulation',
              name: 'lifting-simulation',
              pageBuilder: (context, state) {
                final extra = state.extra as Map<String, dynamic>?;
                if (extra != null) {
                  return CustomTransitions.slideFromRight(
                    state.pageKey,
                    LiftingSimulationScreen(
                      calculation: extra['calculation'],
                      result: extra['result'],
                    ),
                  );
                }
                return CustomTransitions.slideFromRight(
                  state.pageKey,
                  const ComingSoonScreen(
                    title: 'Simulación de Izaje',
                    description: 'Primero debe realizar un cálculo de izaje',
                  ),
                );
              },
            ),

            // Módulo de Logística y Mantenimiento
            GoRoute(
              path: '/dashboard/logistics',
              name: 'logistics',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const LogisticsMainScreen(),
              ),
              routes: [
                // Rutas temporalmente deshabilitadas hasta implementar las pantallas
                GoRoute(
                  path: '/assets',
                  name: 'logistics_assets',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const LogisticsAssetsScreen(),
                  ),
                ),
                GoRoute(
                  path: '/fuel',
                  name: 'fuel_requests',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const LogisticsPage(),
                  ),
                  routes: [
                    GoRoute(
                      path: '/new',
                      name: 'fuel_request_form',
                      pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                        state.pageKey,
                        const FuelRequestPage(),
                      ),
                    ),
                  ],
                ),
                GoRoute(
                  path: '/maintenance',
                  name: 'logistics_maintenance',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const MaintenanceManagementScreen(),
                  ),
                ),
                GoRoute(
                  path: '/insurance',
                  name: 'logistics_insurance',
                  pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                    state.pageKey,
                    const InsuranceManagementScreen(),
                  ),
                ),
              ],
            ),

            // Módulo de Construcción - Temporalmente deshabilitado
            /*
            GoRoute(
              path: '/dashboard/construction',
              name: 'construction',
              pageBuilder: (context, state) => CustomTransitions.slideFromRight(
                state.pageKey,
                const ComingSoonScreen(
                  title: 'Construcción y Proyectos',
                  description: 'Módulo en desarrollo',
                ),
              ),
            ),
            */

          ],
        ),
      ],
    );
  }
}

// Pantalla temporal para módulos en desarrollo
class ComingSoonScreen extends StatelessWidget {
  final String title;
  final String description;

  const ComingSoonScreen({
    super.key,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.construction,
              size: 64,
              color: Colors.orange,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Esta funcionalidad estará disponible próximamente',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Volver al Dashboard'),
            ),
          ],
        ),
      ),
    );
  }
}
