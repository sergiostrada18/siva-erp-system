// 🏗️ Clean Architecture - User Management Module
// 📁 Domain Layer - Change Password UseCase

import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';
import '../../core/failures.dart';
import '../../core/usecase.dart';

/// Caso de uso para cambiar contraseña de usuario
class ChangeUserPassword implements UseCase<void, ChangePasswordParams> {
  final UserRepository repository;

  const ChangeUserPassword({required this.repository});

  @override
  Future<Either<UserManagementFailure, void>> call(ChangePasswordParams params) async {
    // Validaciones del dominio
    if (params.userId.isEmpty) {
      return const Left(ValidationFailure(message: 'ID de usuario requerido'));
    }

    if (params.newPassword.isEmpty || params.newPassword.length < 8) {
      return const Left(ValidationFailure(message: 'La contraseña debe tener al menos 8 caracteres'));
    }

    if (!_isValidPassword(params.newPassword)) {
      return const Left(ValidationFailure(
        message: 'La contraseña debe contener al menos una mayúscula, una minúscula, un número y un carácter especial'
      ));
    }

    return await repository.changePassword(params);
  }

  bool _isValidPassword(String password) {
    // Al menos 8 caracteres, una mayúscula, una minúscula, un número y un carácter especial
    return RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$').hasMatch(password);
  }
}
