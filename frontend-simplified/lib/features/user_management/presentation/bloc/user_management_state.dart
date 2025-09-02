// 🏗️ Clean Architecture - User Management Module
// 📁 Presentation Layer - User Management States

import 'package:equatable/equatable.dart';
import '../../domain/entities/user_entity.dart';
import '../../core/failures.dart';

/// Estados base para el módulo de gestión de usuarios
abstract class UserManagementState extends Equatable {
  const UserManagementState();

  @override
  List<Object?> get props => [];
}

/// Estado inicial
class UserManagementInitial extends UserManagementState {
  const UserManagementInitial();
}

/// Estado de carga
class UserManagementLoading extends UserManagementState {
  const UserManagementLoading();
}

/// Estado con lista de usuarios cargada
class UsersLoaded extends UserManagementState {
  final List<UserEntity> users;
  final Map<String, dynamic>? stats;

  const UsersLoaded({
    required this.users,
    this.stats,
  });

  @override
  List<Object?> get props => [users, stats];
}

/// Estado con un usuario específico cargado
class UserLoaded extends UserManagementState {
  final UserEntity user;

  const UserLoaded({required this.user});

  @override
  List<Object?> get props => [user];
}

/// Estado de éxito en operación
class UserOperationSuccess extends UserManagementState {
  final String message;
  final UserEntity? user;

  const UserOperationSuccess({
    required this.message,
    this.user,
  });

  @override
  List<Object?> get props => [message, user];
}

/// Estado de error
class UserManagementError extends UserManagementState {
  final UserManagementFailure failure;
  final String message;

  const UserManagementError({
    required this.failure,
    required this.message,
  });

  @override
  List<Object?> get props => [failure, message];
}

/// Estado de error de validación con campos específicos
class UserManagementValidationError extends UserManagementState {
  final Map<String, String> fieldErrors;
  final String message;

  const UserManagementValidationError({
    required this.fieldErrors,
    required this.message,
  });

  @override
  List<Object?> get props => [fieldErrors, message];
}

/// Estado de error recuperable (no cierra formularios)
class UserManagementRecoverableError extends UserManagementState {
  final String message;
  final UserManagementFailure failure;
  final Map<String, dynamic>? context; // Datos del formulario para preservar

  const UserManagementRecoverableError({
    required this.message,
    required this.failure,
    this.context,
  });

  @override
  List<Object?> get props => [message, failure, context];
}

/// Estado de búsqueda
class UserSearchResults extends UserManagementState {
  final List<UserEntity> results;
  final String query;

  const UserSearchResults({
    required this.results,
    required this.query,
  });

  @override
  List<Object?> get props => [results, query];
}

/// Estado de filtrado por rol
class UsersByRoleLoaded extends UserManagementState {
  final List<UserEntity> users;
  final UserRole role;

  const UsersByRoleLoaded({
    required this.users,
    required this.role,
  });

  @override
  List<Object?> get props => [users, role];
}

/// Estado de filtrado por estado
class UsersByStatusLoaded extends UserManagementState {
  final List<UserEntity> users;
  final UserStatus status;

  const UsersByStatusLoaded({
    required this.users,
    required this.status,
  });

  @override
  List<Object?> get props => [users, status];
}
