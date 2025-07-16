import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../../../features/auth/presentation/bloc/auth_state.dart';
import '../../../../features/auth/presentation/pages/login_page.dart';
import '../../../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../../../features/employee/presentation/pages/employee_list_page.dart';

/// App router configuration
class AppRouter {
  static GoRouter createRouter(AuthBloc authBloc) {
    return GoRouter(
      initialLocation: RouteConstants.login,
      redirect: (context, state) {
        final isLoggedIn = authBloc.state is AuthAuthenticated;
        final isLoggingIn = state.matchedLocation == RouteConstants.login;

        // If not logged in and trying to access protected route
        if (!isLoggedIn && !isLoggingIn) {
          return RouteConstants.login;
        }

        // If logged in and trying to access login page
        if (isLoggedIn && isLoggingIn) {
          return RouteConstants.dashboard;
        }

        return null;
      },
      refreshListenable: AuthStateNotifier(authBloc),
      routes: [
        // Authentication routes
        GoRoute(
          path: RouteConstants.login,
          name: 'login',
          builder: (context, state) => const LoginPage(),
        ),

        // Dashboard route
        GoRoute(
          path: RouteConstants.dashboard,
          name: 'dashboard',
          builder: (context, state) => const DashboardPage(),
        ),

        // Employee management routes
        GoRoute(
          path: RouteConstants.employees,
          name: 'employees',
          builder: (context, state) => const EmployeeListPage(),
        ),

        GoRoute(
          path: RouteConstants.employeeDetail,
          name: 'employee-detail',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return Placeholder(); // TODO: Implement
          },
        ),

        // Asset management routes
        GoRoute(
          path: RouteConstants.assets,
          name: 'assets',
          builder: (context, state) => const Placeholder(), // TODO: Implement
        ),

        GoRoute(
          path: RouteConstants.assetDetail,
          name: 'asset-detail',
          builder: (context, state) {
            final id = state.pathParameters['id']!;
            return Placeholder(); // TODO: Implement
          },
        ),

        // Custody management routes
        GoRoute(
          path: RouteConstants.custody,
          name: 'custody',
          builder: (context, state) => const Placeholder(), // TODO: Implement
        ),

        // IT management routes
        GoRoute(
          path: RouteConstants.itAssets,
          name: 'it-assets',
          builder: (context, state) => const Placeholder(), // TODO: Implement
        ),

        GoRoute(
          path: RouteConstants.itConsumables,
          name: 'it-consumables',
          builder: (context, state) => const Placeholder(), // TODO: Implement
        ),

        GoRoute(
          path: RouteConstants.itTickets,
          name: 'it-tickets',
          builder: (context, state) => const Placeholder(), // TODO: Implement
        ),

        // Logistics routes
        GoRoute(
          path: RouteConstants.logistics,
          name: 'logistics',
          builder: (context, state) => const Placeholder(), // TODO: Implement
        ),

        // Inventory routes
        GoRoute(
          path: RouteConstants.inventory,
          name: 'inventory',
          builder: (context, state) => const Placeholder(), // TODO: Implement
        ),

        // Procurement routes
        GoRoute(
          path: RouteConstants.procurement,
          name: 'procurement',
          builder: (context, state) => const Placeholder(), // TODO: Implement
        ),

        // Reports routes
        GoRoute(
          path: RouteConstants.reports,
          name: 'reports',
          builder: (context, state) => const Placeholder(), // TODO: Implement
        ),

        // Settings routes
        GoRoute(
          path: RouteConstants.settings,
          name: 'settings',
          builder: (context, state) => const Placeholder(), // TODO: Implement
        ),

        // Profile routes
        GoRoute(
          path: RouteConstants.profile,
          name: 'profile',
          builder: (context, state) => const Placeholder(), // TODO: Implement
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red,
              ),
              const SizedBox(height: 16),
              Text(
                '404 - Página no encontrada',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'La página que buscas no existe.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go(RouteConstants.dashboard),
                child: const Text('Ir al Dashboard'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Auth state notifier for router refresh
class AuthStateNotifier extends ChangeNotifier {
  AuthStateNotifier(this._authBloc) {
    _authBloc.stream.listen((_) {
      notifyListeners();
    });
  }

  final AuthBloc _authBloc;
}