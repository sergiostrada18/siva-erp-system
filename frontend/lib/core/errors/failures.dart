// 🌐 Clean Architecture - Failure Types
// ❌ Tipos de errores tipados para manejo funcional
// ✅ Either pattern para control de errores

import 'package:equatable/equatable.dart';

/// Tipo base para todos los fallos
abstract class Failure extends Equatable {
  final String message;
  
  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

/// Fallo de servidor
class ServerFailure extends Failure {
  const ServerFailure(String message) : super(message);
}

/// Fallo de cache/almacenamiento local
class CacheFailure extends Failure {
  const CacheFailure(String message) : super(message);
}

/// Fallo de red/conectividad
class NetworkFailure extends Failure {
  const NetworkFailure(String message) : super(message);
}

/// Fallo de validación
class ValidationFailure extends Failure {
  const ValidationFailure(String message) : super(message);
}

/// Fallo de autenticación
class AuthFailure extends Failure {
  const AuthFailure(String message) : super(message);
}

/// Fallo de autorización/permisos
class PermissionFailure extends Failure {
  const PermissionFailure(String message) : super(message);
}

/// Fallo de datos no encontrados
class NotFoundFailure extends Failure {
  const NotFoundFailure(String message) : super(message);
}

/// Fallo de conflicto (datos duplicados, etc.)
class ConflictFailure extends Failure {
  const ConflictFailure(String message) : super(message);
}

/// Fallo genérico/desconocido
class UnknownFailure extends Failure {
  const UnknownFailure(String message) : super(message);
}
