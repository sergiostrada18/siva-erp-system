// 🏗️ Core - Exceptions
// 📋 Excepciones personalizadas para manejo de errores
// 🎯 Define excepciones específicas para diferentes capas

/// Excepción base para todas las excepciones personalizadas
abstract class AppException implements Exception {
  final String message;
  const AppException({required this.message});
  
  @override
  String toString() => message;
}

/// Excepción de servidor/API
class ServerException extends AppException {
  final int? statusCode;
  
  const ServerException({
    required String message,
    this.statusCode,
  }) : super(message: message);
  
  @override
  String toString() => 'ServerException: $message (Status: $statusCode)';
}

/// Excepción de recurso no encontrado
class NotFoundException extends AppException {
  const NotFoundException({required String message}) : super(message: message);
  
  @override
  String toString() => 'NotFoundException: $message';
}

/// Excepción de cache
class CacheException extends AppException {
  const CacheException({required String message}) : super(message: message);
  
  @override
  String toString() => 'CacheException: $message';
}

/// Excepción de red/conectividad
class NetworkException extends AppException {
  const NetworkException({required String message}) : super(message: message);
  
  @override
  String toString() => 'NetworkException: $message';
}

/// Excepción para errores de validación (422)
class ValidationException extends AppException {
  final Map<String, List<String>>? fieldErrors;

  const ValidationException({
    required String message,
    this.fieldErrors,
  }) : super(message: message);

  @override
  String toString() {
    if (fieldErrors != null && fieldErrors!.isNotEmpty) {
      final errorDetails = fieldErrors!.entries
          .map((e) => '${e.key}: ${e.value.join(", ")}')
          .join('\n');
      return 'ValidationException: $message\nErrors:\n$errorDetails';
    }
    return 'ValidationException: $message';
  }
}

/// Excepción para solicitudes malformadas (400)
class BadRequestException extends AppException {
  const BadRequestException({required String message}) : super(message: message);

  @override
  String toString() => 'BadRequestException: $message';
}

/// Excepción para errores de autenticación (401)
class UnauthorizedException extends AppException {
  const UnauthorizedException({required String message}) : super(message: message);

  @override
  String toString() => 'UnauthorizedException: $message';
}

/// Excepción para errores de autorización (403)
class ForbiddenException extends AppException {
  const ForbiddenException({required String message}) : super(message: message);

  @override
  String toString() => 'ForbiddenException: $message';
}

/// Excepción de autenticación
class AuthenticationException extends AppException {
  const AuthenticationException({required String message}) : super(message: message);
  
  @override
  String toString() => 'AuthenticationException: $message';
}

/// Excepción de autorización
class AuthorizationException extends AppException {
  const AuthorizationException({required String message}) : super(message: message);
  
  @override
  String toString() => 'AuthorizationException: $message';
}

/// Excepción de validación
class ValidationException extends AppException {
  final Map<String, List<String>>? errors;
  
  const ValidationException({
    required String message,
    this.errors,
  }) : super(message: message);
  
  @override
  String toString() => 'ValidationException: $message ${errors != null ? '(Errors: $errors)' : ''}';
}

/// Excepción de timeout
class TimeoutException extends AppException {
  const TimeoutException({required String message}) : super(message: message);
  
  @override
  String toString() => 'TimeoutException: $message';
}

/// Excepción de formato de datos
class DataFormatException extends AppException {
  const DataFormatException({required String message}) : super(message: message);
  
  @override
  String toString() => 'DataFormatException: $message';
}
