// 🏗️ Clean Architecture - User Management Module
// 📁 Domain Layer - Get All Users UseCase

import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';
import '../../core/failures.dart';
import '../../core/usecase.dart';

/// Caso de uso para obtener todos los usuarios
class GetAllUsers implements UseCase<List<UserEntity>, NoParams> {
  final UserRepository repository;

  const GetAllUsers({required this.repository});

  @override
  Future<Either<UserManagementFailure, List<UserEntity>>> call(NoParams params) async {
    return await repository.getAllUsers();
  }
}
