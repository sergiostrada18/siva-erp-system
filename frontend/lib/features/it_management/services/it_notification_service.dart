// 🔔 IT Management Module - Notification Integration Service
// 📱 Integración de notificaciones específicas para el módulo IT
// ✅ Clean Architecture con SOLID principles

import '../../../core/services/notification_service.dart';
import '../../../core/services/logger_service.dart';
import '../domain/entities/it_asset.dart';

/// Servicio de notificaciones específicas para el módulo IT
/// Implementa notificaciones contextuales y automáticas
class ITNotificationService {
  static const String _moduleName = 'ITNotifications';
  
  final NotificationService _notificationService;
  final LoggerService _logger;

  ITNotificationService({
    required NotificationService notificationService,
    required LoggerService logger,
  }) : _notificationService = notificationService,
       _logger = logger;

  /// Inicializar el servicio de notificaciones IT
  Future<void> initialize() async {
    try {
      await _notificationService.initialize();
      await _subscribeToITTopics();
      _logger.info(_moduleName, 'IT Notification Service initialized');
    } catch (e, stackTrace) {
      _logger.error(_moduleName, 'Failed to initialize IT Notification Service: $e', e, stackTrace);
      rethrow;
    }
  }

  /// Suscribirse a tópicos relevantes para IT
  Future<void> _subscribeToITTopics() async {
    try {
      await _notificationService.subscribeToTopic('it_assets');
      await _notificationService.subscribeToTopic('it_maintenance');
      await _notificationService.subscribeToTopic('it_inventory');
      await _notificationService.subscribeToTopic('it_warranty');
      _logger.info(_moduleName, 'Subscribed to IT notification topics');
    } catch (e) {
      _logger.error(_moduleName, 'Failed to subscribe to IT topics: $e');
    }
  }

  /// Notificación cuando se asigna un asset a un empleado
  Future<void> notifyAssetAssignment({
    required ITAsset asset,
    required String employeeId,
    required String employeeName,
  }) async {
    try {
      final notification = ITNotification(
        id: 'asset_assignment_${asset.id}_${DateTime.now().millisecondsSinceEpoch}',
        type: ITNotificationType.assetAssignment,
        title: 'Asset Asignado',
        body: '${asset.name} ha sido asignado a $employeeName',
        assetId: asset.id,
        employeeId: employeeId,
        data: {
          'asset_id': asset.id,
          'asset_name': asset.name,
          'employee_id': employeeId,
          'employee_name': employeeName,
          'assignment_date': DateTime.now().toIso8601String(),
        },
        createdAt: DateTime.now(),
      );

      _notificationService.addNotification(notification);
      
      if (_notificationService.settings.enableAssetNotifications) {
        await _notificationService.showLocalNotification(notification);
      }

      _logger.info(_moduleName, 'Asset assignment notification sent: ${asset.name} -> $employeeName');
    } catch (e) {
      _logger.error(_moduleName, 'Failed to send asset assignment notification: $e');
    }
  }

  /// Notificación cuando cambia el estado de un asset
  Future<void> notifyAssetStatusChange({
    required ITAsset asset,
    required AssetStatus oldStatus,
    required AssetStatus newStatus,
    String? reason,
  }) async {
    try {
      final notification = ITNotification(
        id: 'status_change_${asset.id}_${DateTime.now().millisecondsSinceEpoch}',
        type: ITNotificationType.assetStatusChange,
        title: 'Estado de Asset Actualizado',
        body: '${asset.name}: ${oldStatus.name} → ${newStatus.name}${reason != null ? ' ($reason)' : ''}',
        assetId: asset.id,
        data: {
          'asset_id': asset.id,
          'asset_name': asset.name,
          'old_status': oldStatus.name,
          'new_status': newStatus.name,
          'reason': reason,
          'change_date': DateTime.now().toIso8601String(),
        },
        createdAt: DateTime.now(),
      );

      _notificationService.addNotification(notification);
      
      if (_notificationService.settings.enableAssetNotifications) {
        await _notificationService.showLocalNotification(notification);
      }

      _logger.info(_moduleName, 'Asset status change notification sent: ${asset.name} (${oldStatus.name} -> ${newStatus.name})');
    } catch (e) {
      _logger.error(_moduleName, 'Failed to send asset status change notification: $e');
    }
  }

  /// Notificación de recordatorio de mantenimiento
  Future<void> notifyMaintenanceReminder({
    required ITAsset asset,
    required String maintenanceType,
    required DateTime dueDate,
    String? notes,
  }) async {
    try {
      final daysUntilDue = dueDate.difference(DateTime.now()).inDays;
      final urgencyPrefix = daysUntilDue <= 0 ? '🚨 VENCIDO' : 
                           daysUntilDue <= 3 ? '⚠️ URGENTE' : '📅';
      
      final notification = ITNotification(
        id: 'maintenance_reminder_${asset.id}_${maintenanceType}_${DateTime.now().millisecondsSinceEpoch}',
        type: ITNotificationType.maintenanceReminder,
        title: '$urgencyPrefix Mantenimiento Programado',
        body: '${asset.name} requiere ${maintenanceType.toLowerCase()} ${daysUntilDue <= 0 ? 'hace ${-daysUntilDue} días' : 'en $daysUntilDue días'}',
        assetId: asset.id,
        data: {
          'asset_id': asset.id,
          'asset_name': asset.name,
          'maintenance_type': maintenanceType,
          'due_date': dueDate.toIso8601String(),
          'days_until_due': daysUntilDue,
          'notes': notes,
          'is_overdue': daysUntilDue <= 0,
          'is_urgent': daysUntilDue <= 3,
        },
        createdAt: DateTime.now(),
      );

      _notificationService.addNotification(notification);
      
      if (_notificationService.settings.enableMaintenanceReminders) {
        await _notificationService.showLocalNotification(notification);
      }

      _logger.info(_moduleName, 'Maintenance reminder notification sent: ${asset.name} ($maintenanceType)');
    } catch (e) {
      _logger.error(_moduleName, 'Failed to send maintenance reminder notification: $e');
    }
  }

  /// Notificación de stock bajo
  Future<void> notifyLowStock({
    required String itemName,
    required int currentStock,
    required int minimumStock,
    String? category,
  }) async {
    try {
      final notification = ITNotification(
        id: 'low_stock_${itemName.replaceAll(' ', '_')}_${DateTime.now().millisecondsSinceEpoch}',
        type: ITNotificationType.lowStock,
        title: '📦 Stock Bajo',
        body: '$itemName: $currentStock unidades (mínimo: $minimumStock)',
        data: {
          'item_name': itemName,
          'current_stock': currentStock,
          'minimum_stock': minimumStock,
          'category': category,
          'deficit': minimumStock - currentStock,
          'alert_date': DateTime.now().toIso8601String(),
        },
        createdAt: DateTime.now(),
      );

      _notificationService.addNotification(notification);
      
      if (_notificationService.settings.enableLowStockAlerts) {
        await _notificationService.showLocalNotification(notification);
      }

      _logger.info(_moduleName, 'Low stock notification sent: $itemName ($currentStock/$minimumStock)');
    } catch (e) {
      _logger.error(_moduleName, 'Failed to send low stock notification: $e');
    }
  }

  /// Notificación de expiración de garantía
  Future<void> notifyWarrantyExpiration({
    required ITAsset asset,
    required DateTime expirationDate,
    String? warrantyProvider,
  }) async {
    try {
      final daysUntilExpiration = expirationDate.difference(DateTime.now()).inDays;
      final urgencyPrefix = daysUntilExpiration <= 0 ? '🚨 EXPIRADA' : 
                           daysUntilExpiration <= 30 ? '⚠️ PRÓXIMA A EXPIRAR' : '📅';
      
      final notification = ITNotification(
        id: 'warranty_expiration_${asset.id}_${DateTime.now().millisecondsSinceEpoch}',
        type: ITNotificationType.warrantyExpiration,
        title: '$urgencyPrefix Garantía',
        body: '${asset.name} - Garantía ${daysUntilExpiration <= 0 ? 'expiró hace ${-daysUntilExpiration} días' : 'expira en $daysUntilExpiration días'}',
        assetId: asset.id,
        data: {
          'asset_id': asset.id,
          'asset_name': asset.name,
          'expiration_date': expirationDate.toIso8601String(),
          'days_until_expiration': daysUntilExpiration,
          'warranty_provider': warrantyProvider,
          'is_expired': daysUntilExpiration <= 0,
          'is_expiring_soon': daysUntilExpiration <= 30,
        },
        createdAt: DateTime.now(),
      );

      _notificationService.addNotification(notification);
      
      if (_notificationService.settings.enableWarrantyAlerts) {
        await _notificationService.showLocalNotification(notification);
      }

      _logger.info(_moduleName, 'Warranty expiration notification sent: ${asset.name}');
    } catch (e) {
      _logger.error(_moduleName, 'Failed to send warranty expiration notification: $e');
    }
  }

  /// Notificación general para el módulo IT
  Future<void> notifyGeneral({
    required String title,
    required String message,
    Map<String, dynamic>? data,
    String? assetId,
    String? employeeId,
  }) async {
    try {
      final notification = ITNotification(
        id: 'general_${DateTime.now().millisecondsSinceEpoch}',
        type: ITNotificationType.generalAlert,
        title: title,
        body: message,
        assetId: assetId,
        employeeId: employeeId,
        data: data,
        createdAt: DateTime.now(),
      );

      _notificationService.addNotification(notification);
      await _notificationService.showLocalNotification(notification);

      _logger.info(_moduleName, 'General notification sent: $title');
    } catch (e) {
      _logger.error(_moduleName, 'Failed to send general notification: $e');
    }
  }

  /// Programar notificaciones de mantenimiento automáticas
  Future<void> scheduleMaintenanceReminders(List<ITAsset> assets) async {
    try {
      int scheduledCount = 0;
      
      for (final asset in assets) {
        // Por ahora, vamos a programar mantenimientos basados en la fecha de compra
        // En el futuro se puede implementar un sistema más sofisticado
        if (asset.purchaseDate != null) {
          final maintenanceDate = asset.purchaseDate!.add(const Duration(days: 365)); // Mantenimiento anual
          final daysUntil = maintenanceDate.difference(DateTime.now()).inDays;
          
          // Programar notificaciones en diferentes momentos
          if (daysUntil > 7) {
            // Notificación 7 días antes
            await _notificationService.scheduleNotification(
              id: 'maintenance_7d_${asset.id}',
              title: '📅 Mantenimiento Programado',
              body: '${asset.name} requiere mantenimiento en 7 días',
              scheduledDate: maintenanceDate.subtract(const Duration(days: 7)),
              type: ITNotificationType.maintenanceReminder,
              data: {
                'asset_id': asset.id,
                'asset_name': asset.name,
                'maintenance_date': maintenanceDate.toIso8601String(),
                'reminder_type': '7_days_before',
              },
            );
            scheduledCount++;
          }
          
          if (daysUntil > 1) {
            // Notificación 1 día antes
            await _notificationService.scheduleNotification(
              id: 'maintenance_1d_${asset.id}',
              title: '⚠️ Mantenimiento Mañana',
              body: '${asset.name} requiere mantenimiento mañana',
              scheduledDate: maintenanceDate.subtract(const Duration(days: 1)),
              type: ITNotificationType.maintenanceReminder,
              data: {
                'asset_id': asset.id,
                'asset_name': asset.name,
                'maintenance_date': maintenanceDate.toIso8601String(),
                'reminder_type': '1_day_before',
              },
            );
            scheduledCount++;
          }
        }
      }
      
      _logger.info(_moduleName, 'Scheduled $scheduledCount maintenance reminder notifications');
    } catch (e) {
      _logger.error(_moduleName, 'Failed to schedule maintenance reminders: $e');
    }
  }

  /// Obtener notificaciones específicas del módulo IT
  List<ITNotification> getITNotifications() {
    return _notificationService.notifications.where((notification) {
      return [
        ITNotificationType.assetAssignment,
        ITNotificationType.assetStatusChange,
        ITNotificationType.maintenanceReminder,
        ITNotificationType.lowStock,
        ITNotificationType.warrantyExpiration,
      ].contains(notification.type);
    }).toList();
  }

  /// Obtener notificaciones no leídas del módulo IT
  List<ITNotification> getUnreadITNotifications() {
    return getITNotifications().where((n) => !n.isRead).toList();
  }

  /// Obtener cantidad de notificaciones no leídas del módulo IT
  int get unreadITCount => getUnreadITNotifications().length;

  /// Obtener notificaciones por asset específico
  List<ITNotification> getNotificationsForAsset(String assetId) {
    return getITNotifications().where((n) => n.assetId == assetId).toList();
  }

  /// Obtener notificaciones por empleado específico
  List<ITNotification> getNotificationsForEmployee(String employeeId) {
    return getITNotifications().where((n) => n.employeeId == employeeId).toList();
  }

  /// Obtener notificaciones por tipo
  List<ITNotification> getNotificationsByType(ITNotificationType type) {
    return getITNotifications().where((n) => n.type == type).toList();
  }

  /// Marcar todas las notificaciones IT como leídas
  Future<void> markAllITNotificationsAsRead() async {
    try {
      final itNotifications = getUnreadITNotifications();
      
      for (final notification in itNotifications) {
        await _notificationService.markAsRead(notification.id);
      }
      
      _logger.info(_moduleName, 'Marked ${itNotifications.length} IT notifications as read');
    } catch (e) {
      _logger.error(_moduleName, 'Failed to mark IT notifications as read: $e');
    }
  }

  /// Limpiar notificaciones IT antiguas (más de 30 días)
  Future<void> cleanupOldNotifications() async {
    try {
      final cutoffDate = DateTime.now().subtract(const Duration(days: 30));
      final allNotifications = _notificationService.notifications;
      int removedCount = 0;
      
      for (final notification in List.from(allNotifications)) {
        if (notification.createdAt.isBefore(cutoffDate) && 
            getITNotifications().contains(notification)) {
          await _notificationService.deleteNotification(notification.id);
          removedCount++;
        }
      }
      
      _logger.info(_moduleName, 'Cleaned up $removedCount old IT notifications');
    } catch (e) {
      _logger.error(_moduleName, 'Failed to cleanup old notifications: $e');
    }
  }

  /// Stream de notificaciones IT
  Stream<ITNotification> get notificationStream {
    return _notificationService.notificationStream.where((notification) {
      return [
        ITNotificationType.assetAssignment,
        ITNotificationType.assetStatusChange,
        ITNotificationType.maintenanceReminder,
        ITNotificationType.lowStock,
        ITNotificationType.warrantyExpiration,
      ].contains(notification.type);
    });
  }

  /// Dispose del servicio
  Future<void> dispose() async {
    try {
      await cleanupOldNotifications();
      _logger.info(_moduleName, 'IT Notification Service disposed');
    } catch (e) {
      _logger.error(_moduleName, 'Error disposing IT Notification Service: $e');
    }
  }
}
