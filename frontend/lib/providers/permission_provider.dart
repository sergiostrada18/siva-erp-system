import 'package:flutter/foundation.dart';
import '../models/permissions.dart';

class PermissionProvider with ChangeNotifier {
  UserRole _userRole = UserRole.employee;
  RolePermissions? _rolePermissions;

  UserRole get userRole => _userRole;
  RolePermissions? get rolePermissions => _rolePermissions;

  void setUserRole(UserRole role) {
    _userRole = role;
    _rolePermissions = PermissionManager.getRolePermissions(role);
    notifyListeners();
  }

  void setUserRoleFromString(String roleString) {
    UserRole role;
    switch (roleString.toLowerCase()) {
      case 'admin':
        role = UserRole.admin;
        break;
      case 'manager':
        role = UserRole.manager;
        break;
      case 'employee':
        role = UserRole.employee;
        break;
      case 'viewer':
        role = UserRole.viewer;
        break;
      default:
        role = UserRole.employee;
    }
    setUserRole(role);
  }

  bool hasPermission(Permission permission) {
    return _rolePermissions?.hasPermission(permission) ?? false;
  }

  bool hasAnyPermission(List<Permission> permissions) {
    return _rolePermissions?.hasAnyPermission(permissions) ?? false;
  }

  bool hasAllPermissions(List<Permission> permissions) {
    return _rolePermissions?.hasAllPermissions(permissions) ?? false;
  }

  // Métodos específicos para módulos
  bool canViewDashboard() => hasPermission(Permission.viewDashboard);
  
  bool canViewEmployees() => hasPermission(Permission.viewEmployees);
  bool canCreateEmployees() => hasPermission(Permission.createEmployees);
  bool canEditEmployees() => hasPermission(Permission.editEmployees);
  bool canDeleteEmployees() => hasPermission(Permission.deleteEmployees);
  
  bool canViewInventory() => hasPermission(Permission.viewInventory);
  bool canManageAssets() => hasAnyPermission([
    Permission.createAssets,
    Permission.editAssets,
    Permission.deleteAssets,
  ]);
  
  bool canViewProcurement() => hasPermission(Permission.viewProcurement);
  bool canManageProcurement() => hasAnyPermission([
    Permission.createSuppliers,
    Permission.createPurchaseRequests,
    Permission.createPurchaseOrders,
  ]);
  
  bool canViewHR() => hasPermission(Permission.viewHr);
  bool canManageHR() => hasAnyPermission([
    Permission.managePayroll,
    Permission.manageAttendance,
    Permission.manageLoans,
    Permission.manageBonuses,
  ]);
  
  bool canViewIT() => hasPermission(Permission.viewItAssets);
  bool canManageIT() => hasAnyPermission([
    Permission.createItAssets,
    Permission.editItAssets,
    Permission.manageItMaintenance,
  ]);
  
  bool canViewReports() => hasPermission(Permission.viewReports);
  bool canViewAuditLogs() => hasPermission(Permission.viewAuditLogs);
  
  bool canManageNotifications() => hasPermission(Permission.manageNotifications);
  
  // Método para obtener el nivel de acceso
  int getAccessLevel() => _rolePermissions?.level ?? 4;
  
  // Método para verificar si un usuario puede acceder a un módulo específico
  bool canAccessModule(String module) {
    switch (module.toLowerCase()) {
      case 'dashboard':
        return canViewDashboard();
      case 'employees':
        return canViewEmployees();
      case 'inventory':
      case 'assets':
        return canViewInventory();
      case 'procurement':
        return canViewProcurement();
      case 'hr':
        return canViewHR();
      case 'it':
        return canViewIT();
      case 'reports':
        return canViewReports();
      case 'audit':
        return canViewAuditLogs();
      default:
        return false;
    }
  }
}
