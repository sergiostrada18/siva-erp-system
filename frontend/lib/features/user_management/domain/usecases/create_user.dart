// 🏗️ Clean Architecture - User Management Module
// 📁 Domain Layer - Create User UseCase

import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';
import '../../core/failures.dart';
import '../../core/usecase.dart';

/// Caso de uso para crear un nuevo usuario
class CreateUser implements UseCase<UserEntity, CreateUserParams> {
  final UserRepository repository;

  const CreateUser({required this.repository});

  @override
  Future<Either<UserManagementFailure, UserEntity>> call(CreateUserParams params) async {
    // Validaciones del dominio
    if (params.email.isEmpty || !_isValidEmail(params.email)) {
      return const Left(ValidationFailure(message: 'Email inválido'));
    }

    if (params.fullName.isEmpty || params.fullName.length < 2) {
      return const Left(ValidationFailure(message: 'Nombre completo debe tener al menos 2 caracteres'));
    }

    if (params.password.isEmpty || params.password.length < 8) {
      return const Left(ValidationFailure(message: 'La contraseña debe tener al menos 8 caracteres'));
    }

    if (!_isValidPassword(params.password)) {
      return const Left(ValidationFailure(
        message: 'La contraseña debe contener al menos una mayúscula, una minúscula, un número y un carácter especial'
      ));
    }

    return await repository.createUser(params);
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(email);
  }

  bool _isValidPassword(String password) {
    // Al menos 8 caracteres, una mayúscula, una minúscula, un número y un carácter especial
    return RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$').hasMatch(password);
  }
}
