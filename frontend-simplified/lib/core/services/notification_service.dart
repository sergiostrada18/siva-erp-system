import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'logger_service.dart';

// Alias para evitar conflictos de nombres
import 'package:firebase_messaging/firebase_messaging.dart' as fcm;

/// Tipos de notificaciones para el módulo IT
enum ITNotificationType {
  assetAssignment('asset_assignment'),
  assetStatusChange('asset_status_change'),
  maintenanceReminder('maintenance_reminder'),
  lowStock('low_stock'),
  warrantyExpiration('warranty_expiration'),
  generalAlert('general_alert');

  const ITNotificationType(this.value);
  final String value;

  static ITNotificationType fromString(String value) {
    return ITNotificationType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => ITNotificationType.generalAlert,
    );
  }
}

/// Modelo para notificaciones de IT
class ITNotification {
  final String id;
  final ITNotificationType type;
  final String title;
  final String body;
  final Map<String, dynamic>? data;
  final DateTime createdAt;
  final bool isRead;
  final String? assetId;
  final String? employeeId;

  const ITNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.body,
    this.data,
    required this.createdAt,
    this.isRead = false,
    this.assetId,
    this.employeeId,
  });

  factory ITNotification.fromJson(Map<String, dynamic> json) {
    return ITNotification(
      id: json['id'] as String,
      type: ITNotificationType.fromString(json['type'] as String),
      title: json['title'] as String,
      body: json['body'] as String,
      data: json['data'] as Map<String, dynamic>?,
      createdAt: DateTime.parse(json['created_at'] as String),
      isRead: json['is_read'] as bool? ?? false,
      assetId: json['asset_id'] as String?,
      employeeId: json['employee_id'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.value,
      'title': title,
      'body': body,
      'data': data,
      'created_at': createdAt.toIso8601String(),
      'is_read': isRead,
      'asset_id': assetId,
      'employee_id': employeeId,
    };
  }

  ITNotification copyWith({
    String? id,
    ITNotificationType? type,
    String? title,
    String? body,
    Map<String, dynamic>? data,
    DateTime? createdAt,
    bool? isRead,
    String? assetId,
    String? employeeId,
  }) {
    return ITNotification(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      body: body ?? this.body,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      isRead: isRead ?? this.isRead,
      assetId: assetId ?? this.assetId,
      employeeId: employeeId ?? this.employeeId,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ITNotification && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Configuración de notificaciones
class NotificationSettings {
  final bool enablePushNotifications;
  final bool enableLocalNotifications;
  final bool enableAssetNotifications;
  final bool enableMaintenanceReminders;
  final bool enableLowStockAlerts;
  final bool enableWarrantyAlerts;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final String? fcmToken;

  const NotificationSettings({
    this.enablePushNotifications = true,
    this.enableLocalNotifications = true,
    this.enableAssetNotifications = true,
    this.enableMaintenanceReminders = true,
    this.enableLowStockAlerts = true,
    this.enableWarrantyAlerts = true,
    this.soundEnabled = true,
    this.vibrationEnabled = true,
    this.fcmToken,
  });

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      enablePushNotifications: json['enable_push_notifications'] as bool? ?? true,
      enableLocalNotifications: json['enable_local_notifications'] as bool? ?? true,
      enableAssetNotifications: json['enable_asset_notifications'] as bool? ?? true,
      enableMaintenanceReminders: json['enable_maintenance_reminders'] as bool? ?? true,
      enableLowStockAlerts: json['enable_low_stock_alerts'] as bool? ?? true,
      enableWarrantyAlerts: json['enable_warranty_alerts'] as bool? ?? true,
      soundEnabled: json['sound_enabled'] as bool? ?? true,
      vibrationEnabled: json['vibration_enabled'] as bool? ?? true,
      fcmToken: json['fcm_token'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enable_push_notifications': enablePushNotifications,
      'enable_local_notifications': enableLocalNotifications,
      'enable_asset_notifications': enableAssetNotifications,
      'enable_maintenance_reminders': enableMaintenanceReminders,
      'enable_low_stock_alerts': enableLowStockAlerts,
      'enable_warranty_alerts': enableWarrantyAlerts,
      'sound_enabled': soundEnabled,
      'vibration_enabled': vibrationEnabled,
      'fcm_token': fcmToken,
    };
  }

  NotificationSettings copyWith({
    bool? enablePushNotifications,
    bool? enableLocalNotifications,
    bool? enableAssetNotifications,
    bool? enableMaintenanceReminders,
    bool? enableLowStockAlerts,
    bool? enableWarrantyAlerts,
    bool? soundEnabled,
    bool? vibrationEnabled,
    String? fcmToken,
  }) {
    return NotificationSettings(
      enablePushNotifications: enablePushNotifications ?? this.enablePushNotifications,
      enableLocalNotifications: enableLocalNotifications ?? this.enableLocalNotifications,
      enableAssetNotifications: enableAssetNotifications ?? this.enableAssetNotifications,
      enableMaintenanceReminders: enableMaintenanceReminders ?? this.enableMaintenanceReminders,
      enableLowStockAlerts: enableLowStockAlerts ?? this.enableLowStockAlerts,
      enableWarrantyAlerts: enableWarrantyAlerts ?? this.enableWarrantyAlerts,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      fcmToken: fcmToken ?? this.fcmToken,
    );
  }
}

/// Servicio principal de notificaciones
/// Implementa Clean Architecture con SOLID principles
class NotificationService {
  static const String _settingsKey = 'notification_settings';
  static const String _notificationsKey = 'stored_notifications';
  static const String _fcmTokenKey = 'fcm_token';

  static NotificationService? _instance;
  static NotificationService get instance => _instance ??= NotificationService._();
  NotificationService._();

  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications = FlutterLocalNotificationsPlugin();
  final LoggerService _logger = LoggerService();
  
  NotificationSettings _settings = const NotificationSettings();
  final List<ITNotification> _notifications = [];
  bool _isInitialized = false;

  // Streams para comunicación reactiva
  final _notificationController = StreamController<ITNotification>.broadcast();
  Stream<ITNotification> get notificationStream => _notificationController.stream;

  /// Inicializar servicio de notificaciones
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await _initializeFirebase();
      await _initializeLocalNotifications();
      await _loadSettings();
      await _loadStoredNotifications();
      await _requestPermissions();
      await _setupMessageHandlers();
      
      _isInitialized = true;
      _logger.info('NotificationService', 'NotificationService initialized successfully');
    } catch (e, stackTrace) {
      _logger.error('NotificationService', 'Failed to initialize NotificationService: $e', e, stackTrace);
      rethrow;
    }
  }

  /// Inicializar Firebase
  Future<void> _initializeFirebase() async {
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _logger.info('NotificationService', 'Firebase initialized');
    } catch (e) {
      _logger.error('NotificationService', 'Firebase initialization failed: $e');
      throw Exception('Failed to initialize Firebase: $e');
    }
  }

  /// Inicializar notificaciones locales
  Future<void> _initializeLocalNotifications() async {
    const initializationSettingsAndroid = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initializationSettingsIOS = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    
    const initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    if (Platform.isAndroid) {
      await _createNotificationChannels();
    }

    _logger.info('NotificationService', 'Local notifications initialized');
  }

  /// Crear canales de notificación para Android
  Future<void> _createNotificationChannels() async {
    const androidNotificationChannel = AndroidNotificationChannel(
      'it_notifications',
      'IT Notifications',
      description: 'Notificaciones del módulo IT Management',
      importance: Importance.high,
      enableVibration: true,
      playSound: true,
    );

    await _localNotifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidNotificationChannel);
  }

  /// Solicitar permisos de notificación
  Future<void> _requestPermissions() async {
    try {
      // Permisos FCM
      final fcm.NotificationSettings fcmSettings = await _firebaseMessaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        announcement: false,
      );

      if (fcmSettings.authorizationStatus == AuthorizationStatus.authorized) {
        _logger.info('NotificationService', 'FCM permissions granted');
        await _getFCMToken();
      } else {
        _logger.warning('NotificationService', 'FCM permissions denied');
      }

      // Permisos para notificaciones locales en iOS
      if (Platform.isIOS) {
        await _localNotifications
            .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: true,
              sound: true,
            );
      }
    } catch (e) {
      _logger.error('NotificationService', 'Permission request failed: $e');
    }
  }

  /// Obtener token FCM
  Future<String?> _getFCMToken() async {
    try {
      final token = await _firebaseMessaging.getToken();
      if (token != null) {
        await _saveFCMToken(token);
        _settings = _settings.copyWith(fcmToken: token);
        _logger.info('NotificationService', 'FCM token obtained: ${token.substring(0, 20)}...');
      }
      return token;
    } catch (e) {
      _logger.error('NotificationService', 'Failed to get FCM token: $e');
      return null;
    }
  }

  /// Configurar manejadores de mensajes
  Future<void> _setupMessageHandlers() async {
    // Mensaje en primer plano
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
    
    // Mensaje cuando la app se abre desde notificación
    FirebaseMessaging.onMessageOpenedApp.listen(_handleBackgroundMessage);
    
    // Mensaje cuando la app está terminada
    final initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      _handleBackgroundMessage(initialMessage);
    }

    // Token refresh
    _firebaseMessaging.onTokenRefresh.listen((token) async {
      await _saveFCMToken(token);
      _settings = _settings.copyWith(fcmToken: token);
      _logger.info('NotificationService', 'FCM token refreshed');
    });
  }

  /// Manejar mensaje en primer plano
  void _handleForegroundMessage(RemoteMessage message) {
    _logger.info('NotificationService', 'Foreground message received: ${message.notification?.title}');
    
    final notification = _createNotificationFromRemoteMessage(message);
    addNotification(notification);
    
    if (_settings.enableLocalNotifications) {
      showLocalNotification(notification);
    }
  }

  /// Manejar mensaje en segundo plano
  void _handleBackgroundMessage(RemoteMessage message) {
    _logger.info('NotificationService', 'Background message received: ${message.notification?.title}');
    
    final notification = _createNotificationFromRemoteMessage(message);
    addNotification(notification);
    
    // Manejar navegación si es necesario
    _handleNotificationNavigation(notification);
  }

  /// Crear notificación desde RemoteMessage
  ITNotification _createNotificationFromRemoteMessage(RemoteMessage message) {
    final data = message.data;
    final notification = message.notification;
    
    return ITNotification(
      id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      type: ITNotificationType.fromString(data['type'] ?? 'general_alert'),
      title: notification?.title ?? 'Notificación IT',
      body: notification?.body ?? '',
      data: data.isNotEmpty ? data : null,
      createdAt: DateTime.now(),
      assetId: data['asset_id'],
      employeeId: data['employee_id'],
    );
  }

  /// Mostrar notificación local
  Future<void> showLocalNotification(ITNotification notification) async {
    if (!_settings.enableLocalNotifications) return;

    try {
      const androidDetails = AndroidNotificationDetails(
        'it_notifications',
        'IT Notifications',
        channelDescription: 'Notificaciones del módulo IT Management',
        importance: Importance.high,
        priority: Priority.high,
        enableVibration: true,
        playSound: true,
      );

      const iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.show(
        notification.id.hashCode,
        notification.title,
        notification.body,
        notificationDetails,
        payload: jsonEncode(notification.toJson()),
      );

      _logger.info('NotificationService', 'Local notification shown: ${notification.title}');
    } catch (e) {
      _logger.error('NotificationService', 'Failed to show local notification: $e');
    }
  }

  /// Manejar tap en notificación
  void _onNotificationTapped(NotificationResponse response) {
    try {
      if (response.payload != null) {
        final data = jsonDecode(response.payload!);
        final notification = ITNotification.fromJson(data);
        _handleNotificationNavigation(notification);
        markAsRead(notification.id);
      }
    } catch (e) {
      _logger.error('NotificationService', 'Failed to handle notification tap: $e');
    }
  }

  /// Manejar navegación desde notificación
  void _handleNotificationNavigation(ITNotification notification) {
    // Aquí se implementará la navegación específica según el tipo
    // Por ahora solo logueamos
    _logger.info('NotificationService', 'Navigation for notification type: ${notification.type.value}');
    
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

  /// Añadir notificación a la lista local
  void addNotification(ITNotification notification) {
    _notifications.insert(0, notification);
    _saveNotifications();
    _notificationController.add(notification);
    _logger.info('NotificationService', 'Notification added: ${notification.id}');
  }

  /// APIs Públicas

  /// Obtener configuración actual
  NotificationSettings get settings => _settings;

  /// Obtener todas las notificaciones
  List<ITNotification> get notifications => List.unmodifiable(_notifications);

  /// Obtener notificaciones no leídas
  List<ITNotification> get unreadNotifications => 
      _notifications.where((n) => !n.isRead).toList();

  /// Obtener cantidad de notificaciones no leídas
  int get unreadCount => unreadNotifications.length;

  /// Actualizar configuración
  Future<void> updateSettings(NotificationSettings newSettings) async {
    _settings = newSettings;
    await _saveSettings();
    _logger.info('NotificationService', 'Notification settings updated');
  }

  /// Marcar notificación como leída
  Future<void> markAsRead(String notificationId) async {
    final index = _notifications.indexWhere((n) => n.id == notificationId);
    if (index != -1) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
      await _saveNotifications();
      _logger.info('NotificationService', 'Notification marked as read: $notificationId');
    }
  }

  /// Marcar todas como leídas
  Future<void> markAllAsRead() async {
    for (int i = 0; i < _notifications.length; i++) {
      _notifications[i] = _notifications[i].copyWith(isRead: true);
    }
    await _saveNotifications();
    _logger.info('NotificationService', 'All notifications marked as read');
  }

  /// Eliminar notificación
  Future<void> deleteNotification(String notificationId) async {
    _notifications.removeWhere((n) => n.id == notificationId);
    await _saveNotifications();
    _logger.info('NotificationService', 'Notification deleted: $notificationId');
  }

  /// Limpiar todas las notificaciones
  Future<void> clearAllNotifications() async {
    _notifications.clear();
    await _saveNotifications();
    _logger.info('NotificationService', 'All notifications cleared');
  }

  /// Enviar notificación local programada (para mantenimiento, etc.)
  Future<void> scheduleNotification({
    required String id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    ITNotificationType type = ITNotificationType.generalAlert,
    Map<String, dynamic>? data,
  }) async {
    if (!_settings.enableLocalNotifications) return;

    try {
      const androidDetails = AndroidNotificationDetails(
        'it_notifications',
        'IT Notifications',
        channelDescription: 'Notificaciones del módulo IT Management',
        importance: Importance.high,
        priority: Priority.high,
      );

      const iosDetails = DarwinNotificationDetails();
      const notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      // Nota: Para notificaciones programadas, necesitarías implementar una solución personalizada
      // Por ahora, mostraremos la notificación inmediatamente
      await _localNotifications.show(
        id.hashCode,
        title,
        body,
        notificationDetails,
        payload: jsonEncode({
          'id': id,
          'type': type.value,
          'title': title,
          'body': body,
          'data': data,
          'created_at': DateTime.now().toIso8601String(),
          'scheduled_for': scheduledDate.toIso8601String(),
        }),
      );

      _logger.info('NotificationService', 'Notification scheduled for: $scheduledDate');
    } catch (e) {
      _logger.error('NotificationService', 'Failed to schedule notification: $e');
    }
  }

  /// Cancelar notificación programada
  Future<void> cancelScheduledNotification(String id) async {
    await _localNotifications.cancel(id.hashCode);
    _logger.info('NotificationService', 'Scheduled notification cancelled: $id');
  }

  /// Obtener token FCM actual
  Future<String?> getFCMToken() async {
    return _settings.fcmToken ?? await _getFCMToken();
  }

  /// Suscribirse a tópico
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      _logger.info('NotificationService', 'Subscribed to topic: $topic');
    } catch (e) {
      _logger.error('NotificationService', 'Failed to subscribe to topic $topic: $e');
    }
  }

  /// Desuscribirse de tópico
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      _logger.info('NotificationService', 'Unsubscribed from topic: $topic');
    } catch (e) {
      _logger.error('NotificationService', 'Failed to unsubscribe from topic $topic: $e');
    }
  }

  /// Persistencia

  /// Cargar configuración
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final settingsJson = prefs.getString(_settingsKey);
      if (settingsJson != null) {
        final data = jsonDecode(settingsJson);
        _settings = NotificationSettings.fromJson(data);
      }
    } catch (e) {
      _logger.error('NotificationService', 'Failed to load notification settings: $e');
    }
  }

  /// Guardar configuración
  Future<void> _saveSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_settingsKey, jsonEncode(_settings.toJson()));
    } catch (e) {
      _logger.error('NotificationService', 'Failed to save notification settings: $e');
    }
  }

  /// Cargar notificaciones almacenadas
  Future<void> _loadStoredNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = prefs.getStringList(_notificationsKey) ?? [];
      
      _notifications.clear();
      for (final notificationJson in notificationsJson) {
        try {
          final data = jsonDecode(notificationJson);
          final notification = ITNotification.fromJson(data);
          _notifications.add(notification);
        } catch (e) {
          _logger.warning('NotificationService', 'Failed to parse stored notification: $e');
        }
      }
      
      _logger.info('NotificationService', 'Loaded ${_notifications.length} stored notifications');
    } catch (e) {
      _logger.error('NotificationService', 'Failed to load stored notifications: $e');
    }
  }

  /// Guardar notificaciones
  Future<void> _saveNotifications() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final notificationsJson = _notifications
          .take(100) // Mantener solo las últimas 100
          .map((n) => jsonEncode(n.toJson()))
          .toList();
      
      await prefs.setStringList(_notificationsKey, notificationsJson);
    } catch (e) {
      _logger.error('NotificationService', 'Failed to save notifications: $e');
    }
  }

  /// Guardar token FCM
  Future<void> _saveFCMToken(String token) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_fcmTokenKey, token);
    } catch (e) {
      _logger.error('NotificationService', 'Failed to save FCM token: $e');
    }
  }

  /// Limpiar recursos
  Future<void> dispose() async {
    await _notificationController.close();
    _isInitialized = false;
    _logger.info('NotificationService', 'NotificationService disposed');
  }
}

/// Función global para manejar mensajes en segundo plano
@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  LoggerService().info('NotificationService', 'Background message handled: ${message.notification?.title}');
}
