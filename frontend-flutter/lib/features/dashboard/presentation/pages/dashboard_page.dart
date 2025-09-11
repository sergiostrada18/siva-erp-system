import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../../features/auth/presentation/bloc/auth_event.dart';
import '../../../../features/auth/presentation/bloc/auth_state.dart';
import '../../../../shared/components/custom_button.dart';
import '../../../../shared/themes/app_theme.dart';

/// Dashboard page
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int _selectedIndex = 0;

  final List<NavigationItem> _navigationItems = [
    NavigationItem(
      icon: Icons.dashboard_outlined,
      selectedIcon: Icons.dashboard,
      label: 'Dashboard',
      route: RouteConstants.dashboard,
    ),
    NavigationItem(
      icon: Icons.people_outlined,
      selectedIcon: Icons.people,
      label: 'Empleados',
      route: RouteConstants.employees,
    ),
    NavigationItem(
      icon: Icons.inventory_outlined,
      selectedIcon: Icons.inventory,
      label: 'Activos',
      route: RouteConstants.assets,
    ),
    NavigationItem(
      icon: Icons.assignment_outlined,
      selectedIcon: Icons.assignment,
      label: 'Custodia',
      route: RouteConstants.custody,
    ),
    NavigationItem(
      icon: Icons.computer_outlined,
      selectedIcon: Icons.computer,
      label: 'IT',
      route: RouteConstants.itAssets,
    ),
    NavigationItem(
      icon: Icons.local_shipping_outlined,
      selectedIcon: Icons.local_shipping,
      label: 'Logística',
      route: RouteConstants.logistics,
    ),
  ];

  void _onNavigationTap(int index) {
    setState(() {
      _selectedIndex = index;
    });
    
    // Navigate to the actual route for employees
    if (index == 1) {
      context.go(_navigationItems[index].route);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          context.go(RouteConstants.login);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_navigationItems[_selectedIndex].label),
          actions: [
            BlocBuilder<AuthBloc, AuthState>(
              builder: (context, state) {
                if (state is AuthAuthenticated) {
                  return PopupMenuButton<String>(
                    icon: const CircleAvatar(
                      child: Icon(Icons.person),
                    ),
                    onSelected: (value) {
                      switch (value) {
                        case 'profile':
                          context.push(RouteConstants.profile);
                          break;
                        case 'settings':
                          context.push(RouteConstants.settings);
                          break;
                        case 'logout':
                          context.read<AuthBloc>().add(const AuthLogoutRequested());
                          break;
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        value: 'profile',
                        child: Row(
                          children: [
                            const Icon(Icons.person_outlined),
                            const SizedBox(width: UIConstants.spacingS),
                            Text('Perfil - ${state.user.fullName}'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'settings',
                        child: Row(
                          children: [
                            Icon(Icons.settings_outlined),
                            SizedBox(width: UIConstants.spacingS),
                            Text('Configuración'),
                          ],
                        ),
                      ),
                      const PopupMenuDivider(),
                      const PopupMenuItem(
                        value: 'logout',
                        child: Row(
                          children: [
                            Icon(Icons.logout_outlined),
                            SizedBox(width: UIConstants.spacingS),
                            Text('Cerrar Sesión'),
                          ],
                        ),
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
        body: _buildBody(),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onNavigationTap,
          type: BottomNavigationBarType.fixed,
          items: _navigationItems
              .map((item) => BottomNavigationBarItem(
                    icon: Icon(item.icon),
                    activeIcon: Icon(item.selectedIcon),
                    label: item.label,
                  ))
              .toList(),
        ),
      ),
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardContent();
      case 1:
        return _buildPlaceholder('Módulo de Empleados', Icons.people);
      case 2:
        return _buildPlaceholder('Módulo de Activos', Icons.inventory);
      case 3:
        return _buildPlaceholder('Módulo de Custodia', Icons.assignment);
      case 4:
        return _buildPlaceholder('Módulo de IT', Icons.computer);
      case 5:
        return _buildPlaceholder('Módulo de Logística', Icons.local_shipping);
      default:
        return _buildDashboardContent();
    }
  }

  Widget _buildDashboardContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(UIConstants.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome section
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              if (state is AuthAuthenticated) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(UIConstants.spacingM),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '¡Bienvenido, ${state.user.fullName}!',
                          style: AppTextStyles.h4,
                        ),
                        const SizedBox(height: UIConstants.spacingS),
                        Text(
                          'Rol: ${state.user.role}',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          
          const SizedBox(height: UIConstants.spacingM),
          
          // Quick stats
          Text(
            'Resumen Rápido',
            style: AppTextStyles.h5,
          ),
          
          const SizedBox(height: UIConstants.spacingM),
          
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: UIConstants.spacingM,
            mainAxisSpacing: UIConstants.spacingM,
            children: [
              _buildStatCard('Empleados', '45', Icons.people, Colors.blue),
              _buildStatCard('Activos', '128', Icons.inventory, Colors.green),
              _buildStatCard('Custodias', '23', Icons.assignment, Colors.orange),
              _buildStatCard('Tickets IT', '8', Icons.computer, Colors.purple),
            ],
          ),
          
          const SizedBox(height: UIConstants.spacingL),
          
          // Quick actions
          Text(
            'Acciones Rápidas',
            style: AppTextStyles.h5,
          ),
          
          const SizedBox(height: UIConstants.spacingM),
          
          Wrap(
            spacing: UIConstants.spacingM,
            runSpacing: UIConstants.spacingM,
            children: [
              CustomButton(
                text: 'Nuevo Empleado',
                icon: Icons.person_add,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Función próximamente disponible')),
                  );
                },
              ),
              CustomButton(
                text: 'Nuevo Activo',
                icon: Icons.add_box,
                variant: ButtonVariant.secondary,
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Función próximamente disponible')),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(UIConstants.spacingM),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: UIConstants.iconL,
              color: color,
            ),
            const SizedBox(height: UIConstants.spacingS),
            Text(
              value,
              style: AppTextStyles.h3.copyWith(color: color),
            ),
            const SizedBox(height: UIConstants.spacingXS),
            Text(
              title,
              style: AppTextStyles.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder(String title, IconData icon) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: AppTheme.textHint,
          ),
          const SizedBox(height: UIConstants.spacingM),
          Text(
            title,
            style: AppTextStyles.h5.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: UIConstants.spacingS),
          Text(
            'Próximamente disponible',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppTheme.textHint,
            ),
          ),
        ],
      ),
    );
  }
}

/// Navigation item model
class NavigationItem {
  const NavigationItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;
}