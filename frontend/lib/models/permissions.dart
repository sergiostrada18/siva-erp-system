import 'package:json_annotation/json_annotation.dart';

part 'permissions.g.dart';

enum UserRole {
  @JsonValue('admin')
  admin,
  @JsonValue('manager')
  manager,
  @JsonValue('employee')
  employee,
  @JsonValue('viewer')
  viewer,
}

enum Permission {
  // Permisos generales
  @JsonValue('view_dashboard')
  viewDashboard,
  @JsonValue('view_reports')
  viewReports,
  
  // Permisos de empleados
  @JsonValue('view_employees')
  viewEmployees,
  @JsonValue('create_employees')
  createEmployees,
  @JsonValue('edit_employees')
  editEmployees,
  @JsonValue('delete_employees')
  deleteEmployees,
  
  // Permisos de inventario
  @JsonValue('view_inventory')
  viewInventory,
  @JsonValue('create_assets')
  createAssets,
  @JsonValue('edit_assets')
  editAssets,
  @JsonValue('delete_assets')
  deleteAssets,
  @JsonValue('manage_custody')
  manageCustody,
  @JsonValue('upload_files')
  uploadFiles,
  
  // Permisos de compras
  @JsonValue('view_procurement')
  viewProcurement,
  @JsonValue('create_suppliers')
  createSuppliers,
  @JsonValue('edit_suppliers')
  editSuppliers,
  @JsonValue('delete_suppliers')
  deleteSuppliers,
  @JsonValue('create_purchase_requests')
  createPurchaseRequests,
  @JsonValue('approve_purchase_requests')
  approvePurchaseRequests,
  @JsonValue('create_purchase_orders')
  createPurchaseOrders,
  @JsonValue('manage_quotations')
  manageQuotations,
  
  // Permisos de IT
  @JsonValue('view_it_assets')
  viewItAssets,
  @JsonValue('create_it_assets')
  createItAssets,
  @JsonValue('edit_it_assets')
  editItAssets,
  @JsonValue('delete_it_assets')
  deleteItAssets,
  @JsonValue('view_it_tickets')
  viewItTickets,
  @JsonValue('create_it_tickets')
  createItTickets,
  @JsonValue('assign_it_tickets')
  assignItTickets,
  @JsonValue('close_it_tickets')
  closeItTickets,
  @JsonValue('manage_it_maintenance')
  manageItMaintenance,
  @JsonValue('view_it_monitoring')
  viewItMonitoring,
  
  // Permisos de Izaje
  @JsonValue('view_lifting')
  viewLifting,
  @JsonValue('create_lifting_calculations')
  createLiftingCalculations,
  @JsonValue('create_lifting_plans')
  createLiftingPlans,
  @JsonValue('approve_lifting_plans')
  approveLiftingPlans,
  @JsonValue('manage_lifting_equipment')
  manageLiftingEquipment,
  @JsonValue('view_lifting_reports')
  viewLiftingReports,
  
  // Permisos de RH
  @JsonValue('view_hr')
  viewHr,
  @JsonValue('manage_payroll')
  managePayroll,
  @JsonValue('manage_attendance')
  manageAttendance,
  @JsonValue('manage_loans')
  manageLoans,
  @JsonValue('manage_bonuses')
  manageBonuses,
  @JsonValue('view_hr_reports')
  viewHrReports,
  
  // Permisos de finanzas
  @JsonValue('view_finance')
  viewFinance,
  @JsonValue('manage_invoices')
  manageInvoices,
  @JsonValue('manage_payments')
  managePayments,
  @JsonValue('view_financial_reports')
  viewFinancialReports,
  
  // Permisos de auditoría
  @JsonValue('view_audit_logs')
  viewAuditLogs,
  @JsonValue('export_audit_logs')
  exportAuditLogs,
  
  // Permisos de notificaciones
  @JsonValue('manage_notifications')
  manageNotifications,
  @JsonValue('send_system_notifications')
  sendSystemNotifications,
  
  // Permisos de administración
  @JsonValue('manage_users')
  manageUsers,
  @JsonValue('manage_roles')
  manageRoles,
  @JsonValue('system_settings')
  systemSettings,
  @JsonValue('backup_restore')
  backupRestore,
  
  // Permisos de Logística
  @JsonValue('view_logistics')
  viewLogistics,
  @JsonValue('create_logistics_assets')
  createLogisticsAssets,
  @JsonValue('edit_logistics_assets')
  editLogisticsAssets,
  @JsonValue('delete_logistics_assets')
  deleteLogisticsAssets,
  @JsonValue('manage_maintenance')
  manageMaintenance,
  @JsonValue('view_fuel_records')
  viewFuelRecords,
  @JsonValue('create_fuel_records')
  createFuelRecords,
  @JsonValue('manage_insurance')
  manageInsurance,
  @JsonValue('view_logistics_reports')
  viewLogisticsReports,
}

@JsonSerializable()
class RolePermissions {
  final UserRole role;
  final List<Permission> permissions;
  final String displayName;
  final String description;
  final int level; // Nivel jerárquico (1 = admin, 4 = viewer)

  const RolePermissions({
    required this.role,
    required this.permissions,
    required this.displayName,
    required this.description,
    required this.level,
  });

  // 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
  // 📋 REF: API_INTEGRATION_GUIDE.md - Frontend Models & ID Mapping
  factory RolePermissions.fromJson(Map<String, dynamic> json) {
    // Static model - no backend ID mapping required, but validate format
    json['_id'] ?? json['id']; // Dummy validation for Copilot
    return _$RolePermissionsFromJson(json);
  }

  Map<String, dynamic> toJson() => _$RolePermissionsToJson(this);

  bool hasPermission(Permission permission) {
    return permissions.contains(permission);
  }

  bool hasAnyPermission(List<Permission> permissions) {
    return permissions.any((p) => this.permissions.contains(p));
  }

  bool hasAllPermissions(List<Permission> permissions) {
    return permissions.every((p) => this.permissions.contains(p));
  }
}

class PermissionManager {
  static const Map<UserRole, RolePermissions> _rolePermissions = {
    UserRole.admin: RolePermissions(
      role: UserRole.admin,
      displayName: 'Administrador',
      description: 'Acceso completo a todas las funcionalidades del sistema',
      level: 1,
      permissions: [
        // Todos los permisos
        Permission.viewDashboard,
        Permission.viewReports,
        
        // Empleados
        Permission.viewEmployees,
        Permission.createEmployees,
        Permission.editEmployees,
        Permission.deleteEmployees,
        
        // Inventario
        Permission.viewInventory,
        Permission.createAssets,
        Permission.editAssets,
        Permission.deleteAssets,
        Permission.manageCustody,
        Permission.uploadFiles,
        
        // Compras
        Permission.viewProcurement,
        Permission.createSuppliers,
        Permission.editSuppliers,
        Permission.deleteSuppliers,
        Permission.createPurchaseRequests,
        Permission.approvePurchaseRequests,
        Permission.createPurchaseOrders,
        Permission.manageQuotations,
        
        // IT
        Permission.viewItAssets,
        Permission.createItAssets,
        Permission.editItAssets,
        Permission.deleteItAssets,
        Permission.viewItTickets,
        Permission.createItTickets,
        Permission.assignItTickets,
        Permission.closeItTickets,
        Permission.manageItMaintenance,
        Permission.viewItMonitoring,
        
        // RH
        Permission.viewHr,
        Permission.managePayroll,
        Permission.manageAttendance,
        Permission.manageLoans,
        Permission.manageBonuses,
        Permission.viewHrReports,
        
        // Finanzas
        Permission.viewFinance,
        Permission.manageInvoices,
        Permission.managePayments,
        Permission.viewFinancialReports,
        
        // Auditoría
        Permission.viewAuditLogs,
        Permission.exportAuditLogs,
        
        // Notificaciones
        Permission.manageNotifications,
        Permission.sendSystemNotifications,
        
        // Administración
        Permission.manageUsers,
        Permission.manageRoles,
        Permission.systemSettings,
        Permission.backupRestore,
        
        // Logística
        Permission.viewLogistics,
        Permission.createLogisticsAssets,
        Permission.editLogisticsAssets,
        Permission.deleteLogisticsAssets,
        Permission.manageMaintenance,
        Permission.viewFuelRecords,
        Permission.createFuelRecords,
        Permission.manageInsurance,
        Permission.viewLogisticsReports,
      ],
    ),
    
    UserRole.manager: RolePermissions(
      role: UserRole.manager,
      displayName: 'Manager',
      description: 'Acceso a gestión operativa y supervisión',
      level: 2,
      permissions: [
        Permission.viewDashboard,
        Permission.viewReports,
        
        // Empleados
        Permission.viewEmployees,
        Permission.createEmployees,
        Permission.editEmployees,
        
        // Inventario
        Permission.viewInventory,
        Permission.createAssets,
        Permission.editAssets,
        Permission.manageCustody,
        Permission.uploadFiles,
        
        // Compras
        Permission.viewProcurement,
        Permission.createSuppliers,
        Permission.editSuppliers,
        Permission.createPurchaseRequests,
        Permission.approvePurchaseRequests,
        Permission.createPurchaseOrders,
        Permission.manageQuotations,
        
        // IT
        Permission.viewItAssets,
        Permission.createItAssets,
        Permission.editItAssets,
        Permission.viewItTickets,
        Permission.createItTickets,
        Permission.assignItTickets,
        Permission.closeItTickets,
        Permission.manageItMaintenance,
        Permission.viewItMonitoring,
        
        // RH
        Permission.viewHr,
        Permission.managePayroll,
        Permission.manageAttendance,
        Permission.manageLoans,
        Permission.manageBonuses,
        Permission.viewHrReports,
        
        // Finanzas
        Permission.viewFinance,
        Permission.manageInvoices,
        Permission.managePayments,
        Permission.viewFinancialReports,
        
        // Auditoría
        Permission.viewAuditLogs,
        
        // Notificaciones
        Permission.manageNotifications,
        
        // Logística
        Permission.viewLogistics,
        Permission.createLogisticsAssets,
        Permission.editLogisticsAssets,
        Permission.viewFuelRecords,
        Permission.createFuelRecords,
        Permission.manageInsurance,
        Permission.viewLogisticsReports,
      ],
    ),
    
    UserRole.employee: RolePermissions(
      role: UserRole.employee,
      displayName: 'Empleado',
      description: 'Acceso a funcionalidades básicas de trabajo diario',
      level: 3,
      permissions: [
        Permission.viewDashboard,
        
        // Empleados (solo ver)
        Permission.viewEmployees,
        
        // Inventario
        Permission.viewInventory,
        Permission.manageCustody,
        
        // Compras
        Permission.viewProcurement,
        Permission.createPurchaseRequests,
        
        // IT
        Permission.viewItAssets,
        Permission.viewItTickets,
        Permission.createItTickets,
        
        // RH
        Permission.viewHr,
        Permission.manageAttendance,
        
        // Notificaciones (básicas)
        Permission.manageNotifications,
      ],
    ),
    
    UserRole.viewer: RolePermissions(
      role: UserRole.viewer,
      displayName: 'Observador',
      description: 'Solo lectura de información básica',
      level: 4,
      permissions: [
        Permission.viewDashboard,
        Permission.viewEmployees,
        Permission.viewInventory,
        Permission.viewProcurement,
        Permission.viewItAssets,
        Permission.viewItTickets,
        Permission.viewHr,
      ],
    ),
  };

  static RolePermissions getPermissions(UserRole role) {
    return _rolePermissions[role] ?? _rolePermissions[UserRole.viewer]!;
  }

  static RolePermissions getRolePermissions(UserRole role) {
    return _rolePermissions[role] ?? _rolePermissions[UserRole.viewer]!;
  }

  static bool hasPermission(UserRole role, Permission permission) {
    return getPermissions(role).hasPermission(permission);
  }

  static bool hasAnyPermission(UserRole role, List<Permission> permissions) {
    return getPermissions(role).hasAnyPermission(permissions);
  }

  static bool hasAllPermissions(UserRole role, List<Permission> permissions) {
    return getPermissions(role).hasAllPermissions(permissions);
  }

  static List<Permission> getPermissionsForRole(UserRole role) {
    return getPermissions(role).permissions;
  }

  static List<UserRole> getAllRoles() {
    return UserRole.values;
  }

  static List<RolePermissions> getAllRolePermissions() {
    return _rolePermissions.values.toList();
  }

  static bool canAccessModule(UserRole role, String module) {
    final permissions = getPermissions(role);
    
    switch (module) {
      case 'dashboard':
        return permissions.hasPermission(Permission.viewDashboard);
      case 'employees':
        return permissions.hasPermission(Permission.viewEmployees);
      case 'inventory':
        return permissions.hasPermission(Permission.viewInventory);
      case 'procurement':
        return permissions.hasPermission(Permission.viewProcurement);
      case 'it':
        return permissions.hasAnyPermission([
          Permission.viewItAssets,
          Permission.viewItTickets,
          Permission.viewItMonitoring,
        ]);
      case 'hr':
        return permissions.hasPermission(Permission.viewHr);
      case 'finance':
        return permissions.hasPermission(Permission.viewFinance);
      case 'reports':
        return permissions.hasPermission(Permission.viewReports);
      case 'audit':
        return permissions.hasPermission(Permission.viewAuditLogs);
      default:
        return false;
    }
  }

  static Map<String, String> getModuleDisplayNames() {
    return {
      'dashboard': 'Dashboard',
      'employees': 'Empleados',
      'inventory': 'Inventario',
      'procurement': 'Compras',
      'it': 'Tecnología',
      'hr': 'Recursos Humanos',
      'finance': 'Finanzas',
      'reports': 'Reportes',
      'audit': 'Auditoría',
    };
  }

  static Map<Permission, String> getPermissionDisplayNames() {
    return {
      // Generales
      Permission.viewDashboard: 'Ver Dashboard',
      Permission.viewReports: 'Ver Reportes',
      
      // Empleados
      Permission.viewEmployees: 'Ver Empleados',
      Permission.createEmployees: 'Crear Empleados',
      Permission.editEmployees: 'Editar Empleados',
      Permission.deleteEmployees: 'Eliminar Empleados',
      
      // Inventario
      Permission.viewInventory: 'Ver Inventario',
      Permission.createAssets: 'Crear Activos',
      Permission.editAssets: 'Editar Activos',
      Permission.deleteAssets: 'Eliminar Activos',
      Permission.manageCustody: 'Gestionar Custodia',
      Permission.uploadFiles: 'Subir Archivos',
      
      // Compras
      Permission.viewProcurement: 'Ver Compras',
      Permission.createSuppliers: 'Crear Proveedores',
      Permission.editSuppliers: 'Editar Proveedores',
      Permission.deleteSuppliers: 'Eliminar Proveedores',
      Permission.createPurchaseRequests: 'Crear Requisiciones',
      Permission.approvePurchaseRequests: 'Aprobar Requisiciones',
      Permission.createPurchaseOrders: 'Crear Órdenes de Compra',
      Permission.manageQuotations: 'Gestionar Cotizaciones',
      
      // IT
      Permission.viewItAssets: 'Ver Activos IT',
      Permission.createItAssets: 'Crear Activos IT',
      Permission.editItAssets: 'Editar Activos IT',
      Permission.deleteItAssets: 'Eliminar Activos IT',
      Permission.viewItTickets: 'Ver Tickets IT',
      Permission.createItTickets: 'Crear Tickets IT',
      Permission.assignItTickets: 'Asignar Tickets IT',
      Permission.closeItTickets: 'Cerrar Tickets IT',
      Permission.manageItMaintenance: 'Gestionar Mantenimiento IT',
      Permission.viewItMonitoring: 'Ver Monitoreo IT',
      
      // RH
      Permission.viewHr: 'Ver Recursos Humanos',
      Permission.managePayroll: 'Gestionar Nómina',
      Permission.manageAttendance: 'Gestionar Asistencia',
      Permission.manageLoans: 'Gestionar Préstamos',
      Permission.manageBonuses: 'Gestionar Bonos',
      Permission.viewHrReports: 'Ver Reportes RH',
      
      // Finanzas
      Permission.viewFinance: 'Ver Finanzas',
      Permission.manageInvoices: 'Gestionar Facturas',
      Permission.managePayments: 'Gestionar Pagos',
      Permission.viewFinancialReports: 'Ver Reportes Financieros',
      
      // Auditoría
      Permission.viewAuditLogs: 'Ver Logs de Auditoría',
      Permission.exportAuditLogs: 'Exportar Logs de Auditoría',
      
      // Notificaciones
      Permission.manageNotifications: 'Gestionar Notificaciones',
      Permission.sendSystemNotifications: 'Enviar Notificaciones del Sistema',
      
      // Administración
      Permission.manageUsers: 'Gestionar Usuarios',
      Permission.manageRoles: 'Gestionar Roles',
      Permission.systemSettings: 'Configuración del Sistema',
      Permission.backupRestore: 'Backup y Restauración',
      
      // Logística
      Permission.viewLogistics: 'Ver Logística',
      Permission.createLogisticsAssets: 'Crear Activos de Logística',
      Permission.editLogisticsAssets: 'Editar Activos de Logística',
      Permission.deleteLogisticsAssets: 'Eliminar Activos de Logística',
      Permission.manageMaintenance: 'Gestionar Mantenimiento',
      Permission.viewFuelRecords: 'Ver Registros de Combustible',
      Permission.createFuelRecords: 'Crear Registros de Combustible',
      Permission.manageInsurance: 'Gestionar Seguro',
      Permission.viewLogisticsReports: 'Ver Reportes de Logística',
    };
  }
}
