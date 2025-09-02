// 🔔 IT Management Module - Notification Badge Widget
// 📱 Widget para mostrar indicador de notificaciones no leídas
// ✅ Clean Architecture con SOLID principles

import 'package:flutter/material.dart';
import '../../services/service_locator.dart';
import '../../services/it_notification_service.dart';
import '../../../../core/services/notification_service.dart';

/// Widget badge para mostrar notificaciones no leídas del módulo IT
class ITNotificationBadge extends StatefulWidget {
  final Widget child;
  final Color? badgeColor;
  final Color? textColor;
  final double? fontSize;
  final VoidCallback? onTap;

  const ITNotificationBadge({
    Key? key,
    required this.child,
    this.badgeColor,
    this.textColor,
    this.fontSize = 12,
    this.onTap,
  }) : super(key: key);

  @override
  State<ITNotificationBadge> createState() => _ITNotificationBadgeState();
}

class _ITNotificationBadgeState extends State<ITNotificationBadge> {
  late ITNotificationService _itNotificationService;
  int _unreadCount = 0;

  @override
  void initState() {
    super.initState();
    _itNotificationService = ITServiceLocator.itNotificationService;
    _updateUnreadCount();
    _listenToNotifications();
  }

  void _updateUnreadCount() {
    setState(() {
      _unreadCount = _itNotificationService.unreadITCount;
    });
  }

  void _listenToNotifications() {
    _itNotificationService.notificationStream.listen((_) {
      _updateUnreadCount();
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          widget.child,
          if (_unreadCount > 0)
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: widget.badgeColor ?? Colors.red,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1),
              ),
              constraints: const BoxConstraints(
                minWidth: 20,
                minHeight: 20,
              ),
              child: Text(
                _unreadCount > 99 ? '99+' : _unreadCount.toString(),
                style: TextStyle(
                  color: widget.textColor ?? Colors.white,
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
        ],
      ),
    );
  }
}

/// Widget simple para mostrar lista de notificaciones IT
class ITNotificationsList extends StatefulWidget {
  const ITNotificationsList({Key? key}) : super(key: key);

  @override
  State<ITNotificationsList> createState() => _ITNotificationsListState();
}

class _ITNotificationsListState extends State<ITNotificationsList> {
  late ITNotificationService _itNotificationService;
  List<ITNotification> _notifications = [];

  @override
  void initState() {
    super.initState();
    _itNotificationService = ITServiceLocator.itNotificationService;
    _loadNotifications();
    _listenToNotifications();
  }

  void _loadNotifications() {
    setState(() {
      _notifications = _itNotificationService.getITNotifications();
    });
  }

  void _listenToNotifications() {
    _itNotificationService.notificationStream.listen((_) {
      _loadNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: _notifications.length,
      itemBuilder: (context, index) {
        final notification = _notifications[index];
        return ITNotificationTile(
          notification: notification,
          onTap: () => _handleNotificationTap(notification),
          onDismiss: () => _handleNotificationDismiss(notification),
        );
      },
    );
  }

  void _handleNotificationTap(ITNotification notification) {
    // Marcar como leída
    if (!notification.isRead) {
      ITServiceLocator.notificationService.markAsRead(notification.id);
    }

    // Aquí se puede implementar navegación específica
    switch (notification.type) {
      case ITNotificationType.assetAssignment:
        // Navegar a detalles del asset
        break;
      case ITNotificationType.assetStatusChange:
        // Navegar a historial del asset
        break;
      case ITNotificationType.maintenanceReminder:
        // Navegar a mantenimiento
        break;
      case ITNotificationType.lowStock:
        // Navegar a inventario
        break;
      case ITNotificationType.warrantyExpiration:
        // Navegar a garantías
        break;
      case ITNotificationType.generalAlert:
        // Navegar a notificaciones generales
        break;
    }
  }

  void _handleNotificationDismiss(ITNotification notification) {
    ITServiceLocator.notificationService.deleteNotification(notification.id);
  }
}

/// Widget tile individual para una notificación
class ITNotificationTile extends StatelessWidget {
  final ITNotification notification;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  const ITNotificationTile({
    Key? key,
    required this.notification,
    this.onTap,
    this.onDismiss,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(notification.id),
      onDismissed: (_) => onDismiss?.call(),
      background: Container(
        color: Colors.red,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        elevation: notification.isRead ? 1 : 3,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: _getTypeColor(notification.type),
            child: Icon(
              _getTypeIcon(notification.type),
              color: Colors.white,
              size: 20,
            ),
          ),
          title: Text(
            notification.title,
            style: TextStyle(
              fontWeight: notification.isRead ? FontWeight.normal : FontWeight.bold,
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(notification.body),
              const SizedBox(height: 4),
              Text(
                _formatDateTime(notification.createdAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          trailing: notification.isRead
              ? null
              : Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                  ),
                ),
          onTap: onTap,
        ),
      ),
    );
  }

  Color _getTypeColor(ITNotificationType type) {
    switch (type) {
      case ITNotificationType.assetAssignment:
        return Colors.blue;
      case ITNotificationType.assetStatusChange:
        return Colors.orange;
      case ITNotificationType.maintenanceReminder:
        return Colors.purple;
      case ITNotificationType.lowStock:
        return Colors.red;
      case ITNotificationType.warrantyExpiration:
        return Colors.amber;
      case ITNotificationType.generalAlert:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(ITNotificationType type) {
    switch (type) {
      case ITNotificationType.assetAssignment:
        return Icons.assignment_ind;
      case ITNotificationType.assetStatusChange:
        return Icons.update;
      case ITNotificationType.maintenanceReminder:
        return Icons.build;
      case ITNotificationType.lowStock:
        return Icons.inventory_2;
      case ITNotificationType.warrantyExpiration:
        return Icons.warning;
      case ITNotificationType.generalAlert:
        return Icons.notifications;
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return 'hace ${difference.inDays} día${difference.inDays == 1 ? '' : 's'}';
    } else if (difference.inHours > 0) {
      return 'hace ${difference.inHours} hora${difference.inHours == 1 ? '' : 's'}';
    } else if (difference.inMinutes > 0) {
      return 'hace ${difference.inMinutes} minuto${difference.inMinutes == 1 ? '' : 's'}';
    } else {
      return 'ahora';
    }
  }
}

/// Fab para mostrar panel de notificaciones
class ITNotificationsFAB extends StatelessWidget {
  const ITNotificationsFAB({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ITNotificationBadge(
      onTap: () => _showNotificationsBottomSheet(context),
      child: FloatingActionButton(
        onPressed: () => _showNotificationsBottomSheet(context),
        child: const Icon(Icons.notifications),
      ),
    );
  }

  void _showNotificationsBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.3,
        maxChildSize: 0.9,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Notificaciones IT',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    IconButton(
                      onPressed: () {
                        ITServiceLocator.itNotificationService.markAllITNotificationsAsRead();
                      },
                      icon: const Icon(Icons.done_all),
                      tooltip: 'Marcar todas como leídas',
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: const ITNotificationsList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
