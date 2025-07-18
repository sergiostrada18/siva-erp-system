import 'package:flutter/material.dart';
import '../models/permissions.dart';

class RolePermissionManagementScreen extends StatefulWidget {
  const RolePermissionManagementScreen({super.key});

  @override
  State<RolePermissionManagementScreen> createState() => _RolePermissionManagementScreenState();
}

class _RolePermissionManagementScreenState extends State<RolePermissionManagementScreen> {
  UserRole _selectedRole = UserRole.admin;
  final Map<UserRole, Set<Permission>> _rolePermissions = {};

  @override
  void initState() {
    super.initState();
    _initializeRolePermissions();
  }

  void _initializeRolePermissions() {
    // Inicializar con permisos básicos por defecto
    _rolePermissions[UserRole.admin] = {
      Permission.viewDashboard,
      Permission.viewEmployees,
      Permission.createEmployees,
      Permission.editEmployees,
      Permission.deleteEmployees,
      Permission.viewInventory,
      Permission.createAssets,
      Permission.editAssets,
      Permission.deleteAssets,
      Permission.manageCustody,
      Permission.viewHr,
      Permission.viewReports,
      Permission.viewAuditLogs,
      Permission.manageRoles,
      Permission.uploadFiles,
    };
    
    _rolePermissions[UserRole.manager] = {
      Permission.viewDashboard,
      Permission.viewEmployees,
      Permission.createEmployees,
      Permission.editEmployees,
      Permission.viewInventory,
      Permission.createAssets,
      Permission.editAssets,
      Permission.manageCustody,
      Permission.viewHr,
      Permission.viewReports,
      Permission.uploadFiles,
    };
    
    _rolePermissions[UserRole.employee] = {
      Permission.viewDashboard,
      Permission.viewEmployees,
      Permission.viewInventory,
      Permission.uploadFiles,
    };
    
    _rolePermissions[UserRole.viewer] = {
      Permission.viewDashboard,
      Permission.viewEmployees,
      Permission.viewInventory,
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Roles y Permisos'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            onPressed: _saveChanges,
            icon: const Icon(Icons.save),
            tooltip: 'Guardar Cambios',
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
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _rolePermissions[_selectedRole]!.add(permission);
                      } else {
                        _rolePermissions[_selectedRole]!.remove(permission);
                      }
                    });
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
      'Dashboard y Reportes': [
        Permission.viewDashboard,
        Permission.viewReports,
      ],
      'Empleados': [
        Permission.viewEmployees,
        Permission.createEmployees,
        Permission.editEmployees,
        Permission.deleteEmployees,
      ],
      'Inventario': [
        Permission.viewInventory,
        Permission.createAssets,
        Permission.editAssets,
        Permission.deleteAssets,
        Permission.manageCustody,
        Permission.uploadFiles,
      ],
      'Recursos Humanos': [
        Permission.viewHr,
        Permission.managePayroll,
        Permission.manageAttendance,
        Permission.manageLoans,
        Permission.manageBonuses,
        Permission.viewHrReports,
      ],
      'Compras': [
        Permission.viewProcurement,
        Permission.createSuppliers,
        Permission.editSuppliers,
        Permission.deleteSuppliers,
      ],
      'TI': [
        Permission.viewItAssets,
        Permission.viewItTickets,
      ],
      'Izaje': [
        Permission.manageLiftingEquipment,
      ],
      'Finanzas': [
        Permission.viewFinance,
        Permission.manageInvoices,
        Permission.managePayments,
        Permission.viewFinancialReports,
      ],
      'Auditoría': [
        Permission.viewAuditLogs,
        Permission.exportAuditLogs,
      ],
      'Administración': [
        Permission.manageUsers,
        Permission.manageRoles,
        Permission.systemSettings,
        Permission.backupRestore,
        Permission.manageNotifications,
        Permission.sendSystemNotifications,
      ],
    };
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Dashboard y Reportes':
        return Icons.dashboard;
      case 'Empleados':
        return Icons.people;
      case 'Inventario':
        return Icons.inventory;
      case 'Recursos Humanos':
        return Icons.group_work;
      case 'Compras':
        return Icons.shopping_cart;
      case 'TI':
        return Icons.computer;
      case 'Izaje':
        return Icons.construction;
      case 'Finanzas':
        return Icons.attach_money;
      case 'Auditoría':
        return Icons.history;
      case 'Administración':
        return Icons.admin_panel_settings;
      default:
        return Icons.security;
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
}
