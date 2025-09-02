import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../widgets/permission_guard.dart';
import '../models/permissions.dart';
import '../widgets/notification_widget.dart';

class DashboardShell extends StatefulWidget {
  final Widget child;

  const DashboardShell({
    super.key,
    required this.child,
  });

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  bool _isSidebarExpanded = true;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _expandedMenus = <String>{};

  @override
  void initState() {
    super.initState();
    // Expandir automáticamente los menus que contienen la ruta actual
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateExpandedMenus();
    });
  }

  void _updateExpandedMenus() {
    final currentLocation = GoRouterState.of(context).fullPath ?? '/dashboard';
    
    setState(() {
      // No limpiar los menús expandidos manualmente, solo agregar los relevantes
      if (currentLocation.startsWith('/dashboard/hr') && !_expandedMenus.contains('/dashboard/hr')) {
        _expandedMenus.add('/dashboard/hr');
      }
      if ((currentLocation.startsWith('/dashboard/inventory') || 
          currentLocation.startsWith('/dashboard/assets') || 
          currentLocation.startsWith('/dashboard/custody')) && !_expandedMenus.contains('/dashboard/inventory')) {
        _expandedMenus.add('/dashboard/inventory');
      }
      if (currentLocation.startsWith('/dashboard/logistics') && !_expandedMenus.contains('/dashboard/logistics')) {
        _expandedMenus.add('/dashboard/logistics');
      }
      if (currentLocation.startsWith('/dashboard/it-management') && !_expandedMenus.contains('/dashboard/it-management')) {
        _expandedMenus.add('/dashboard/it-management');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      appBar: _buildAppBar(context),
      body: Row(
        children: [
          _buildSidebar(context),
          Expanded(
            child: Column(
              children: [
                _buildBreadcrumbs(context),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      elevation: 2,
      backgroundColor: Colors.white,
      foregroundColor: Colors.black87,
      leading: IconButton(
        icon: Icon(_isSidebarExpanded ? Icons.menu_open : Icons.menu),
        onPressed: () {
          setState(() {
            _isSidebarExpanded = !_isSidebarExpanded;
          });
        },
      ),
      title: Row(
        children: [
          const Icon(
            Icons.business,
            size: 32,
            color: Colors.white,
          ),
          const SizedBox(width: 12),
          const Text(
            'Sistema ERP',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
            ),
          ),
        ],
      ),
      centerTitle: false,
      actions: [
        // Búsqueda global
        Container(
          width: 300,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar empleados, activos, proveedores...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () => _searchController.clear(),
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[100],
              contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            onSubmitted: _performGlobalSearch,
          ),
        ),
        
        // Notificaciones
        const NotificationWidget(),
        
        // Perfil de usuario
        Consumer<AuthProvider>(
          builder: (context, authProvider, child) {
            return PopupMenuButton<String>(
              onSelected: (value) async {
                switch (value) {
                  case 'profile':
                    // Navegar a perfil
                    break;
                  case 'settings':
                    // Navegar a configuración
                    break;
                  case 'logout':
                    await _logout(context);
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: Theme.of(context).primaryColor,
                        child: Text(
                          authProvider.user?.fullName.substring(0, 1).toUpperCase() ?? 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              authProvider.user?.fullName ?? 'Usuario',
                              style: const TextStyle(fontWeight: FontWeight.w500),
                            ),
                            Text(
                              authProvider.user?.email ?? '',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'profile',
                  child: Row(
                    children: [
                      Icon(Icons.person_outline),
                      SizedBox(width: 12),
                      Text('Mi Perfil'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'settings',
                  child: Row(
                    children: [
                      Icon(Icons.settings_outlined),
                      SizedBox(width: 12),
                      Text('Configuración'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(Icons.logout),
                      SizedBox(width: 12),
                      Text('Cerrar Sesión'),
                    ],
                  ),
                ),
              ],
              child: Container(
                margin: const EdgeInsets.only(right: 16),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: Theme.of(context).primaryColor,
                      child: Text(
                        authProvider.user?.fullName.substring(0, 1).toUpperCase() ?? 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      authProvider.user?.fullName.split(' ').first ?? 'Usuario',
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_drop_down, size: 20),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSidebar(BuildContext context) {
    final currentLocation = GoRouterState.of(context).fullPath ?? '/dashboard';
    
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: _isSidebarExpanded ? 280 : 70,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          right: BorderSide(color: Colors.grey[300]!),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(2, 0),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header del sidebar
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.business, color: Colors.blue[600], size: 24),
                if (_isSidebarExpanded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'ERP System',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.grey[800],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          // Contenido scrolleable
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
          // Dashboard principal
          _buildSidebarItem(
            context: context,
            icon: Icons.dashboard,
            title: 'Dashboard',
            route: '/dashboard',
            isSelected: currentLocation == '/dashboard',
          ),
          
          const SizedBox(height: 16),
          
          // Sección: Gestión de Personal
          _buildSidebarSection('GESTIÓN DE PERSONAL'),
          PermissionMenuItem(
            permission: Permission.viewEmployees,
            child: _buildSidebarItem(
              context: context,
              icon: Icons.people,
              title: 'Empleados',
              route: '/dashboard/employees',
              isSelected: currentLocation.startsWith('/dashboard/employees'),
            ),
          ),
          PermissionMenuItem(
            permission: Permission.viewHr,
            child: _buildSidebarItem(
              context: context,
              icon: Icons.group_work,
              title: 'Recursos Humanos',
              route: '/dashboard/hr',
              isSelected: currentLocation.startsWith('/dashboard/hr'),
              hasSubmenu: true,
              submenuItems: [
                _buildSubmenuItem(context, 'Nómina Semanal', '/dashboard/hr/weekly-payroll', Icons.date_range),
                _buildSubmenuItem(context, 'Bonificaciones', '/dashboard/hr/bonuses', Icons.card_giftcard),
                _buildSubmenuItem(context, 'Horas Extras', '/dashboard/hr/overtime', Icons.schedule),
                _buildSubmenuItem(context, 'Préstamos', '/dashboard/hr/loans', Icons.account_balance),
                _buildSubmenuItem(context, 'Asistencia', '/dashboard/hr/attendance', Icons.access_time),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Sección: Gestión de Proyectos
          _buildSidebarSection('GESTIÓN DE PROYECTOS'),
          PermissionMenuItem(
            permission: Permission.viewInventory, // TODO: Add specific task permissions
            child: _buildSidebarItem(
              context: context,
              icon: Icons.task_alt,
              title: 'Gestión de Tareas',
              route: '/dashboard/tasks',
              isSelected: currentLocation.startsWith('/dashboard/tasks'),
              hasSubmenu: true,
              submenuItems: [
                PermissionMenuItem(
                  permission: Permission.viewInventory,
                  child: _buildSubmenuItem(context, 'Dashboard', '/dashboard/tasks', Icons.dashboard),
                ),
                PermissionMenuItem(
                  permission: Permission.viewInventory,
                  child: _buildSubmenuItem(context, 'Mis Tareas', '/dashboard/tasks/my', Icons.assignment_ind),
                ),
                PermissionMenuItem(
                  permission: Permission.viewInventory,
                  child: _buildSubmenuItem(context, 'Todas las Tareas', '/dashboard/tasks/all', Icons.assignment),
                ),
                PermissionMenuItem(
                  permission: Permission.viewInventory,
                  child: _buildSubmenuItem(context, 'Crear Tarea', '/dashboard/tasks/create', Icons.add_task),
                ),
              ],
            ),
          ),
          PermissionMenuItem(
            permission: Permission.viewInventory, // TODO: Add specific HSE permissions
            child: _buildSidebarItem(
              context: context,
              icon: Icons.security,
              title: 'HSE',
              route: '/dashboard/hse',
              isSelected: currentLocation.startsWith('/dashboard/hse'),
              hasSubmenu: true,
              submenuItems: [
                PermissionMenuItem(
                  permission: Permission.viewInventory,
                  child: _buildSubmenuItem(context, 'Dashboard', '/dashboard/hse', Icons.dashboard),
                ),
                PermissionMenuItem(
                  permission: Permission.viewInventory,
                  child: _buildSubmenuItem(context, 'Incidentes', '/dashboard/hse/incidents', Icons.warning),
                ),
                PermissionMenuItem(
                  permission: Permission.viewInventory,
                  child: _buildSubmenuItem(context, 'Capacitaciones', '/dashboard/hse/training', Icons.school),
                ),
                PermissionMenuItem(
                  permission: Permission.viewInventory,
                  child: _buildSubmenuItem(context, 'Equipos de Seguridad', '/dashboard/hse/equipment', Icons.health_and_safety),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Sección: Gestión de Recursos
          _buildSidebarSection('GESTIÓN DE RECURSOS'),
          PermissionMenuItem(
            permission: Permission.viewInventory,
            child: _buildSidebarItem(
              context: context,
              icon: Icons.inventory_2,
              title: 'Inventario',
              route: '/dashboard/inventory',
              isSelected: currentLocation.startsWith('/dashboard/inventory'),
              hasSubmenu: true,
              submenuItems: [
                PermissionMenuItem(
                  anyPermissions: [Permission.viewInventory, Permission.createAssets],
                  child: _buildSubmenuItem(context, 'Activos', '/dashboard/assets', Icons.devices),
                ),
                PermissionMenuItem(
                  permission: Permission.viewInventory,
                  child: _buildSubmenuItem(context, 'Almacén', '/dashboard/inventory', Icons.warehouse),
                ),
                PermissionMenuItem(
                  permission: Permission.manageCustody,
                  child: _buildSubmenuItem(context, 'Resguardos', '/dashboard/custody', Icons.assignment),
                ),
              ],
            ),
          ),
          PermissionMenuItem(
            permission: Permission.viewProcurement,
            child: _buildSidebarItem(
              context: context,
              icon: Icons.shopping_cart,
              title: 'Compras',
              route: '/dashboard/procurement',
              isSelected: currentLocation.startsWith('/dashboard/procurement'),
            ),
          ),

          const SizedBox(height: 16),

          // Sección: Proyectos y Construcción
          _buildSidebarSection('PROYECTOS Y CONSTRUCCIÓN'),
          PermissionMenuItem(
            permission: Permission.viewInventory, // TODO: Add specific construction permissions
            child: _buildSidebarItem(
              context: context,
              icon: Icons.engineering,
              title: 'Construcción',
              route: '/dashboard/construction',
              isSelected: currentLocation.startsWith('/dashboard/construction'),
              hasSubmenu: true,
              submenuItems: [
                PermissionMenuItem(
                  permission: Permission.viewInventory, // TODO: Add specific construction permissions
                  child: _buildSubmenuItem(context, 'Dashboard', '/dashboard/construction', Icons.dashboard),
                ),
                PermissionMenuItem(
                  permission: Permission.viewInventory, // TODO: Add specific construction permissions
                  child: _buildSubmenuItem(context, 'Proyectos', '/dashboard/construction/projects', Icons.business),
                ),
                PermissionMenuItem(
                  permission: Permission.viewInventory, // TODO: Add specific construction permissions
                  child: _buildSubmenuItem(context, 'Supervisores', '/dashboard/construction/supervisors', Icons.person),
                ),
                PermissionMenuItem(
                  permission: Permission.viewInventory, // TODO: Add specific construction permissions
                  child: _buildSubmenuItem(context, 'Tareas', '/dashboard/construction/tasks', Icons.task),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Sección: Sistemas
          _buildSidebarSection('SISTEMAS'),
          PermissionMenuItem(
            anyPermissions: [Permission.viewItAssets, Permission.viewItTickets],
            child: _buildSidebarItem(
              context: context,
              icon: Icons.computer,
              title: 'TI',
              route: '/dashboard/it',
              isSelected: currentLocation.startsWith('/dashboard/it'),
            ),
          ),
          // Nuevo módulo de Gestión de TI con notificaciones push
          PermissionMenuItem(
            anyPermissions: [Permission.viewItAssets, Permission.viewItTickets],
            child: _buildSidebarItem(
              context: context,
              icon: Icons.laptop_mac,
              title: 'Gestión de TI',
              route: '/dashboard/it-management',
              isSelected: currentLocation.startsWith('/dashboard/it-management'),
            ),
          ),
          // Módulo de Izaje (temporalmente sin permisos estrictos)
          _buildSidebarItem(
            context: context,
            icon: Icons.precision_manufacturing,
            title: 'Izaje',
            route: '/dashboard/lifting',
            isSelected: currentLocation.startsWith('/dashboard/lifting'),
            hasSubmenu: true,
            submenuItems: [
              _buildSubmenuItem(context, 'Calculadora', '/dashboard/lifting', Icons.calculate),
              _buildSubmenuItem(context, 'Equipos', '/dashboard/lifting/equipment', Icons.build),
              _buildSubmenuItem(context, 'Reportes', '/dashboard/lifting/reports', Icons.analytics),
            ],
          ),
          PermissionMenuItem(
            permission: Permission.viewReports,
            child: _buildSidebarItem(
              context: context,
              icon: Icons.report,
              title: 'Reportes',
              route: '/dashboard/reports',
              isSelected: currentLocation == '/dashboard/reports',
            ),
          ),
          // Auditoría - Siempre visible para administradores
          PermissionMenuItem(
            permission: Permission.viewAuditLogs,
            child: _buildSidebarItem(
              context: context,
              icon: Icons.history,
              title: 'Auditoría',
              route: '/dashboard/audit-logs',
              isSelected: currentLocation == '/dashboard/audit-logs',
            ),
          ),
          // Gestión de Roles y Permisos - Solo administradores
          PermissionMenuItem(
            permission: Permission.manageRoles,
            child: _buildSidebarItem(
              context: context,
              icon: Icons.admin_panel_settings,
              title: 'Roles y Permisos',
              route: '/dashboard/role-permissions',
              isSelected: currentLocation == '/dashboard/role-permissions',
            ),
          ),
          // Gestión de Usuarios - Solo administradores
          PermissionMenuItem(
            permission: Permission.manageUsers,
            child: _buildSidebarItem(
              context: context,
              icon: Icons.people_alt,
              title: 'Gestión de Usuarios',
              route: '/dashboard/user-management',
              isSelected: currentLocation == '/dashboard/user-management',
            ),
          ),

          const SizedBox(height: 16),

          // Sección: Logística y Mantenimiento
          _buildSidebarSection('LOGÍSTICA Y MANTENIMIENTO'),
          PermissionMenuItem(
            permission: Permission.viewLogistics,
            child: _buildSidebarItem(
              context: context,
              icon: Icons.local_shipping,
              title: 'Logística',
              route: '/dashboard/logistics',
              isSelected: currentLocation.startsWith('/dashboard/logistics'),
              hasSubmenu: true,
              submenuItems: [
                PermissionMenuItem(
                  permission: Permission.viewLogistics,
                  child: _buildSubmenuItem(context, 'Dashboard', '/dashboard/logistics', Icons.dashboard),
                ),
                PermissionMenuItem(
                  anyPermissions: [Permission.viewLogistics, Permission.createLogisticsAssets],
                  child: _buildSubmenuItem(context, 'Activos', '/dashboard/logistics/assets', Icons.directions_car),
                ),
                PermissionMenuItem(
                  permission: Permission.manageMaintenance,
                  child: _buildSubmenuItem(context, 'Mantenimiento', '/dashboard/logistics/maintenance', Icons.build),
                ),
                PermissionMenuItem(
                  permission: Permission.viewFuelRecords,
                  child: _buildSubmenuItem(context, 'Combustible', '/dashboard/logistics/fuel', Icons.local_gas_station),
                ),
                PermissionMenuItem(
                  permission: Permission.manageInsurance,
                  child: _buildSubmenuItem(context, 'Seguros', '/dashboard/logistics/insurance', Icons.security),
                ),
              ],
            ),
          ),

                ],
              ),
            ),
          ),
          
          // Footer del sidebar
          if (_isSidebarExpanded) ...[
            Container(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    'Sistema ERP v1.0',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '© 2025 - Todos los derechos reservados',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSidebarSection(String title) {
    if (!_isSidebarExpanded) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      width: double.infinity,
      child: Text(
        title,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey[600],
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSidebarItem({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String route,
    required bool isSelected,
    bool hasSubmenu = false,
    List<Widget>? submenuItems,
  }) {
    final isExpanded = _expandedMenus.contains(route);
    
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                if (hasSubmenu) {
                  setState(() {
                    if (isExpanded) {
                      _expandedMenus.remove(route);
                    } else {
                      _expandedMenus.add(route);
                    }
                  });
                  // También navegar al elemento principal
                  context.go(route);
                } else {
                  context.go(route);
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  color: isSelected ? Theme.of(context).primaryColor.withValues(alpha: 0.1) : null,
                  borderRadius: BorderRadius.circular(8),
                  border: isSelected ? Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.3)) : null,
                ),
                child: Row(
                  children: [
                    Icon(
                      icon,
                      size: 22,
                      color: isSelected ? Theme.of(context).primaryColor : Colors.grey[700],
                    ),
                    if (_isSidebarExpanded) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          title,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                            color: isSelected ? Theme.of(context).primaryColor : Colors.grey[800],
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (hasSubmenu)
                        Icon(
                          isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                          size: 20,
                          color: Colors.grey[600],
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (hasSubmenu && submenuItems != null && _isSidebarExpanded && isExpanded)
          ...submenuItems,
      ],
    );
  }

  Widget _buildSubmenuItem(BuildContext context, String title, String route, IconData icon) {
    final currentLocation = GoRouterState.of(context).fullPath ?? '';
    final isSelected = currentLocation == route;
    
    return Container(
      margin: const EdgeInsets.only(left: 24, right: 8, top: 2, bottom: 2),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: () => context.go(route),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? Theme.of(context).primaryColor.withValues(alpha: 0.1) : null,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected ? Theme.of(context).primaryColor : Colors.grey[600],
                ),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                    color: isSelected ? Theme.of(context).primaryColor : Colors.grey[700],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBreadcrumbs(BuildContext context) {
    final currentLocation = GoRouterState.of(context).fullPath ?? '/dashboard';
    final breadcrumbs = _generateBreadcrumbs(currentLocation);
    
    if (breadcrumbs.length <= 1) return const SizedBox.shrink();
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        border: Border(bottom: BorderSide(color: Colors.grey[200]!)),
      ),
      child: Row(
        children: [
          Icon(Icons.home, size: 16, color: Colors.grey[600]),
          for (int i = 0; i < breadcrumbs.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, size: 16, color: Colors.grey[400]),
              const SizedBox(width: 8),
            ],
            if (i == breadcrumbs.length - 1)
              Text(
                breadcrumbs[i].title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).primaryColor,
                ),
              )
            else
              InkWell(
                onTap: () => context.go(breadcrumbs[i].route),
                child: Text(
                  breadcrumbs[i].title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  List<BreadcrumbItem> _generateBreadcrumbs(String route) {
    final breadcrumbs = <BreadcrumbItem>[
      BreadcrumbItem('Dashboard', '/dashboard'),
    ];
    
    if (route.startsWith('/dashboard/employees')) {
      breadcrumbs.add(BreadcrumbItem('Empleados', '/dashboard/employees'));
    } else if (route.startsWith('/dashboard/hr')) {
      breadcrumbs.add(BreadcrumbItem('Recursos Humanos', '/dashboard/hr'));
      if (route.contains('/payroll')) {
        breadcrumbs.add(BreadcrumbItem('Nómina', '/dashboard/hr/payroll'));
      } else if (route.contains('/bonuses')) {
        breadcrumbs.add(BreadcrumbItem('Bonificaciones', '/dashboard/hr/bonuses'));
      } else if (route.contains('/overtime')) {
        breadcrumbs.add(BreadcrumbItem('Horas Extras', '/dashboard/hr/overtime'));
      } else if (route.contains('/loans')) {
        breadcrumbs.add(BreadcrumbItem('Préstamos', '/dashboard/hr/loans'));
      }
    } else if (route.startsWith('/dashboard/inventory') || route.startsWith('/dashboard/assets') || route.startsWith('/dashboard/custody')) {
      breadcrumbs.add(BreadcrumbItem('Inventario', '/dashboard/inventory'));
    } else if (route.startsWith('/dashboard/procurement')) {
      breadcrumbs.add(BreadcrumbItem('Compras', '/dashboard/procurement'));
    } else if (route.startsWith('/dashboard/it')) {
      breadcrumbs.add(BreadcrumbItem('TI', '/dashboard/it'));
    } else if (route.startsWith('/dashboard/attendance')) {
      breadcrumbs.add(BreadcrumbItem('Asistencia', '/dashboard/attendance'));
    } else if (route.startsWith('/dashboard/reports')) {
      breadcrumbs.add(BreadcrumbItem('Reportes', '/dashboard/reports'));
    } else if (route.startsWith('/dashboard/audit-logs')) {
      breadcrumbs.add(BreadcrumbItem('Auditoría', '/dashboard/audit-logs'));
    }
    
    return breadcrumbs;
  }

  void _performGlobalSearch(String query) {
    if (query.trim().isEmpty) return;
    
    // Implementar lógica de búsqueda global
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Búsqueda: "$query"'),
        content: const Text('Funcionalidad de búsqueda global en desarrollo...'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar Sesión'),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Cerrar Sesión'),
          ),
        ],
      ),
    );
    
    if (confirmed == true && mounted) {
      await Provider.of<AuthProvider>(context, listen: false).logout();
      if (mounted) {
        context.go('/login');
      }
    }
  }
}

class BreadcrumbItem {
  final String title;
  final String route;
  
  BreadcrumbItem(this.title, this.route);
}
