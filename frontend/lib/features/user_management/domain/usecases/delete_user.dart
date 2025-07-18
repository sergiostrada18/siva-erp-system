// 🏗️ Clean Architecture - User Management Module
// 📁 Domain Layer - Delete User UseCase

import 'package:dartz/dartz.dart';
import '../repositories/user_repository.dart';
import '../../core/failures.dart';
import '../../core/usecase.dart';

/// Parámetros para eliminar usuario
class DeleteUserParams {
  final String userId;

  const DeleteUserParams({required this.userId});
}

/// Caso de uso para eliminar un usuario
class DeleteUser implements UseCase<void, DeleteUserParams> {
  final UserRepository repository;

  const DeleteUser({required this.repository});

  @override
  Future<Either<UserManagementFailure, void>> call(DeleteUserParams params) async {
    // Validaciones del dominio
    if (params.userId.isEmpty) {
      return const Left(ValidationFailure(message: 'ID de usuario requerido'));
    }

    return await repository.deleteUser(params.userId);
  }
}
