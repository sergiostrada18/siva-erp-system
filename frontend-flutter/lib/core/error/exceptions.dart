import 'failures.dart';

/// Custom exceptions that get mapped to failures
class ServerException implements Exception {
  const ServerException(this.message, this.statusCode);

  final String message;
  final int statusCode;
}

class NetworkException implements Exception {
  const NetworkException(this.message);

  final String message;
}

class CacheException implements Exception {
  const CacheException(this.message);

  final String message;
}

class AuthException implements Exception {
  const AuthException(this.message, this.statusCode);

  final String message;
  final int statusCode;
}

class ValidationException implements Exception {
  const ValidationException(this.message);

  final String message;
}

/// Extension to convert exceptions to failures
extension ExceptionToFailure on Exception {
  Failure toFailure() {
    if (this is ServerException) {
      final exception = this as ServerException;
      return ServerFailure(
        message: exception.message,
        statusCode: exception.statusCode,
      );
    }
    
    if (this is NetworkException) {
      final exception = this as NetworkException;
      return NetworkFailure(message: exception.message);
    }
    
    if (this is CacheException) {
      final exception = this as CacheException;
      return CacheFailure(message: exception.message);
    }
    
    if (this is AuthException) {
      final exception = this as AuthException;
      return AuthFailure(
        message: exception.message,
        statusCode: exception.statusCode,
      );
    }
    
    if (this is ValidationException) {
      final exception = this as ValidationException;
      return ValidationFailure(message: exception.message);
    }
    
    return GeneralFailure(message: toString());
  }
}