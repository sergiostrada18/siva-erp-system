import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class NavigationService {
  // Navegación básica
  static void navigateTo(BuildContext context, String route) {
    context.go(route);
  }
  
  static void pushTo(BuildContext context, String route) {
    context.push(route);
  }
  
  static void pop(BuildContext context) {
    context.pop();
  }
  
  // Navegación específica de módulos
  static void goToDashboard(BuildContext context) => navigateTo(context, '/dashboard');
  
  // Empleados
  static void goToEmployees(BuildContext context) => navigateTo(context, '/dashboard/employees');
  static void goToEmployeeDetail(BuildContext context, int id) => navigateTo(context, '/dashboard/employees/detail/$id');
  static void goToNewEmployee(BuildContext context) => navigateTo(context, '/dashboard/employees/new');
  
  // Activos
  static void goToAssets(BuildContext context) => navigateTo(context, '/dashboard/assets');
  static void goToAssetDetail(BuildContext context, int id) => navigateTo(context, '/dashboard/assets/$id');
  static void goToNewAsset(BuildContext context) => navigateTo(context, '/dashboard/assets/new');
  
  // Resguardos
  static void goToCustody(BuildContext context) => navigateTo(context, '/dashboard/custody');
  static void goToAssignCustody(BuildContext context) => navigateTo(context, '/dashboard/custody/assignment');
  
  // Inventario
  static void goToInventory(BuildContext context) => navigateTo(context, '/dashboard/inventory');
  static void goToInventoryCategories(BuildContext context) => navigateTo(context, '/dashboard/inventory/categories');
  
  // Compras
  static void goToProcurement(BuildContext context) => navigateTo(context, '/dashboard/procurement');
  static void goToNewProcurement(BuildContext context) => navigateTo(context, '/dashboard/procurement/new');
  
  // Reportes
  static void goToReports(BuildContext context) => navigateTo(context, '/dashboard/reports');
  static void goToCustomReports(BuildContext context) => navigateTo(context, '/dashboard/reports/custom');
  
  // IT
  static void goToIT(BuildContext context) => navigateTo(context, '/dashboard/it');
  static void goToITAssets(BuildContext context) => navigateTo(context, '/dashboard/it/assets');
  static void goToITMaintenance(BuildContext context) => navigateTo(context, '/dashboard/it/maintenance');
  
  // Otros módulos
  static void goToAudit(BuildContext context) => navigateTo(context, '/dashboard/audit-logs');
  static void goToAttendance(BuildContext context) => navigateTo(context, '/dashboard/attendance');
  static void goToAttendanceCalendar(BuildContext context) => navigateTo(context, '/dashboard/attendance/calendar');
  static void goToSettings(BuildContext context) => navigateTo(context, '/dashboard/settings');
  static void goToProfile(BuildContext context) => navigateTo(context, '/dashboard/profile');
  static void goToHelp(BuildContext context) => navigateTo(context, '/dashboard/help');
  
  // Breadcrumbs
  static List<BreadcrumbItem> getBreadcrumbs(String currentRoute) {
    final breadcrumbs = <BreadcrumbItem>[];
    
    // Siempre incluir dashboard
    breadcrumbs.add(BreadcrumbItem(
      title: 'Dashboard',
      route: '/dashboard',
      icon: Icons.dashboard,
    ));
    
    // Agregar breadcrumbs basados en la ruta actual
    if (currentRoute.startsWith('/dashboard/employees')) {
      breadcrumbs.add(BreadcrumbItem(
        title: 'Empleados',
        route: '/dashboard/employees',
        icon: Icons.people,
      ));
    } else if (currentRoute.startsWith('/dashboard/assets')) {
      breadcrumbs.add(BreadcrumbItem(
        title: 'Activos',
        route: '/dashboard/assets',
        icon: Icons.inventory,
      ));
    } else if (currentRoute.startsWith('/dashboard/custody')) {
      breadcrumbs.add(BreadcrumbItem(
        title: 'Resguardos',
        route: '/dashboard/custody',
        icon: Icons.assignment_ind,
      ));
    } else if (currentRoute.startsWith('/dashboard/inventory')) {
      breadcrumbs.add(BreadcrumbItem(
        title: 'Inventario',
        route: '/dashboard/inventory',
        icon: Icons.store,
      ));
    } else if (currentRoute.startsWith('/dashboard/procurement')) {
      breadcrumbs.add(BreadcrumbItem(
        title: 'Compras',
        route: '/dashboard/procurement',
        icon: Icons.shopping_cart,
      ));
    } else if (currentRoute.startsWith('/dashboard/reports')) {
      breadcrumbs.add(BreadcrumbItem(
        title: 'Reportes',
        route: '/dashboard/reports',
        icon: Icons.analytics,
      ));
    } else if (currentRoute.startsWith('/dashboard/it')) {
      breadcrumbs.add(BreadcrumbItem(
        title: 'IT',
        route: '/dashboard/it',
        icon: Icons.computer,
      ));
    } else if (currentRoute.startsWith('/dashboard/audit-logs')) {
      breadcrumbs.add(BreadcrumbItem(
        title: 'Auditoría',
        route: '/dashboard/audit-logs',
        icon: Icons.security,
      ));
    } else if (currentRoute.startsWith('/dashboard/attendance')) {
      breadcrumbs.add(BreadcrumbItem(
        title: 'Asistencia',
        route: '/dashboard/attendance',
        icon: Icons.schedule,
      ));
    }
    
    return breadcrumbs;
  }
}

class BreadcrumbItem {
  final String title;
  final String route;
  final IconData icon;
  
  BreadcrumbItem({
    required this.title,
    required this.route,
    required this.icon,
  });
}
