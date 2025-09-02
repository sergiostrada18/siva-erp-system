// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'permissions.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

RolePermissions _$RolePermissionsFromJson(Map<String, dynamic> json) =>
    RolePermissions(
      role: $enumDecode(_$UserRoleEnumMap, json['role']),
      permissions: (json['permissions'] as List<dynamic>)
          .map((e) => $enumDecode(_$PermissionEnumMap, e))
          .toList(),
      displayName: json['displayName'] as String,
      description: json['description'] as String,
      level: (json['level'] as num).toInt(),
    );

Map<String, dynamic> _$RolePermissionsToJson(RolePermissions instance) =>
    <String, dynamic>{
      'role': _$UserRoleEnumMap[instance.role]!,
      'permissions': instance.permissions
          .map((e) => _$PermissionEnumMap[e]!)
          .toList(),
      'displayName': instance.displayName,
      'description': instance.description,
      'level': instance.level,
    };

const _$UserRoleEnumMap = {
  UserRole.admin: 'admin',
  UserRole.manager: 'manager',
  UserRole.employee: 'employee',
  UserRole.viewer: 'viewer',
};

const _$PermissionEnumMap = {
  Permission.viewDashboard: 'view_dashboard',
  Permission.viewReports: 'view_reports',
  Permission.viewEmployees: 'view_employees',
  Permission.createEmployees: 'create_employees',
  Permission.editEmployees: 'edit_employees',
  Permission.deleteEmployees: 'delete_employees',
  Permission.viewInventory: 'view_inventory',
  Permission.createAssets: 'create_assets',
  Permission.editAssets: 'edit_assets',
  Permission.deleteAssets: 'delete_assets',
  Permission.manageCustody: 'manage_custody',
  Permission.uploadFiles: 'upload_files',
  Permission.viewProcurement: 'view_procurement',
  Permission.createSuppliers: 'create_suppliers',
  Permission.editSuppliers: 'edit_suppliers',
  Permission.deleteSuppliers: 'delete_suppliers',
  Permission.createPurchaseRequests: 'create_purchase_requests',
  Permission.approvePurchaseRequests: 'approve_purchase_requests',
  Permission.createPurchaseOrders: 'create_purchase_orders',
  Permission.manageQuotations: 'manage_quotations',
  Permission.viewItAssets: 'view_it_assets',
  Permission.createItAssets: 'create_it_assets',
  Permission.editItAssets: 'edit_it_assets',
  Permission.deleteItAssets: 'delete_it_assets',
  Permission.viewItTickets: 'view_it_tickets',
  Permission.createItTickets: 'create_it_tickets',
  Permission.assignItTickets: 'assign_it_tickets',
  Permission.closeItTickets: 'close_it_tickets',
  Permission.manageItMaintenance: 'manage_it_maintenance',
  Permission.viewItMonitoring: 'view_it_monitoring',
  Permission.viewLifting: 'view_lifting',
  Permission.createLiftingCalculations: 'create_lifting_calculations',
  Permission.createLiftingPlans: 'create_lifting_plans',
  Permission.approveLiftingPlans: 'approve_lifting_plans',
  Permission.manageLiftingEquipment: 'manage_lifting_equipment',
  Permission.viewLiftingReports: 'view_lifting_reports',
  Permission.viewHr: 'view_hr',
  Permission.managePayroll: 'manage_payroll',
  Permission.manageAttendance: 'manage_attendance',
  Permission.manageLoans: 'manage_loans',
  Permission.manageBonuses: 'manage_bonuses',
  Permission.viewHrReports: 'view_hr_reports',
  Permission.viewFinance: 'view_finance',
  Permission.manageInvoices: 'manage_invoices',
  Permission.managePayments: 'manage_payments',
  Permission.viewFinancialReports: 'view_financial_reports',
  Permission.viewAuditLogs: 'view_audit_logs',
  Permission.exportAuditLogs: 'export_audit_logs',
  Permission.manageNotifications: 'manage_notifications',
  Permission.sendSystemNotifications: 'send_system_notifications',
  Permission.manageUsers: 'manage_users',
  Permission.manageRoles: 'manage_roles',
  Permission.systemSettings: 'system_settings',
  Permission.backupRestore: 'backup_restore',
  Permission.viewLogistics: 'view_logistics',
  Permission.createLogisticsAssets: 'create_logistics_assets',
  Permission.editLogisticsAssets: 'edit_logistics_assets',
  Permission.deleteLogisticsAssets: 'delete_logistics_assets',
  Permission.manageMaintenance: 'manage_maintenance',
  Permission.viewFuelRecords: 'view_fuel_records',
  Permission.createFuelRecords: 'create_fuel_records',
  Permission.manageInsurance: 'manage_insurance',
  Permission.viewLogisticsReports: 'view_logistics_reports',
};
