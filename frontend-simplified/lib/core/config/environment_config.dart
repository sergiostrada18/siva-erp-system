// 🌐 Configuración de Entorno - Auto-detección de red
// Detecta automáticamente si usar localhost o IP de red

class EnvironmentConfig {
  static String? _cachedBaseUrl;
  static String? _cachedApiUrl;
  
  /// Obtiene la URL base del servidor según el entorno
  static String get baseUrl {
    if (_cachedBaseUrl != null) return _cachedBaseUrl!;
    
    // Detectar si estamos ejecutando desde IP de red
    final currentHost = Uri.base.host;
    final currentPort = Uri.base.port;
    final fullUrl = Uri.base.toString();
    
    print('🌐 Host actual: $currentHost:$currentPort');
    print('🌐 URL completa actual: $fullUrl');
    print('🌐 URL base actual: ${Uri.base}');
    
    if (currentHost == 'localhost' || currentHost == '127.0.0.1') {
      _cachedBaseUrl = 'http://localhost:8000';
      print('🏠 Detectado localhost, usando: $_cachedBaseUrl');
    } else if (currentHost.startsWith('192.168.') || currentHost.startsWith('10.') || currentHost.startsWith('172.')) {
      // Es una IP de red privada
      _cachedBaseUrl = 'http://$currentHost:8000';
      print('📡 Detectada IP de red privada, usando: $_cachedBaseUrl');
    } else {
      // Usar la misma IP que el frontend pero puerto 8000
      _cachedBaseUrl = 'http://$currentHost:8000';
      print('🌍 Detectada IP externa, usando: $_cachedBaseUrl');
    }
    
    print('✅ Base URL final: $_cachedBaseUrl');
    return _cachedBaseUrl!;
  }
  
  /// Obtiene la URL de la API
  static String get apiUrl {
    if (_cachedApiUrl != null) return _cachedApiUrl!;
    
    _cachedApiUrl = '$baseUrl/api/v1';
    print('🔗 API URL: $_cachedApiUrl');
    return _cachedApiUrl!;
  }
  
  /// Obtiene la URL de WebSocket
  static String get webSocketUrl {
    final wsProtocol = baseUrl.startsWith('https') ? 'wss' : 'ws';
    final host = Uri.parse(baseUrl).host;
    final port = Uri.parse(baseUrl).port;
    return '$wsProtocol://$host:$port/ws';
  }
  
  /// Reset cache (útil para testing)
  static void resetCache() {
    _cachedBaseUrl = null;
    _cachedApiUrl = null;
  }
  
  /// Información de debug
  static Map<String, String> get debugInfo => {
    'currentHost': Uri.base.host,
    'currentPort': Uri.base.port.toString(),
    'baseUrl': baseUrl,
    'apiUrl': apiUrl,
    'webSocketUrl': webSocketUrl,
  };
}
