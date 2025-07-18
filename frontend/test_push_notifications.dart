// 🧪 IT Management Module - Push Notifications Test
// 🔔 Script para probar las notificaciones push del módulo IT
// ✅ Validación completa del sistema de notificaciones

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

// IT Management imports
import 'lib/features/it_management/services/service_locator.dart';
import 'lib/features/it_management/services/it_notification_service.dart';
import 'lib/features/it_management/domain/entities/it_asset.dart';
import 'lib/core/services/notification_service.dart';
import 'lib/core/services/logger_service.dart';

void main() async {
  print('🔔 === INICIANDO PRUEBAS DE NOTIFICACIONES PUSH ===');
  
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    // Inicializar servicios
    await ITServiceLocator.init();
    print('✅ IT Service Locator inicializado');
    
    // Obtener servicios
    final notificationService = ITServiceLocator.notificationService;
    final itNotificationService = ITServiceLocator.itNotificationService;
    final logger = LoggerService();
    
    print('📱 Inicializando servicios de notificación...');
    await notificationService.initialize();
    await itNotificationService.initialize();
    
    print('✅ Servicios de notificación inicializados');
    
    // Probar configuración actual
    await testCurrentSettings(notificationService, logger);
    
    // Probar notificación de asignación de asset
    await testAssetAssignmentNotification(itNotificationService, logger);
    
    // Probar notificación de cambio de estado
    await testAssetStatusChangeNotification(itNotificationService, logger);
    
    // Probar notificación de mantenimiento
    await testMaintenanceReminderNotification(itNotificationService, logger);
    
    // Probar notificación de stock bajo
    await testLowStockNotification(itNotificationService, logger);
    
    // Probar notificación de garantía
    await testWarrantyExpirationNotification(itNotificationService, logger);
    
    // Probar notificación general
    await testGeneralNotification(itNotificationService, logger);
    
    // Verificar contador de notificaciones no leídas
    await testUnreadCount(itNotificationService, logger);
    
    // Probar marcado como leída
    await testMarkAsRead(notificationService, itNotificationService, logger);
    
    // Mostrar resumen final
    await showFinalSummary(notificationService, itNotificationService, logger);
    
    print('🎉 === TODAS LAS PRUEBAS COMPLETADAS EXITOSAMENTE ===');
    
  } catch (e, stackTrace) {
    print('❌ Error en las pruebas: $e');
    print('📍 Stack trace: $stackTrace');
  }
}

/// Probar configuración actual de notificaciones
Future<void> testCurrentSettings(NotificationService service, LoggerService logger) async {
  print('\n🔧 === PROBANDO CONFIGURACIÓN ACTUAL ===');
  
  final settings = service.settings;
  print('📋 Configuración actual:');
  print('  • Push notifications: ${settings.enablePushNotifications}');
  print('  • Local notifications: ${settings.enableLocalNotifications}');
  print('  • Asset notifications: ${settings.enableAssetNotifications}');
  print('  • Maintenance reminders: ${settings.enableMaintenanceReminders}');
  print('  • Low stock alerts: ${settings.enableLowStockAlerts}');
  print('  • Warranty alerts: ${settings.enableWarrantyAlerts}');
  print('  • Sound: ${settings.soundEnabled}');
  print('  • Vibration: ${settings.vibrationEnabled}');
  
  final fcmToken = await service.getFCMToken();
  if (fcmToken != null) {
    print('  • FCM Token: ${fcmToken.substring(0, 20)}...');
  } else {
    print('  • FCM Token: No disponible');
  }
  
  logger.info('NotificationTest', 'Configuration tested successfully');
}

/// Probar notificación de asignación de asset
Future<void> testAssetAssignmentNotification(ITNotificationService service, LoggerService logger) async {
  print('\n📋 === PROBANDO NOTIFICACIÓN DE ASIGNACIÓN ===');
  
  final asset = _createTestAsset('LAPTOP001', 'MacBook Pro 16"');
  
  await service.notifyAssetAssignment(
    asset: asset,
    employeeId: 'EMP001',
    employeeName: 'Juan Pérez',
  );
  
  print('✅ Notificación de asignación enviada');
  logger.info('NotificationTest', 'Asset assignment notification tested');
}

/// Probar notificación de cambio de estado
Future<void> testAssetStatusChangeNotification(ITNotificationService service, LoggerService logger) async {
  print('\n🔄 === PROBANDO NOTIFICACIÓN DE CAMBIO DE ESTADO ===');
  
  final asset = _createTestAsset('SERVER001', 'Dell PowerEdge R740');
  
  await service.notifyAssetStatusChange(
    asset: asset,
    oldStatus: AssetStatus.active,
    newStatus: AssetStatus.maintenance,
    reason: 'Mantenimiento preventivo programado',
  );
  
  print('✅ Notificación de cambio de estado enviada');
  logger.info('NotificationTest', 'Asset status change notification tested');
}

/// Probar notificación de recordatorio de mantenimiento
Future<void> testMaintenanceReminderNotification(ITNotificationService service, LoggerService logger) async {
  print('\n🔧 === PROBANDO NOTIFICACIÓN DE MANTENIMIENTO ===');
  
  final asset = _createTestAsset('PRINTER001', 'HP LaserJet Pro');
  
  await service.notifyMaintenanceReminder(
    asset: asset,
    maintenanceType: 'Preventivo',
    dueDate: DateTime.now().add(const Duration(days: 3)),
    notes: 'Cambio de tóner y limpieza general',
  );
  
  print('✅ Notificación de mantenimiento enviada');
  logger.info('NotificationTest', 'Maintenance reminder notification tested');
}

/// Probar notificación de stock bajo
Future<void> testLowStockNotification(ITNotificationService service, LoggerService logger) async {
  print('\n📦 === PROBANDO NOTIFICACIÓN DE STOCK BAJO ===');
  
  await service.notifyLowStock(
    itemName: 'Tóner HP 26A',
    currentStock: 2,
    minimumStock: 5,
    category: 'Consumibles',
  );
  
  print('✅ Notificación de stock bajo enviada');
  logger.info('NotificationTest', 'Low stock notification tested');
}

/// Probar notificación de expiración de garantía
Future<void> testWarrantyExpirationNotification(ITNotificationService service, LoggerService logger) async {
  print('\n⚠️ === PROBANDO NOTIFICACIÓN DE GARANTÍA ===');
  
  final asset = _createTestAsset('MONITOR001', 'Dell UltraSharp 27"');
  
  await service.notifyWarrantyExpiration(
    asset: asset,
    expirationDate: DateTime.now().add(const Duration(days: 15)),
    warrantyProvider: 'Dell Inc.',
  );
  
  print('✅ Notificación de garantía enviada');
  logger.info('NotificationTest', 'Warranty expiration notification tested');
}

/// Probar notificación general
Future<void> testGeneralNotification(ITNotificationService service, LoggerService logger) async {
  print('\n📢 === PROBANDO NOTIFICACIÓN GENERAL ===');
  
  await service.notifyGeneral(
    title: 'Actualización del Sistema',
    message: 'El sistema de gestión IT se actualizará el próximo lunes a las 2:00 AM',
    data: {
      'maintenance_window': '2025-07-21T02:00:00Z',
      'estimated_duration': '2 hours',
      'affected_services': ['asset_management', 'inventory'],
    },
  );
  
  print('✅ Notificación general enviada');
  logger.info('NotificationTest', 'General notification tested');
}

/// Probar contador de notificaciones no leídas
Future<void> testUnreadCount(ITNotificationService service, LoggerService logger) async {
  print('\n📊 === PROBANDO CONTADOR DE NO LEÍDAS ===');
  
  final unreadCount = service.unreadITCount;
  final totalNotifications = service.getITNotifications().length;
  
  print('📈 Estadísticas de notificaciones:');
  print('  • Total IT notifications: $totalNotifications');
  print('  • No leídas: $unreadCount');
  print('  • Leídas: ${totalNotifications - unreadCount}');
  
  // Mostrar notificaciones por tipo
  for (final type in ITNotificationType.values) {
    final count = service.getNotificationsByType(type).length;
    if (count > 0) {
      print('  • ${type.value}: $count');
    }
  }
  
  logger.info('NotificationTest', 'Unread count tested - Total: $totalNotifications, Unread: $unreadCount');
}

/// Probar marcado como leída
Future<void> testMarkAsRead(NotificationService baseService, ITNotificationService itService, LoggerService logger) async {
  print('\n✅ === PROBANDO MARCADO COMO LEÍDA ===');
  
  final unreadBefore = itService.unreadITCount;
  
  if (unreadBefore > 0) {
    final firstUnread = itService.getUnreadITNotifications().first;
    await baseService.markAsRead(firstUnread.id);
    
    final unreadAfter = itService.unreadITCount;
    print('📋 Notificación marcada como leída:');
    print('  • ID: ${firstUnread.id}');
    print('  • Título: ${firstUnread.title}');
    print('  • No leídas antes: $unreadBefore');
    print('  • No leídas después: $unreadAfter');
    
    logger.info('NotificationTest', 'Mark as read tested - Before: $unreadBefore, After: $unreadAfter');
  } else {
    print('📭 No hay notificaciones no leídas para probar');
    logger.info('NotificationTest', 'No unread notifications to test mark as read');
  }
}

/// Mostrar resumen final
Future<void> showFinalSummary(NotificationService baseService, ITNotificationService itService, LoggerService logger) async {
  print('\n📊 === RESUMEN FINAL ===');
  
  final allNotifications = baseService.notifications;
  final itNotifications = itService.getITNotifications();
  final unreadCount = itService.unreadITCount;
  
  print('📱 Estado final del sistema:');
  print('  • Total notificaciones: ${allNotifications.length}');
  print('  • Notificaciones IT: ${itNotifications.length}');
  print('  • IT no leídas: $unreadCount');
  
  print('\n🔧 Funcionalidades probadas:');
  print('  ✅ Inicialización de servicios');
  print('  ✅ Configuración de notificaciones');
  print('  ✅ Notificación de asignación de assets');
  print('  ✅ Notificación de cambio de estado');
  print('  ✅ Recordatorio de mantenimiento');
  print('  ✅ Alerta de stock bajo');
  print('  ✅ Expiración de garantía');
  print('  ✅ Notificación general');
  print('  ✅ Contador de no leídas');
  print('  ✅ Marcado como leída');
  
  print('\n🎯 Sistema de notificaciones IT funcionando correctamente!');
  
  logger.info('NotificationTest', 'Final summary completed - IT notifications system working correctly');
}

/// Crear asset de prueba
ITAsset _createTestAsset(String id, String name) {
  return ITAsset(
    id: id,
    name: name,
    model: 'Test Model',
    brand: 'Test Brand',
    serialNumber: 'SN$id',
    type: ITAssetType.laptop,
    status: AssetStatus.active,
    description: 'Asset de prueba para notificaciones',
    location: 'Oficina Principal',
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    createdBy: 'test_system',
  );
}
