// 🏗️ Clean Architecture - Audit Module
// 📁 Core Layer - Failures

import 'package:equatable/equatable.dart';

/// Clase base para fallos de auditoría
abstract class AuditFailure extends Equatable {
  final String message;
  
  const AuditFailure(this.message);
  
  @override
  List<Object> get props => [message];
}

/// Fallo de servidor
class ServerFailure extends AuditFailure {
  const ServerFailure(super.message);
}

/// Fallo de conexión
class ConnectionFailure extends AuditFailure {
  const ConnectionFailure(super.message);
}

/// Fallo de caché
class CacheFailure extends AuditFailure {
  const CacheFailure(super.message);
}

/// Fallo de autorización
class AuthorizationFailure extends AuditFailure {
  const AuthorizationFailure(super.message);
}

/// Fallo de validación
class ValidationFailure extends AuditFailure {
  const ValidationFailure(super.message);
}

/// Fallo de formato de datos
class FormatFailure extends AuditFailure {
  const FormatFailure(super.message);
}
