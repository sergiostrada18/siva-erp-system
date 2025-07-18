// 📈 IT Management Module - Analytics Service
// Servicio de métricas de uso del módulo IT

import 'dart:async';
import 'package:dio/dio.dart';
import '../../../utils/storage_util.dart';

/// Eventos de analytics para el módulo IT
enum ITAnalyticsEvent {
  assetViewed,
  assetCreated,
  assetUpdated,
  assetDeleted,
  assetAssigned,
  assetReturned,
  maintenanceScheduled,
  maintenanceCompleted,
  ticketCreated,
  ticketClosed,
  knowledgeBaseAccessed,
  consumableUsed,
  moduleAccessed,
  moduleExited,
  searchPerformed,
  filterApplied,
  reportGenerated,
  exportCompleted,
  syncCompleted,
  errorOccurred,
}

/// Métricas de rendimiento
class PerformanceMetrics {
  final String operation;
  final Duration duration;
  final bool success;
  final DateTime timestamp;
  final Map<String, dynamic> metadata;

  const PerformanceMetrics({
    required this.operation,
    required this.duration,
    required this.success,
    required this.timestamp,
    this.metadata = const {},
  });

  Map<String, dynamic> toJson() => {
    'operation': operation,
    'duration_ms': duration.inMilliseconds,
    'success': success,
    'timestamp': timestamp.toIso8601String(),
    'metadata': metadata,
  };
}

/// Servicio de analytics para el módulo IT
class ITAnalyticsService {
  final Dio dio;
  final List<Map<String, dynamic>> _eventQueue = [];
  Timer? _flushTimer;

  ITAnalyticsService({
    required this.dio,
  }) {
    _startPeriodicFlush();
  }

  /// Configurar headers con autenticación JWT
  Future<void> _configureHeaders() async {
    final token = await StorageUtil.getToken();
    if (token != null) {
      dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  /// Registrar evento de analytics
  Future<void> trackEvent(
    ITAnalyticsEvent event, {
    Map<String, dynamic> properties = const {},
    String? assetId,
    String? userId,
  }) async {
    try {
      final eventData = {
        'module': 'it_management',
        'event': event.name,
        'timestamp': DateTime.now().toIso8601String(),
        'properties': {
          ...properties,
          if (assetId != null) 'asset_id': assetId,
          if (userId != null) 'user_id': userId,
        },
        'session_id': await _getSessionId(),
        'platform': _getPlatform(),
      };

      // Agregar a la cola para envío por lotes
      _eventQueue.add(eventData);

      // Si la cola está llena, enviar inmediatamente
      if (_eventQueue.length >= 10) {
        await _flushEvents();
      }
    } catch (e) {
      print('⚠️ Error registrando evento de analytics: $e');
    }
  }

  /// Rastrear métrica de rendimiento
  Future<void> trackPerformance(PerformanceMetrics metrics) async {
    try {
      await trackEvent(
        ITAnalyticsEvent.moduleAccessed,
        properties: metrics.toJson(),
      );
    } catch (e) {
      print('⚠️ Error registrando métrica de rendimiento: $e');
    }
  }

  /// Rastrear error del sistema
  Future<void> trackError(
    String errorType,
    String errorMessage, {
    Map<String, dynamic> context = const {},
  }) async {
    try {
      await trackEvent(
        ITAnalyticsEvent.errorOccurred,
        properties: {
          'error_type': errorType,
          'error_message': errorMessage,
          'context': context,
        },
      );
    } catch (e) {
      print('⚠️ Error registrando error en analytics: $e');
    }
  }

  /// Rastrear comportamiento del usuario
  Future<void> trackUserBehavior(
    String action,
    String screen, {
    Map<String, dynamic> details = const {},
  }) async {
    try {
      await trackEvent(
        ITAnalyticsEvent.moduleAccessed,
        properties: {
          'action': action,
          'screen': screen,
          'details': details,
        },
      );
    } catch (e) {
      print('⚠️ Error registrando comportamiento de usuario: $e');
    }
  }

  /// Obtener métricas de uso del módulo
  Future<Map<String, dynamic>?> getModuleUsageMetrics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      await _configureHeaders();
      final queryParams = <String, String>{
        'module': 'it_management',
        if (startDate != null) 'start_date': startDate.toIso8601String(),
        if (endDate != null) 'end_date': endDate.toIso8601String(),
      };

      final response = await dio.get(
        '/analytics/module-usage',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        print('⚠️ Error obteniendo métricas: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('⚠️ Error obteniendo métricas de uso: $e');
      return null;
    }
  }

  /// Obtener métricas de rendimiento
  Future<Map<String, dynamic>?> getPerformanceMetrics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      await _configureHeaders();
      final queryParams = <String, String>{
        'module': 'it_management',
        'metric_type': 'performance',
        if (startDate != null) 'start_date': startDate.toIso8601String(),
        if (endDate != null) 'end_date': endDate.toIso8601String(),
      };

      final response = await dio.get(
        '/analytics/performance',
        queryParameters: queryParams,
      );

      if (response.statusCode == 200) {
        return response.data as Map<String, dynamic>;
      } else {
        print('⚠️ Error obteniendo métricas de rendimiento: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      print('⚠️ Error obteniendo métricas de rendimiento: $e');
      return null;
    }
  }

  /// Ejecutar función con seguimiento de rendimiento
  Future<T> measurePerformance<T>(
    String operationName,
    Future<T> Function() operation, {
    Map<String, dynamic> metadata = const {},
  }) async {
    final stopwatch = Stopwatch()..start();
    bool success = false;

    try {
      final result = await operation();
      success = true;
      return result;
    } catch (e) {
      await trackError(
        'performance_error',
        'Error en operación $operationName: $e',
        context: metadata,
      );
      rethrow;
    } finally {
      stopwatch.stop();
      
      final performanceMetrics = PerformanceMetrics(
        operation: operationName,
        duration: stopwatch.elapsed,
        success: success,
        timestamp: DateTime.now(),
        metadata: metadata,
      );

      await trackPerformance(performanceMetrics);
    }
  }

  /// Enviar eventos en cola al servidor
  Future<void> _flushEvents() async {
    if (_eventQueue.isEmpty) return;

    try {
      await _configureHeaders();
      final response = await dio.post(
        '/analytics/events',
        data: {'events': List.from(_eventQueue)},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        _eventQueue.clear();
      } else {
        print('⚠️ Error enviando eventos de analytics: ${response.statusCode}');
      }
    } catch (e) {
      print('⚠️ Error enviando eventos: $e');
    }
  }

  /// Configurar envío periódico de eventos
  void _startPeriodicFlush() {
    _flushTimer = Timer.periodic(const Duration(minutes: 5), (_) {
      _flushEvents();
    });
  }

  /// Obtener ID de sesión único
  Future<String> _getSessionId() async {
    final sessionId = await StorageUtil.getString('session_id');
    if (sessionId != null) {
      return sessionId;
    }

    final newSessionId = 'session_${DateTime.now().millisecondsSinceEpoch}';
    await StorageUtil.setString('session_id', newSessionId);
    return newSessionId;
  }

  /// Detectar plataforma actual
  String _getPlatform() {
    // En una implementación real, usar Platform.isAndroid, Platform.isIOS, etc.
    return 'web'; // Por defecto web para este ejemplo
  }

  /// Limpiar recursos
  void dispose() {
    _flushTimer?.cancel();
    _flushEvents(); // Enviar eventos pendientes antes de cerrar
  }
}

/// Singleton para facilitar el acceso global
class ITAnalytics {
  static ITAnalyticsService? _instance;

  static ITAnalyticsService get instance {
    if (_instance == null) {
      throw Exception('ITAnalytics no ha sido inicializado. Usa setInstance() primero.');
    }
    return _instance!;
  }

  static void setInstance(ITAnalyticsService service) {
    _instance = service;
  }

  /// Métodos de conveniencia para eventos comunes
  static Future<void> assetViewed(String assetId) => 
      instance.trackEvent(ITAnalyticsEvent.assetViewed, assetId: assetId);

  static Future<void> assetCreated(String assetId) => 
      instance.trackEvent(ITAnalyticsEvent.assetCreated, assetId: assetId);

  static Future<void> assetUpdated(String assetId) => 
      instance.trackEvent(ITAnalyticsEvent.assetUpdated, assetId: assetId);

  static Future<void> assetDeleted(String assetId) => 
      instance.trackEvent(ITAnalyticsEvent.assetDeleted, assetId: assetId);

  static Future<void> moduleAccessed() => 
      instance.trackEvent(ITAnalyticsEvent.moduleAccessed);

  static Future<void> searchPerformed(String query) => 
      instance.trackEvent(ITAnalyticsEvent.searchPerformed, properties: {'query': query});

  static Future<void> errorOccurred(String error, {Map<String, dynamic>? context}) => 
      instance.trackError('general_error', error, context: context ?? {});
}
