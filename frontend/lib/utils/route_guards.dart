import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';

class AuthGuard {
  static Widget guard(BuildContext context, Widget child) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        if (authProvider.isAuthenticated) {
          return child;
        } else {
          return const LoginScreen();
        }
      },
    );
  }

  static bool isAuthenticated(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return authProvider.isAuthenticated;
  }

  static Future<void> requireAuth(BuildContext context, VoidCallback callback) async {
    if (isAuthenticated(context)) {
      callback();
    } else {
      // Navegar a login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }
}

class RoleGuard {
  static bool hasRole(BuildContext context, List<String> requiredRoles) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userRole = authProvider.user?.role;
    
    if (userRole == null) return false;
    
    return requiredRoles.contains(userRole);
  }

  static Widget guard(
    BuildContext context, 
    Widget child, 
    List<String> requiredRoles,
    {Widget? fallback}
  ) {
    if (hasRole(context, requiredRoles)) {
      return child;
    } else {
      return fallback ?? const Center(
        child: Text(
          'No tienes permisos para ver esta sección',
          style: TextStyle(fontSize: 16, color: Colors.red),
        ),
      );
    }
  }
}