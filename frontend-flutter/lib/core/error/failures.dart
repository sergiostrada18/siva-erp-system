import 'package:equatable/equatable.dart';

/// Abstract base class for all failures in the application
abstract class Failure extends Equatable {
  const Failure(this.message, this.statusCode);

  final String message;
  final int statusCode;

  @override
  List<Object> get props => [message, statusCode];
}

/// Network-related failures
class NetworkFailure extends Failure {
  const NetworkFailure({
    String message = 'Network error occurred',
    int statusCode = 0,
  }) : super(message, statusCode);
}

/// Server-related failures
class ServerFailure extends Failure {
  const ServerFailure({
    String message = 'Server error occurred',
    int statusCode = 500,
  }) : super(message, statusCode);
}

/// Authentication-related failures
class AuthFailure extends Failure {
  const AuthFailure({
    String message = 'Authentication failed',
    int statusCode = 401,
  }) : super(message, statusCode);
}

/// Validation-related failures
class ValidationFailure extends Failure {
  const ValidationFailure({
    String message = 'Validation failed',
    int statusCode = 400,
  }) : super(message, statusCode);
}

/// Not found failures
class NotFoundFailure extends Failure {
  const NotFoundFailure({
    String message = 'Resource not found',
    int statusCode = 404,
  }) : super(message, statusCode);
}

/// Permission-related failures
class PermissionFailure extends Failure {
  const PermissionFailure({
    String message = 'Permission denied',
    int statusCode = 403,
  }) : super(message, statusCode);
}

/// Cache-related failures
class CacheFailure extends Failure {
  const CacheFailure({
    String message = 'Cache error occurred',
    int statusCode = 0,
  }) : super(message, statusCode);
}

/// General application failures
class GeneralFailure extends Failure {
  const GeneralFailure({
    String message = 'An unexpected error occurred',
    int statusCode = 0,
  }) : super(message, statusCode);
}