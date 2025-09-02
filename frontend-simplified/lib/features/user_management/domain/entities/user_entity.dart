// 🏗️ Clean Architecture - User Management Module
// 📁 Domain Layer - User Entity

import 'package:equatable/equatable.dart';

/// Enumeración de roles de usuario
enum UserRole {
  admin('admin', 'Administrador'),
  manager('manager', 'Gerente'),
  employee('employee', 'Empleado'),
  viewer('viewer', 'Visualizador'),
  itManager('it_manager', 'Gerente IT'),
  itTechnician('it_technician', 'Técnico IT');

  const UserRole(this.value, this.displayName);
  
  final String value;
  final String displayName;

  static UserRole fromString(String value) {
    return UserRole.values.firstWhere(
      (role) => role.value == value,
      orElse: () => UserRole.employee,
    );
  }
}

/// Enumeración de estados de usuario
enum UserStatus {
  active('active', 'Activo'),
  inactive('inactive', 'Inactivo'),
  suspended('suspended', 'Suspendido'),
  pending('pending', 'Pendiente');

  const UserStatus(this.value, this.displayName);
  
  final String value;
  final String displayName;

  static UserStatus fromString(String value) {
    return UserStatus.values.firstWhere(
      (status) => status.value == value,
      orElse: () => UserStatus.pending,
    );
  }
}

/// Entidad principal de Usuario del dominio
class UserEntity extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final UserStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastLogin;
  final List<String> permissions;
  final String? department;
  final String? phoneNumber;
  final String? profileImageUrl;
  final bool mustChangePassword;
  final DateTime? passwordLastChanged;

  const UserEntity({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.lastLogin,
    this.permissions = const [],
    this.department,
    this.phoneNumber,
    this.profileImageUrl,
    this.mustChangePassword = false,
    this.passwordLastChanged,
  });

  /// Verifica si el usuario es administrador
  bool get isAdmin => role == UserRole.admin;

  /// Verifica si el usuario está activo
  bool get isActive => status == UserStatus.active;

  /// Verifica si el usuario puede gestionar otros usuarios
  bool get canManageUsers => role == UserRole.admin || role == UserRole.manager;

  /// Verifica si el usuario tiene un permiso específico
  bool hasPermission(String permission) {
    return isAdmin || permissions.contains(permission);
  }

  /// Crea una copia del usuario con campos actualizados
  UserEntity copyWith({
    String? id,
    String? email,
    String? fullName,
    UserRole? role,
    UserStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? lastLogin,
    List<String>? permissions,
    String? department,
    String? phoneNumber,
    String? profileImageUrl,
    bool? mustChangePassword,
    DateTime? passwordLastChanged,
  }) {
    return UserEntity(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      role: role ?? this.role,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      lastLogin: lastLogin ?? this.lastLogin,
      permissions: permissions ?? this.permissions,
      department: department ?? this.department,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
      passwordLastChanged: passwordLastChanged ?? this.passwordLastChanged,
    );
  }

  @override
  List<Object?> get props => [
        id,
        email,
        fullName,
        role,
        status,
        createdAt,
        updatedAt,
        lastLogin,
        permissions,
        department,
        phoneNumber,
        profileImageUrl,
        mustChangePassword,
        passwordLastChanged,
      ];

  @override
  String toString() {
    return 'UserEntity(id: $id, email: $email, fullName: $fullName, role: ${role.displayName})';
  }
}

/// Datos para crear un nuevo usuario
class CreateUserParams extends Equatable {
  final String email;
  final String fullName;
  final String password;
  final UserRole role;
  final String? department;
  final String? phoneNumber;
  final List<String> permissions;

  const CreateUserParams({
    required this.email,
    required this.fullName,
    required this.password,
    required this.role,
    this.department,
    this.phoneNumber,
    this.permissions = const [],
  });

  @override
  List<Object?> get props => [
        email,
        fullName,
        password,
        role,
        department,
        phoneNumber,
        permissions,
      ];
}

/// Datos para actualizar un usuario
class UpdateUserParams extends Equatable {
  final String id;
  final String? fullName;
  final UserRole? role;
  final UserStatus? status;
  final String? department;
  final String? phoneNumber;
  final List<String>? permissions;

  const UpdateUserParams({
    required this.id,
    this.fullName,
    this.role,
    this.status,
    this.department,
    this.phoneNumber,
    this.permissions,
  });

  @override
  List<Object?> get props => [
        id,
        fullName,
        role,
        status,
        department,
        phoneNumber,
        permissions,
      ];
}

/// Datos para cambiar contraseña
class ChangePasswordParams extends Equatable {
  final String userId;
  final String newPassword;
  final bool forceChange;

  const ChangePasswordParams({
    required this.userId,
    required this.newPassword,
    this.forceChange = false,
  });

  @override
  List<Object?> get props => [userId, newPassword, forceChange];
}
