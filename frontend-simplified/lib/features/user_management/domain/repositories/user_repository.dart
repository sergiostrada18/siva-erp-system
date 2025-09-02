// 🏗️ Clean Architecture - User Management Module
// 📁 Domain Layer - User Repository Interface

import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';
import '../../core/failures.dart';

/// Interfaz del repositorio de usuarios
/// Define los contratos que debe implementar la capa de datos
abstract class UserRepository {
  /// Obtiene todos los usuarios del sistema
  Future<Either<UserManagementFailure, List<UserEntity>>> getAllUsers();

  /// Obtiene un usuario por su ID
  Future<Either<UserManagementFailure, UserEntity>> getUserById(String id);

  /// Obtiene un usuario por su email
  Future<Either<UserManagementFailure, UserEntity>> getUserByEmail(String email);

  /// Crea un nuevo usuario
  Future<Either<UserManagementFailure, UserEntity>> createUser(CreateUserParams params);

  /// Actualiza un usuario existente
  Future<Either<UserManagementFailure, UserEntity>> updateUser(UpdateUserParams params);

  /// Elimina un usuario (soft delete)
  Future<Either<UserManagementFailure, void>> deleteUser(String id);

  /// Cambia la contraseña de un usuario
  Future<Either<UserManagementFailure, void>> changePassword(ChangePasswordParams params);

  /// Restablece la contraseña de un usuario
  Future<Either<UserManagementFailure, void>> resetPassword(String userId);

  /// Obtiene usuarios por rol
  Future<Either<UserManagementFailure, List<UserEntity>>> getUsersByRole(UserRole role);

  /// Obtiene usuarios por estado
  Future<Either<UserManagementFailure, List<UserEntity>>> getUsersByStatus(UserStatus status);

  /// Busca usuarios por criterios
  Future<Either<UserManagementFailure, List<UserEntity>>> searchUsers({
    String? query,
    UserRole? role,
    UserStatus? status,
    String? department,
  });

  /// Activa/desactiva un usuario
  Future<Either<UserManagementFailure, UserEntity>> toggleUserStatus(String id);

  /// Asigna permisos a un usuario
  Future<Either<UserManagementFailure, UserEntity>> assignPermissions(
    String userId,
    List<String> permissions,
  );

  /// Obtiene estadísticas de usuarios
  Future<Either<UserManagementFailure, Map<String, dynamic>>> getUserStats();
}
