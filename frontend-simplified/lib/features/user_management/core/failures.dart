// 🏗️ Clean Architecture - User Management Module
// 📁 Core Layer - Failures Definition

import 'package:equatable/equatable.dart';

/// Base class para errores del módulo de gestión de usuarios
abstract class UserManagementFailure extends Equatable {
  final String message;

  const UserManagementFailure({required this.message});

  @override
  List<Object> get props => [message];
}

/// Error de red/conectividad
class NetworkFailure extends UserManagementFailure {
  const NetworkFailure({super.message = 'Error de conexión de red'});
}

/// Error del servidor (5xx)
class ServerFailure extends UserManagementFailure {
  const ServerFailure({super.message = 'Error interno del servidor'});
}

/// Error de validación de datos
class ValidationFailure extends UserManagementFailure {
  const ValidationFailure({super.message = 'Datos de entrada inválidos'});
}

/// Error de autenticación
class AuthenticationFailure extends UserManagementFailure {
  const AuthenticationFailure({super.message = 'Error de autenticación'});
}

/// Error de autorización/permisos
class AuthorizationFailure extends UserManagementFailure {
  const AuthorizationFailure({super.message = 'No tienes permisos para esta operación'});
}

/// Usuario no encontrado
class UserNotFoundFailure extends UserManagementFailure {
  const UserNotFoundFailure({super.message = 'Usuario no encontrado'});
}

/// Email ya existe
class EmailAlreadyExistsFailure extends UserManagementFailure {
  const EmailAlreadyExistsFailure({super.message = 'El email ya está registrado'});
}

/// Error de contraseña inválida
class InvalidPasswordFailure extends UserManagementFailure {
  const InvalidPasswordFailure({super.message = 'Contraseña inválida'});
}

/// Error de rol inválido
class InvalidRoleFailure extends UserManagementFailure {
  const InvalidRoleFailure({super.message = 'Rol de usuario inválido'});
}

/// Error de validación con campos específicos
class FieldValidationFailure extends UserManagementFailure {
  final Map<String, String> fieldErrors;

  const FieldValidationFailure({
    required this.fieldErrors,
    super.message = 'Errores de validación en los campos',
  });

  @override
  List<Object> get props => [message, fieldErrors];
}

/// Error de email duplicado con información específica
class DuplicateEmailFailure extends UserManagementFailure {
  final String email;

  const DuplicateEmailFailure({
    required this.email,
    String? message,
  }) : super(message: message ?? 'El email $email ya está registrado');

  @override
  List<Object> get props => [message, email];
}

/// Error de contraseña con requisitos específicos
class PasswordRequirementsFailure extends UserManagementFailure {
  final List<String> requirements;
  final String providedPassword;

  const PasswordRequirementsFailure({
    required this.requirements,
    required this.providedPassword,
    String? message,
  }) : super(message: message ?? 'La contraseña no cumple con los requisitos');

  @override
  List<Object> get props => [message, requirements, providedPassword];
}

/// Error de cache local
class CacheFailure extends UserManagementFailure {
  const CacheFailure({super.message = 'Error en el almacenamiento local'});
}
