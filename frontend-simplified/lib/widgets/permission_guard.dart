import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../models/permissions.dart';

class PermissionGuard extends StatelessWidget {
  final Permission? permission;
  final List<Permission>? anyPermissions;
  final List<Permission>? allPermissions;
  final Widget child;
  final Widget? fallback;
  final String? module;

  const PermissionGuard({
    super.key,
    this.permission,
    this.anyPermissions,
    this.allPermissions,
    this.module,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final permissionProvider = authProvider.permissionProvider;
        bool hasAccess = false;

        if (module != null) {
          hasAccess = permissionProvider.canAccessModule(module!);
        } else if (permission != null) {
          hasAccess = permissionProvider.hasPermission(permission!);
        } else if (anyPermissions != null) {
          hasAccess = permissionProvider.hasAnyPermission(anyPermissions!);
        } else if (allPermissions != null) {
          hasAccess = permissionProvider.hasAllPermissions(allPermissions!);
        }

        if (hasAccess) {
          return child;
        } else {
          return fallback ?? const SizedBox.shrink();
        }
      },
    );
  }
}

class PermissionMenuItem extends StatelessWidget {
  final Permission? permission;
  final List<Permission>? anyPermissions;
  final List<Permission>? allPermissions;
  final String? module;
  final Widget child;

  const PermissionMenuItem({
    super.key,
    this.permission,
    this.anyPermissions,
    this.allPermissions,
    this.module,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final permissionProvider = authProvider.permissionProvider;
        bool hasAccess = false;

        if (module != null) {
          hasAccess = permissionProvider.canAccessModule(module!);
        } else if (permission != null) {
          hasAccess = permissionProvider.hasPermission(permission!);
        } else if (anyPermissions != null) {
          hasAccess = permissionProvider.hasAnyPermission(anyPermissions!);
        } else if (allPermissions != null) {
          hasAccess = permissionProvider.hasAllPermissions(allPermissions!);
        }

        if (hasAccess) {
          return child;
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }
}

class PermissionButton extends StatelessWidget {
  final Permission? permission;
  final List<Permission>? anyPermissions;
  final List<Permission>? allPermissions;
  final VoidCallback? onPressed;
  final Widget child;
  final String? tooltip;
  final bool showDisabled;

  const PermissionButton({
    super.key,
    this.permission,
    this.anyPermissions,
    this.allPermissions,
    this.onPressed,
    required this.child,
    this.tooltip,
    this.showDisabled = false,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final permissionProvider = authProvider.permissionProvider;
        bool hasAccess = false;

        if (permission != null) {
          hasAccess = permissionProvider.hasPermission(permission!);
        } else if (anyPermissions != null) {
          hasAccess = permissionProvider.hasAnyPermission(anyPermissions!);
        } else if (allPermissions != null) {
          hasAccess = permissionProvider.hasAllPermissions(allPermissions!);
        }

        if (hasAccess) {
          return tooltip != null
              ? Tooltip(
                  message: tooltip!,
                  child: child,
                )
              : child;
        } else if (showDisabled) {
          return Opacity(
            opacity: 0.5,
            child: IgnorePointer(
              child: tooltip != null
                  ? Tooltip(
                      message: 'Sin permisos suficientes',
                      child: child,
                    )
                  : child,
            ),
          );
        } else {
          return const SizedBox.shrink();
        }
      },
    );
  }
}

class UnauthorizedScreen extends StatelessWidget {
  final String? message;
  final VoidCallback? onGoBack;

  const UnauthorizedScreen({
    super.key,
    this.message,
    this.onGoBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Acceso Denegado'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock,
              size: 64,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              message ?? 'No tienes permisos para acceder a esta sección',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onGoBack ?? () => Navigator.pop(context),
              child: const Text('Volver'),
            ),
          ],
        ),
      ),
    );
  }
}

class RoleBasedVisibility extends StatelessWidget {
  final UserRole minimumRole;
  final Widget child;
  final Widget? fallback;

  const RoleBasedVisibility({
    super.key,
    required this.minimumRole,
    required this.child,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final userLevel = authProvider.permissionProvider.getAccessLevel();
        final minimumLevel = PermissionManager.getRolePermissions(minimumRole).level;

        if (userLevel <= minimumLevel) {
          return child;
        } else {
          return fallback ?? const SizedBox.shrink();
        }
      },
    );
  }
}
