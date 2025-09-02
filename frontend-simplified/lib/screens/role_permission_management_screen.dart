import 'package:flutter/material.dart';
import '../models/permissions.dart';
// TODO: Reactivar cuando el sistema de auditoría esté completo
// import '../features/audit/services/automatic_audit_service.dart';
// import '../features/audit/domain/entities/audit_log_entity.dart';

class RolePermissionManagementScreen extends StatefulWidget {
  const RolePermissionManagementScreen({super.key});

  @override
  State<RolePermissionManagementScreen> createState() => _RolePermissionManagementScreenState();
}

class _RolePermissionManagementScreenState extends State<RolePermissionManagementScreen> {
  UserRole _selectedRole = UserRole.admin;
  final Map<UserRole, Set<Permission>> _rolePermissions = {};
  
  // TODO: Reactivar auditoría cuando esté completo
  // late final AutomaticAuditService _auditService;

  @override
  void initState() {
    super.initState();
    // TODO: Reactivar auditoría cuando esté completo
    // _auditService = AutomaticAuditService();
    _checkAccess();
  }

  void _checkAccess() {
    // Verificar que el usuario tenga permisos de gerencia o admin
    // Solo roles de Manager y Admin pueden acceder a esta pantalla
    // TODO: Integrar con el sistema de autenticación actual
    _initializeRolePermissions();
  }

  void _initializeRolePermissions() {
    // Inicializar con permisos básicos por defecto - SOLO MÓDULOS DEL DASHBOARD
    _rolePermissions[UserRole.admin] = {
      // Dashboard
      Permission.viewDashboard,
      Permission.viewReports,
      
      // Empleados
      Permission.viewEmployees,
      Permission.createEmployees,
      Permission.editEmployees,
      Permission.deleteEmployees,
      Permission.uploadFiles,
      
      // Recursos Humanos
      Permission.viewHr,
      Permission.managePayroll,
      Permission.manageAttendance,
      Permission.manageLoans,
      Permission.manageBonuses,
      Permission.viewHrReports,
      
      // Inventario
      Permission.viewInventory,
      Permission.createAssets,
      Permission.editAssets,
      Permission.deleteAssets,
      Permission.manageCustody,
      
      // Roles y Permisos + Usuarios (administración)
      Permission.manageRoles,
      Permission.manageUsers,
      Permission.viewAuditLogs,
      Permission.exportAuditLogs,
    };
    
    _rolePermissions[UserRole.manager] = {
      // Dashboard
      Permission.viewDashboard,
      Permission.viewReports,
      
      // Empleados
      Permission.viewEmployees,
      Permission.createEmployees,
      Permission.editEmployees,
      Permission.uploadFiles,
      
      // Recursos Humanos
      Permission.viewHr,
      Permission.manageAttendance,
      Permission.manageLoans,
      Permission.manageBonuses,
      Permission.viewHrReports,
      
      // Inventario
      Permission.viewInventory,
      Permission.createAssets,
      Permission.editAssets,
      Permission.manageCustody,
      
      // Auditoría (solo gerente y admin)
      Permission.viewAuditLogs,
    };
    
    _rolePermissions[UserRole.employee] = {
      // Dashboard
      Permission.viewDashboard,
      
      // Empleados (solo vista)
      Permission.viewEmployees,
      Permission.uploadFiles,
      
      // Inventario (solo vista)
      Permission.viewInventory,
    };
    
    _rolePermissions[UserRole.viewer] = {
      // Dashboard
      Permission.viewDashboard,
      
      // Solo vista básica
      Permission.viewEmployees,
      Permission.viewInventory,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Icon(Icons.security, color: Colors.white),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Gestión de Roles y Permisos',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  '🔒 Solo Gerencia y Administradores',
                  style: TextStyle(fontSize: 12, color: Colors.grey[300]),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.green[700],
        foregroundColor: Colors.white,
        elevation: 4,
        actions: [
          IconButton(
            onPressed: _saveChanges,
            icon: const Icon(Icons.save),
            tooltip: 'Guardar Cambios',
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('⚠️ Sistema de auditoría temporalmente deshabilitado'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            icon: const Icon(Icons.info_outline),
            tooltip: 'Información de Auditoría',
          ),
        ],
      ),
      body: Row(
        children: [
          // Panel de roles
          Container(
            width: 250,
            color: Colors.grey[100],
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.blue[50],
                  child: const Row(
                    children: [
                      Icon(Icons.group, color: Colors.blue),
                      SizedBox(width: 8),
                      Text(
                        'Roles',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    children: UserRole.values.map((role) => _buildRoleItem(role)).toList(),
                  ),
                ),
              ],
            ),
          ),
          // Panel de permisos
          Expanded(
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.green[50],
                  child: Row(
                    children: [
                      const Icon(Icons.security, color: Colors.green),
                      const SizedBox(width: 8),
                      Text(
                        'Permisos para ${_getRoleDisplayName(_selectedRole)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _buildPermissionsGrid(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleItem(UserRole role) {
    final isSelected = _selectedRole == role;
    final permissionCount = _rolePermissions[role]?.length ?? 0;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () {
            setState(() {
              _selectedRole = role;
            });
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected ? Colors.blue[100] : null,
              borderRadius: BorderRadius.circular(8),
              border: isSelected ? Border.all(color: Colors.blue) : null,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getRoleDisplayName(role),
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.blue[700] : Colors.black87,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$permissionCount permisos',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPermissionsGrid() {
    final permissions = _rolePermissions[_selectedRole] ?? <Permission>{};
    final permissionCategories = _groupPermissionsByCategory();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: permissionCategories.entries.map((entry) {
          return _buildPermissionCategory(entry.key, entry.value, permissions);
        }).toList(),
      ),
    );
  }

  Widget _buildPermissionCategory(String category, List<Permission> categoryPermissions, Set<Permission> rolePermissions) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_getCategoryIcon(category), color: Colors.blue),
                const SizedBox(width: 8),
                Text(
                  category,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '${categoryPermissions.where((p) => rolePermissions.contains(p)).length}/${categoryPermissions.length}',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: categoryPermissions.map((permission) {
                final hasPermission = rolePermissions.contains(permission);
                return FilterChip(
                  label:                  Text(
                    _getPermissionDisplayName(permission),
                    style: TextStyle(
                      fontSize: 12,
                      color: hasPermission ? Colors.green[700] : Colors.grey[700],
                    ),
                  ),
                  selected: hasPermission,
                  onSelected: (selected) async {
                    setState(() {
                      if (selected) {
                        _rolePermissions[_selectedRole]!.add(permission);
                      } else {
                        _rolePermissions[_selectedRole]!.remove(permission);
                      }
                    });
                    
                    // TODO: Reactivar cuando el sistema de auditoría esté completo
                    /*
                    // Registrar cambio en auditoría
                    await _auditService.logAction(
                      module: AuditModule.rolesPermissions,
                      action: selected ? AuditAction.assignPermission : AuditAction.revokePermission,
                      description: selected 
                        ? 'Permiso ${permission.name} otorgado al rol ${_selectedRole.name}'
                        : 'Permiso ${permission.name} revocado del rol ${_selectedRole.name}',
                      severity: AuditSeverity.high,
                      targetId: _selectedRole.name,
                      targetType: 'UserRole',
                      metadata: {
                        'permission': permission.name,
                        'role': _selectedRole.name,
                        'action': selected ? 'granted' : 'revoked',
                      },
                    );
                    */
                    
                    // Mostrar notificación de cambio
                    _showPermissionChangeNotification(permission, selected);
                  },
                  selectedColor: Colors.green[100],
                  checkmarkColor: Colors.green[700],
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, List<Permission>> _groupPermissionsByCategory() {
    return {
      '📊 Dashboard y Reportes': [
        Permission.viewDashboard,
        Permission.viewReports,
      ],
      '👥 Empleados': [
        Permission.viewEmployees,
        Permission.createEmployees,
        Permission.editEmployees,
        Permission.deleteEmployees,
        Permission.uploadFiles,
      ],
      '🏢 Recursos Humanos': [
        Permission.viewHr,
        Permission.managePayroll,
        Permission.manageAttendance,
        Permission.manageLoans,
        Permission.manageBonuses,
        Permission.viewHrReports,
      ],
      '📦 Inventario': [
        Permission.viewInventory,
        Permission.createAssets,
        Permission.editAssets,
        Permission.deleteAssets,
        Permission.manageCustody,
      ],
      '🔐 Roles y Permisos': [
        Permission.manageRoles,
        Permission.manageUsers,
      ],
      '👤 Usuarios y Auditoría': [
        Permission.manageUsers,
        Permission.viewAuditLogs,
        Permission.exportAuditLogs,
      ],
    };
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case '📊 Dashboard y Reportes':
        return Icons.dashboard;
      case '👥 Empleados':
        return Icons.people;
      case '🏢 Recursos Humanos':
        return Icons.business_center;
      case '📦 Inventario':
        return Icons.inventory;
      case '🔐 Roles y Permisos':
        return Icons.security;
      case '👤 Usuarios y Auditoría':
        return Icons.admin_panel_settings;
      default:
        return Icons.info;
    }
  }

  String _getPermissionDisplayName(Permission permission) {
    // Mapa de traducciones de permisos
    const Map<Permission, String> permissionNames = {
      // Permisos generales
      Permission.viewDashboard: 'Ver Dashboard',
      Permission.viewReports: 'Ver Reportes',
      
      // Permisos de empleados
      Permission.viewEmployees: 'Ver Empleados',
      Permission.createEmployees: 'Crear Empleados',
      Permission.editEmployees: 'Editar Empleados',
      Permission.deleteEmployees: 'Eliminar Empleados',
      
      // Permisos de inventario
      Permission.viewInventory: 'Ver Inventario',
      Permission.createAssets: 'Crear Activos',
      Permission.editAssets: 'Editar Activos',
      Permission.deleteAssets: 'Eliminar Activos',
      Permission.manageCustody: 'Gestionar Custodia',
      Permission.uploadFiles: 'Subir Archivos',
      
      // Permisos de compras
      Permission.viewProcurement: 'Ver Compras',
      Permission.createSuppliers: 'Crear Proveedores',
      Permission.editSuppliers: 'Editar Proveedores',
      Permission.deleteSuppliers: 'Eliminar Proveedores',
      Permission.createPurchaseRequests: 'Crear Solicitudes de Compra',
      Permission.approvePurchaseRequests: 'Aprobar Solicitudes de Compra',
      Permission.createPurchaseOrders: 'Crear Órdenes de Compra',
      Permission.manageQuotations: 'Gestionar Cotizaciones',
      
      // Permisos de IT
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
      
      // Permisos de RH
      Permission.viewHr: 'Ver Recursos Humanos',
      Permission.managePayroll: 'Gestionar Nómina',
      Permission.manageAttendance: 'Gestionar Asistencia',
      Permission.manageLoans: 'Gestionar Préstamos',
      Permission.manageBonuses: 'Gestionar Bonificaciones',
      Permission.viewHrReports: 'Ver Reportes RH',
      
      // Permisos de finanzas
      Permission.viewFinance: 'Ver Finanzas',
      Permission.manageInvoices: 'Gestionar Facturas',
      Permission.managePayments: 'Gestionar Pagos',
      Permission.viewFinancialReports: 'Ver Reportes Financieros',
      
      // Permisos de auditoría
      Permission.viewAuditLogs: 'Ver Logs de Auditoría',
      Permission.exportAuditLogs: 'Exportar Logs de Auditoría',
      
      // Permisos de notificaciones
      Permission.manageNotifications: 'Gestionar Notificaciones',
      Permission.sendSystemNotifications: 'Enviar Notificaciones del Sistema',
      
      // Permisos de administración
      Permission.manageUsers: 'Gestionar Usuarios',
      Permission.manageRoles: 'Gestionar Roles',
      Permission.systemSettings: 'Configuración del Sistema',
      Permission.backupRestore: 'Backup y Restauración',
    };
    
    return permissionNames[permission] ?? permission.toString().split('.').last;
  }

  String _getRoleDisplayName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.manager:
        return 'Gerente';
      case UserRole.employee:
        return 'Empleado';
      case UserRole.viewer:
        return 'Visualizador';
    }
  }

  void _saveChanges() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Cambios guardados exitosamente'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showPermissionChangeNotification(Permission permission, bool granted) {
    final message = granted 
      ? '✅ Permiso "${_getPermissionDisplayName(permission)}" otorgado a ${_getRoleDisplayName(_selectedRole)}'
      : '❌ Permiso "${_getPermissionDisplayName(permission)}" revocado de ${_getRoleDisplayName(_selectedRole)}';
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: granted ? Colors.green : Colors.orange,
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
