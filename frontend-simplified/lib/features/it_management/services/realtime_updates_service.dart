// 🔔 IT Management Module - Real-time Updates Service
// Servicio para actualizaciones en tiempo real via WebSocket

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import '../../../utils/storage_util.dart';

/// Tipos de eventos en tiempo real para IT
enum ITRealtimeEventType {
  assetCreated,
  assetUpdated,
  assetDeleted,
  assetAssigned,
  assetReturned,
  maintenanceScheduled,
  maintenanceCompleted,
  ticketCreated,
  ticketUpdated,
  ticketClosed,
  consumableStockLow,
  consumableExpired,
  userConnected,
  userDisconnected,
  systemAlert,
  syncCompleted,
  moduleUpdated,
}

/// Evento en tiempo real
class ITRealtimeEvent {
  final ITRealtimeEventType type;
  final String id;
  final Map<String, dynamic> data;
  final DateTime timestamp;
  final String? userId;
  final String? assetId;

  const ITRealtimeEvent({
    required this.type,
    required this.id,
    required this.data,
    required this.timestamp,
    this.userId,
    this.assetId,
  });

  factory ITRealtimeEvent.fromJson(Map<String, dynamic> json) {
    return ITRealtimeEvent(
      type: ITRealtimeEventType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ITRealtimeEventType.systemAlert,
      ),
      id: json['id'] ?? '',
      data: json['data'] ?? {},
      timestamp: DateTime.tryParse(json['timestamp'] ?? '') ?? DateTime.now(),
      userId: json['user_id'],
      assetId: json['asset_id'],
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'id': id,
    'data': data,
    'timestamp': timestamp.toIso8601String(),
    if (userId != null) 'user_id': userId,
    if (assetId != null) 'asset_id': assetId,
  };
}

/// Estados de conexión WebSocket
enum ConnectionState {
  disconnected,
  connecting,
  connected,
  reconnecting,
  failed,
}

/// Configuración de reconexión
class ReconnectionConfig {
  final int maxRetries;
  final Duration initialDelay;
  final Duration maxDelay;
  final double backoffMultiplier;

  const ReconnectionConfig({
    this.maxRetries = 5,
    this.initialDelay = const Duration(seconds: 1),
    this.maxDelay = const Duration(seconds: 30),
    this.backoffMultiplier = 2.0,
  });
}

/// Servicio de actualizaciones en tiempo real para IT
class ITRealtimeUpdatesService {
  static ITRealtimeUpdatesService? _instance;
  static ITRealtimeUpdatesService get instance => 
      _instance ??= ITRealtimeUpdatesService._();

  ITRealtimeUpdatesService._();

  WebSocket? _socket;
  ConnectionState _connectionState = ConnectionState.disconnected;
  final ReconnectionConfig _reconnectionConfig = const ReconnectionConfig();
  
  int _currentRetryCount = 0;
  Timer? _reconnectionTimer;
  Timer? _heartbeatTimer;

  // Streams de eventos
  final StreamController<ITRealtimeEvent> _eventController = 
      StreamController<ITRealtimeEvent>.broadcast();
  final StreamController<ConnectionState> _connectionController = 
      StreamController<ConnectionState>.broadcast();

  /// Stream de eventos en tiempo real
  Stream<ITRealtimeEvent> get eventStream => _eventController.stream;

  /// Stream de estado de conexión
  Stream<ConnectionState> get connectionStream => _connectionController.stream;

  /// Estado actual de la conexión
  ConnectionState get connectionState => _connectionState;

  /// Conectar al servidor WebSocket
  Future<void> connect({String? customUrl}) async {
    if (_connectionState == ConnectionState.connected || 
        _connectionState == ConnectionState.connecting) {
      return;
    }

    _updateConnectionState(ConnectionState.connecting);

    try {
      final token = await StorageUtil.getToken();
      if (token == null) {
        throw Exception('Token de autenticación no disponible');
      }

      final wsUrl = customUrl ?? 'ws://localhost:8000/ws/it-module';
      final uri = Uri.parse('$wsUrl?token=$token');

      _socket = await WebSocket.connect(
        uri.toString(),
        headers: {'Authorization': 'Bearer $token'},
      );

      _socket!.listen(
        _handleMessage,
        onDone: _handleDisconnection,
        onError: _handleError,
      );

      _updateConnectionState(ConnectionState.connected);
      _currentRetryCount = 0;
      _startHeartbeat();

      print('✅ Conectado al servidor WebSocket IT');
    } catch (e) {
      print('❌ Error conectando a WebSocket: $e');
      _updateConnectionState(ConnectionState.failed);
      _scheduleReconnection();
    }
  }

  /// Desconectar del servidor WebSocket
  Future<void> disconnect() async {
    _stopHeartbeat();
    _stopReconnection();
    
    if (_socket != null) {
      await _socket!.close();
      _socket = null;
    }
    
    _updateConnectionState(ConnectionState.disconnected);
    print('🔌 Desconectado del servidor WebSocket IT');
  }

  /// Enviar evento al servidor
  Future<void> sendEvent(ITRealtimeEvent event) async {
    if (_connectionState != ConnectionState.connected || _socket == null) {
      print('⚠️ No se puede enviar evento: no hay conexión');
      return;
    }

    try {
      final message = json.encode({
        'type': 'event',
        'payload': event.toJson(),
      });

      _socket!.add(message);
    } catch (e) {
      print('❌ Error enviando evento: $e');
    }
  }

  /// Suscribirse a eventos específicos de activos
  Stream<ITRealtimeEvent> subscribeToAsset(String assetId) {
    return eventStream.where((event) => event.assetId == assetId);
  }

  /// Suscribirse a tipos específicos de eventos
  Stream<ITRealtimeEvent> subscribeToEventType(ITRealtimeEventType type) {
    return eventStream.where((event) => event.type == type);
  }

  /// Suscribirse a eventos de tickets
  Stream<ITRealtimeEvent> subscribeToTickets() {
    return eventStream.where((event) => 
        event.type == ITRealtimeEventType.ticketCreated ||
        event.type == ITRealtimeEventType.ticketUpdated ||
        event.type == ITRealtimeEventType.ticketClosed);
  }

  /// Suscribirse a eventos de mantenimiento
  Stream<ITRealtimeEvent> subscribeToMaintenance() {
    return eventStream.where((event) => 
        event.type == ITRealtimeEventType.maintenanceScheduled ||
        event.type == ITRealtimeEventType.maintenanceCompleted);
  }

  /// Suscribirse a alertas del sistema
  Stream<ITRealtimeEvent> subscribeToSystemAlerts() {
    return eventStream.where((event) => 
        event.type == ITRealtimeEventType.systemAlert ||
        event.type == ITRealtimeEventType.consumableStockLow ||
        event.type == ITRealtimeEventType.consumableExpired);
  }

  /// Maneja mensajes recibidos del WebSocket
  void _handleMessage(dynamic message) {
    try {
      final Map<String, dynamic> data = json.decode(message);
      
      switch (data['type']) {
        case 'event':
          final event = ITRealtimeEvent.fromJson(data['payload']);
          _eventController.add(event);
          break;
          
        case 'ping':
          _sendPong();
          break;
          
        case 'system':
          _handleSystemMessage(data['payload']);
          break;
          
        default:
          print('📨 Mensaje WebSocket no reconocido: ${data['type']}');
      }
    } catch (e) {
      print('❌ Error procesando mensaje WebSocket: $e');
    }
  }

  /// Maneja mensajes del sistema
  void _handleSystemMessage(Map<String, dynamic> payload) {
    final messageType = payload['message_type'];
    
    switch (messageType) {
      case 'connection_acknowledged':
        print('✅ Conexión WebSocket IT reconocida por el servidor');
        break;
        
      case 'module_updated':
        final event = ITRealtimeEvent(
          type: ITRealtimeEventType.moduleUpdated,
          id: 'system_${DateTime.now().millisecondsSinceEpoch}',
          data: payload,
          timestamp: DateTime.now(),
        );
        _eventController.add(event);
        break;
        
      case 'force_refresh':
        final event = ITRealtimeEvent(
          type: ITRealtimeEventType.syncCompleted,
          id: 'refresh_${DateTime.now().millisecondsSinceEpoch}',
          data: {'force_refresh': true},
          timestamp: DateTime.now(),
        );
        _eventController.add(event);
        break;
        
      default:
        print('📨 Mensaje del sistema no reconocido: $messageType');
    }
  }

  /// Maneja desconexión del WebSocket
  void _handleDisconnection() {
    print('🔌 WebSocket IT desconectado');
    _updateConnectionState(ConnectionState.disconnected);
    _stopHeartbeat();
    _scheduleReconnection();
  }

  /// Maneja errores del WebSocket
  void _handleError(dynamic error) {
    print('❌ Error en WebSocket IT: $error');
    _updateConnectionState(ConnectionState.failed);
    _scheduleReconnection();
  }

  /// Programa reconexión automática
  void _scheduleReconnection() {
    if (_currentRetryCount >= _reconnectionConfig.maxRetries) {
      print('❌ Máximo número de reintentos alcanzado para WebSocket IT');
      _updateConnectionState(ConnectionState.failed);
      return;
    }

    _updateConnectionState(ConnectionState.reconnecting);
    
    final delay = Duration(
      milliseconds: (_reconnectionConfig.initialDelay.inMilliseconds * 
          (1 << _currentRetryCount)).clamp(
        _reconnectionConfig.initialDelay.inMilliseconds,
        _reconnectionConfig.maxDelay.inMilliseconds,
      ),
    );

    _reconnectionTimer = Timer(delay, () async {
      _currentRetryCount++;
      print('🔄 Reintentando conexión WebSocket IT (intento $_currentRetryCount)');
      await connect();
    });
  }

  /// Detiene la reconexión automática
  void _stopReconnection() {
    _reconnectionTimer?.cancel();
    _reconnectionTimer = null;
    _currentRetryCount = 0;
  }

  /// Inicia el heartbeat para mantener la conexión viva
  void _startHeartbeat() {
    _heartbeatTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _sendPing();
    });
  }

  /// Detiene el heartbeat
  void _stopHeartbeat() {
    _heartbeatTimer?.cancel();
    _heartbeatTimer = null;
  }

  /// Envía ping al servidor
  void _sendPing() {
    if (_connectionState == ConnectionState.connected && _socket != null) {
      final message = json.encode({'type': 'ping', 'timestamp': DateTime.now().toIso8601String()});
      _socket!.add(message);
    }
  }

  /// Envía pong al servidor
  void _sendPong() {
    if (_connectionState == ConnectionState.connected && _socket != null) {
      final message = json.encode({'type': 'pong', 'timestamp': DateTime.now().toIso8601String()});
      _socket!.add(message);
    }
  }

  /// Actualiza el estado de conexión
  void _updateConnectionState(ConnectionState newState) {
    if (_connectionState != newState) {
      _connectionState = newState;
      _connectionController.add(newState);
    }
  }

  /// Limpiar recursos
  void dispose() {
    disconnect();
    _eventController.close();
    _connectionController.close();
  }
}

/// Widget helper para mostrar estado de conexión en tiempo real
class ITRealtimeConnectionIndicator {
  static String getConnectionStatusText(ConnectionState state) {
    switch (state) {
      case ConnectionState.connected:
        return '🟢 En tiempo real';
      case ConnectionState.connecting:
        return '🟡 Conectando...';
      case ConnectionState.reconnecting:
        return '🟡 Reconectando...';
      case ConnectionState.disconnected:
        return '⚪ Desconectado';
      case ConnectionState.failed:
        return '🔴 Sin conexión';
    }
  }

  static bool isConnected(ConnectionState state) {
    return state == ConnectionState.connected;
  }
}

/// Mixin para widgets que necesitan actualizaciones en tiempo real
mixin ITRealtimeUpdates {
  StreamSubscription<ITRealtimeEvent>? _eventSubscription;
  StreamSubscription<ConnectionState>? _connectionSubscription;

  /// Inicializar actualizaciones en tiempo real
  void initRealtimeUpdates() {
    final service = ITRealtimeUpdatesService.instance;
    
    _eventSubscription = service.eventStream.listen(onRealtimeEvent);
    _connectionSubscription = service.connectionStream.listen(onConnectionStateChanged);
    
    // Conectar si no está conectado
    if (service.connectionState == ConnectionState.disconnected) {
      service.connect();
    }
  }

  /// Limpiar suscripciones
  void disposeRealtimeUpdates() {
    _eventSubscription?.cancel();
    _connectionSubscription?.cancel();
  }

  /// Override en el widget para manejar eventos
  void onRealtimeEvent(ITRealtimeEvent event) {
    // Implementar en el widget que use este mixin
  }

  /// Override en el widget para manejar cambios de conexión
  void onConnectionStateChanged(ConnectionState state) {
    // Implementar en el widget que use este mixin
  }
}
