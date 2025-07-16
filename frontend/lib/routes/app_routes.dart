import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/dashboard_screen.dart';
import '../screens/employees_screen.dart';
import '../screens/employee_detail_screen.dart';
import '../screens/employee_form_screen.dart';
import '../screens/assets_screen.dart';
import '../screens/asset_detail_screen.dart';
import '../screens/asset_form_screen.dart';
import '../screens/custody_assign_screen.dart';
import '../screens/inventory_screen.dart';
import '../screens/inventory_categories_screen.dart';
import '../screens/procurement_screen.dart';
import '../screens/procurement_form_screen.dart';
import '../screens/reports_screen.dart';
import '../screens/custom_reports_screen.dart';
import '../screens/it_dashboard_screen.dart';
import '../screens/it_assets_screen.dart';
import '../screens/audit_log_screen.dart';
import '../screens/attendance_screen.dart';
import '../screens/attendance_calendar_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/help_screen.dart';
// Clean Architecture custody module
import '../features/custody/presentation/pages/custody_page.dart';

class ITMaintenanceScreen extends StatelessWidget {
  const ITMaintenanceScreen({super.key});
  
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('IT Maintenance - En construcción'),
      ),
    );
  }
}

class AppRoutes {
  static final GoRouter router = GoRouter(
    initialLocation: '/dashboard',
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => '/dashboard',
      ),
      GoRoute(
        path: '/dashboard',
        name: 'dashboard',
        builder: (context, state) => const DashboardScreen(),
      ),
      GoRoute(
        path: '/employees',
        name: 'employees',
        builder: (context, state) => const EmployeesScreen(),
      ),
      GoRoute(
        path: '/employees/new',
        name: 'employee-new',
        builder: (context, state) => const EmployeeFormScreen(),
      ),
      GoRoute(
        path: '/employees/:id',
        name: 'employee-detail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return EmployeeDetailScreen(employeeId: id);
        },
      ),
      GoRoute(
        path: '/assets',
        name: 'assets',
        builder: (context, state) => const AssetsScreen(),
      ),
      GoRoute(
        path: '/assets/new',
        name: 'asset-new',
        builder: (context, state) => const AssetFormScreen(),
      ),
      GoRoute(
        path: '/assets/:id',
        name: 'asset-detail',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return AssetDetailScreen(assetId: id);
        },
      ),
      GoRoute(
        path: '/custody',
        name: 'custody',
        builder: (context, state) => const CustodyPage(),
      ),
      GoRoute(
        path: '/custody/assign',
        name: 'custody-assign',
        builder: (context, state) => const CustodyAssignScreen(),
      ),
      GoRoute(
        path: '/inventory',
        name: 'inventory',
        builder: (context, state) => const InventoryScreen(),
      ),
      GoRoute(
        path: '/inventory/categories',
        name: 'inventory-categories',
        builder: (context, state) => const InventoryCategoriesScreen(),
      ),
      GoRoute(
        path: '/procurement',
        name: 'procurement',
        builder: (context, state) => const ProcurementScreen(),
      ),
      GoRoute(
        path: '/procurement/new',
        name: 'procurement-new',
        builder: (context, state) => const ProcurementFormScreen(),
      ),
      GoRoute(
        path: '/reports',
        name: 'reports',
        builder: (context, state) => const ReportsScreen(),
      ),
      GoRoute(
        path: '/reports/custom',
        name: 'reports-custom',
        builder: (context, state) => const CustomReportsScreen(),
      ),
      GoRoute(
        path: '/it',
        name: 'it',
        builder: (context, state) => const ITDashboardScreen(),
      ),
      GoRoute(
        path: '/it/assets',
        name: 'it-assets',
        builder: (context, state) => const ITAssetsScreen(),
      ),
      GoRoute(
        path: '/it/maintenance',
        name: 'it-maintenance',
        builder: (context, state) => const ITMaintenanceScreen(),
      ),
      GoRoute(
        path: '/audit',
        name: 'audit',
        builder: (context, state) => const AuditLogScreen(),
      ),
      GoRoute(
        path: '/attendance',
        name: 'attendance',
        builder: (context, state) => const AttendanceScreen(),
      ),
      GoRoute(
        path: '/attendance/calendar',
        name: 'attendance-calendar',
        builder: (context, state) => const AttendanceCalendarScreen(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/help',
        name: 'help',
        builder: (context, state) => const HelpScreen(),
      ),
    ],
  );
}
