// 🏗️ Clean Architecture - User Management Module
// 📁 Domain Layer - Update User UseCase

import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';
import '../../core/failures.dart';
import '../../core/usecase.dart';

/// Caso de uso para actualizar un usuario
class UpdateUser implements UseCase<UserEntity, UpdateUserParams> {
  final UserRepository repository;

  const UpdateUser({required this.repository});

  @override
  Future<Either<UserManagementFailure, UserEntity>> call(UpdateUserParams params) async {
    // Validaciones del dominio
    if (params.id.isEmpty) {
      return const Left(ValidationFailure(message: 'ID de usuario requerido'));
    }

    if (params.fullName != null && (params.fullName!.isEmpty || params.fullName!.length < 2)) {
      return const Left(ValidationFailure(message: 'Nombre completo debe tener al menos 2 caracteres'));
    }

    return await repository.updateUser(params);
  }
}
