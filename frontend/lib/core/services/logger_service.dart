// 🌐 Clean Architecture - Logger Service
// 📝 Servicio de logging centralizado
// ✅ Logs estructurados para desarrollo y producción

import 'dart:developer' as developer;

/// Nivel de logging
enum LogLevel {
  debug,
  info,
  warning,
  error,
  critical,
}

/// Servicio de logging centralizado
class LoggerService {
  static const String _tag = 'SIVA_ERP';
  
  static final LoggerService _instance = LoggerService._internal();
  factory LoggerService() => _instance;
  LoggerService._internal();
  bool _enableDebugLogs = true;

  /// Configurar si los logs de debug están habilitados
  void enableDebugLogs(bool enable) {
    _enableDebugLogs = enable;
  }

  /// Log de debug
  void debug(String module, String message, [Object? data]) {
    if (_enableDebugLogs) {
      _log(LogLevel.debug, module, message, data);
    }
  }

  /// Log de información
  void info(String module, String message, [Object? data]) {
    _log(LogLevel.info, module, message, data);
  }

  /// Log de advertencia
  void warning(String module, String message, [Object? data]) {
    _log(LogLevel.warning, module, message, data);
  }

  /// Log de error
  void error(String module, String message, [Object? error, StackTrace? stackTrace]) {
    _log(LogLevel.error, module, message, error);
    if (stackTrace != null) {
      developer.log(
        'StackTrace: $stackTrace',
        name: '$_tag:$module',
        level: LogLevel.error.index * 100,
      );
    }
  }

  /// Log crítico
  void critical(String module, String message, [Object? error, StackTrace? stackTrace]) {
    _log(LogLevel.critical, module, message, error);
    if (stackTrace != null) {
      developer.log(
        'StackTrace: $stackTrace',
        name: '$_tag:$module',
        level: LogLevel.critical.index * 100,
      );
    }
  }

  /// Método interno de logging
  void _log(LogLevel level, String module, String message, [Object? data]) {
    final timestamp = DateTime.now().toIso8601String();
    final logMessage = data != null 
        ? '$message | Data: $data'
        : message;

    developer.log(
      '[$timestamp] ${level.name.toUpperCase()}: $logMessage',
      name: '$_tag:$module',
      level: level.index * 100,
    );
  }

  /// Log de evento de usuario (para analytics)
  void userEvent(String event, Map<String, dynamic> properties) {
    info('UserEvent', event, properties);
  }

  /// Log de performance
  void performance(String operation, Duration duration, [Map<String, dynamic>? metadata]) {
    info('Performance', '$operation took ${duration.inMilliseconds}ms', metadata);
  }

  /// Log de API call
  void apiCall(String method, String endpoint, int statusCode, Duration duration) {
    final message = '$method $endpoint - $statusCode (${duration.inMilliseconds}ms)';
    if (statusCode >= 400) {
      warning('API', message);
    } else {
      info('API', message);
    }
  }
}
