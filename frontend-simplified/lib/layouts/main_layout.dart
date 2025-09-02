import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../utils/navigation_service.dart';
import '../providers/auth_provider.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  
  const MainLayout({
    super.key,
    required this.child,
  });

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  bool _isCollapsed = false;
  final _searchController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final currentRoute = GoRouterState.of(context).uri.toString();
    
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: _isCollapsed ? 70 : 250,
            child: _buildSidebar(currentRoute),
          ),
          // Main content
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                _buildBreadcrumbs(currentRoute),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(String currentRoute) {
    return Container(
      color: Colors.blue[900],
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.business,
                  color: Colors.white,
                  size: _isCollapsed ? 24 : 32,
                ),
                if (!_isCollapsed) ...[
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Sistema ERP',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Divider(color: Colors.white24),
          // Navigation items
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(8),
              children: [
                _buildNavItem(
                  Icons.dashboard,
                  'Dashboard',
                  currentRoute == '/dashboard',
                  () => NavigationService.goToDashboard(context),
                ),
                _buildNavItem(
                  Icons.people,
                  'Empleados',
                  currentRoute.startsWith('/employees'),
                  () => NavigationService.goToEmployees(context),
                ),
                _buildNavItem(
                  Icons.inventory,
                  'Activos',
                  currentRoute.startsWith('/assets'),
                  () => NavigationService.goToAssets(context),
                ),
                _buildNavItem(
                  Icons.assignment_ind,
                  'Resguardos',
                  currentRoute.startsWith('/custody'),
                  () => NavigationService.goToCustody(context),
                ),
                _buildNavItem(
                  Icons.store,
                  'Inventario',
                  currentRoute.startsWith('/inventory'),
                  () => NavigationService.goToInventory(context),
                ),
                // NOTE: Modules hidden in simplified version
                // _buildNavItem(
                //   Icons.shopping_cart,
                //   'Compras',
                //   currentRoute.startsWith('/procurement'),
                //   () => NavigationService.goToProcurement(context),
                // ),
                // _buildNavItem(
                //   Icons.analytics,
                //   'Reportes',
                //   currentRoute.startsWith('/reports'),
                //   () => NavigationService.goToReports(context),
                // ),
                // _buildNavItem(
                //   Icons.computer,
                //   'IT',
                //   currentRoute.startsWith('/it'),
                //   () => NavigationService.goToIT(context),
                // ),
                _buildNavItem(
                  Icons.security,
                  'Auditoría',
                  currentRoute.startsWith('/audit'),
                  () => NavigationService.goToAudit(context),
                ),
                _buildNavItem(
                  Icons.schedule,
                  'Asistencia',
                  currentRoute.startsWith('/attendance'),
                  () => NavigationService.goToAttendance(context),
                ),
                const Divider(color: Colors.white24),
                _buildNavItem(
                  Icons.settings,
                  'Configuración',
                  currentRoute.startsWith('/settings'),
                  () => NavigationService.goToSettings(context),
                ),
                _buildNavItem(
                  Icons.help,
                  'Ayuda',
                  currentRoute.startsWith('/help'),
                  () => NavigationService.goToHelp(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String title, bool isSelected, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.white),
      title: _isCollapsed ? null : Text(title, style: const TextStyle(color: Colors.white)),
      selected: isSelected,
      selectedTileColor: Colors.blue[700],
      onTap: onTap,
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            spreadRadius: 1,
            blurRadius: 3,
          ),
        ],
      ),
      child: Row(
        children: [
          // Toggle sidebar button
          IconButton(
            icon: Icon(_isCollapsed ? Icons.menu : Icons.menu_open),
            onPressed: () => setState(() => _isCollapsed = !_isCollapsed),
          ),
          const SizedBox(width: 16),
          // Search bar
          Expanded(
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
              ),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Buscar empleados, activos, productos...',
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          // Notifications
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => _showNotifications(),
          ),
          const SizedBox(width: 8),
          // Profile
          PopupMenuButton(
            offset: const Offset(0, 40),
            child: const CircleAvatar(
              radius: 18,
              backgroundColor: Colors.blue,
              child: Icon(Icons.person, color: Colors.white),
            ),
            itemBuilder: (context) => [
              PopupMenuItem(
                onTap: () => NavigationService.goToProfile(context),
                child: const ListTile(
                  leading: Icon(Icons.person),
                  title: Text('Perfil'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                onTap: () => NavigationService.goToSettings(context),
                child: const ListTile(
                  leading: Icon(Icons.settings),
                  title: Text('Configuración'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
              PopupMenuItem(
                onTap: () async {
                  final authProvider = context.read<AuthProvider>();
                  await authProvider.logout();
                  if (context.mounted) {
                    context.go('/login');
                  }
                },
                child: const ListTile(
                  leading: Icon(Icons.logout),
                  title: Text('Cerrar sesión'),
                  contentPadding: EdgeInsets.zero,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBreadcrumbs(String currentRoute) {
    final breadcrumbs = NavigationService.getBreadcrumbs(currentRoute);
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          for (int i = 0; i < breadcrumbs.length; i++) ...[
            if (i > 0) ...[
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, size: 16, color: Colors.grey),
              const SizedBox(width: 8),
            ],
            InkWell(
              onTap: () => NavigationService.navigateTo(context, breadcrumbs[i].route),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: i == breadcrumbs.length - 1 ? Colors.blue[100] : Colors.grey[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(breadcrumbs[i].icon, size: 16),
                    const SizedBox(width: 4),
                    Text(breadcrumbs[i].title),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showNotifications() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Notificaciones'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.info),
              title: Text('Nuevo empleado registrado'),
              subtitle: Text('Juan Pérez - Hace 2 horas'),
            ),
            ListTile(
              leading: Icon(Icons.warning),
              title: Text('Activo requiere mantenimiento'),
              subtitle: Text('Laptop Dell - Vence mañana'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
