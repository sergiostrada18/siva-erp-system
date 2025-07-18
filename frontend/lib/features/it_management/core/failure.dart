// ❌ IT Management Module - Domain Failures
// Manejo centralizado de errores del dominio IT

import 'package:equatable/equatable.dart';

/// Clase base para todos los fallos del dominio IT
abstract class ITFailure extends Equatable {
  final String message;
  final String? code;
  final Map<String, dynamic>? details;

  const ITFailure({
    required this.message,
    this.code,
    this.details,
  });

  // 🎯 Constructores estáticos para mayor expresividad
  const ITFailure.network(String message) : this(message: message, code: 'NETWORK_ERROR');
  const ITFailure.server(String message) : this(message: message, code: 'SERVER_ERROR');
  const ITFailure.cache(String message) : this(message: message, code: 'CACHE_ERROR');
  const ITFailure.auth(String message) : this(message: message, code: 'AUTH_ERROR');
  const ITFailure.validation(String message) : this(message: message, code: 'VALIDATION_ERROR');
  const ITFailure.notFound(String message) : this(message: message, code: 'NOT_FOUND');
  const ITFailure.forbidden(String message) : this(message: message, code: 'FORBIDDEN');
  const ITFailure.sync(String message) : this(message: message, code: 'SYNC_ERROR');
  const ITFailure.analytics(String message) : this(message: message, code: 'ANALYTICS_ERROR');
  const ITFailure.realtime(String message) : this(message: message, code: 'REALTIME_ERROR');
  const ITFailure.mobile(String message) : this(message: message, code: 'MOBILE_ERROR');

  @override
  List<Object?> get props => [message, code, details];
}

/// 🌐 Fallo de conectividad de red
class NetworkFailure extends ITFailure {
  const NetworkFailure({
    super.message = 'Error de conexión de red',
    super.code = 'NETWORK_ERROR',
    super.details,
  });
}

/// 🗄️ Fallo del servidor/API
class ServerFailure extends ITFailure {
  const ServerFailure({
    super.message = 'Error del servidor',
    super.code = 'SERVER_ERROR',
    super.details,
  });
}

/// 💾 Fallo de cache local
class CacheFailure extends ITFailure {
  const CacheFailure({
    super.message = 'Error de cache local',
    super.code = 'CACHE_ERROR',
    super.details,
  });
}

/// 🔑 Fallo de autenticación
class AuthFailure extends ITFailure {
  const AuthFailure({
    super.message = 'Error de autenticación',
    super.code = 'AUTH_ERROR',
    super.details,
  });
}

/// 🚫 Fallo de recurso no encontrado
class NotFoundFailure extends ITFailure {
  const NotFoundFailure({
    super.message = 'Recurso no encontrado',
    super.code = 'NOT_FOUND',
    super.details,
  });
}

/// 🔒 Fallo de permisos insuficientes
class ForbiddenFailure extends ITFailure {
  const ForbiddenFailure({
    super.message = 'Permisos insuficientes',
    super.code = 'FORBIDDEN',
    super.details,
  });
}

/// ⚠️ Fallo de validación
class ValidationFailure extends ITFailure {
  const ValidationFailure({
    super.message = 'Error de validación',
    super.code = 'VALIDATION_ERROR',
    super.details,
  });
}

/// 🔄 Fallo de sincronización offline
class SyncFailure extends ITFailure {
  const SyncFailure({
    super.message = 'Error de sincronización',
    super.code = 'SYNC_ERROR',
    super.details,
  });
}

/// 📊 Fallo de analytics
class AnalyticsFailure extends ITFailure {
  const AnalyticsFailure({
    super.message = 'Error de analytics',
    super.code = 'ANALYTICS_ERROR',
    super.details,
  });
}

/// 🔔 Fallo de actualizaciones en tiempo real
class RealtimeFailure extends ITFailure {
  const RealtimeFailure({
    super.message = 'Error de tiempo real',
    super.code = 'REALTIME_ERROR',
    super.details,
  });
}

/// 📱 Fallo de optimización móvil
class MobileOptimizationFailure extends ITFailure {
  const MobileOptimizationFailure({
    super.message = 'Error de optimización móvil',
    super.code = 'MOBILE_ERROR',
    super.details,
  });
}
