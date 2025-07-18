// 🏗️ Clean Architecture - User Management Module
// 📁 Domain Layer - Search Users UseCase

import 'package:dartz/dartz.dart';
import '../entities/user_entity.dart';
import '../repositories/user_repository.dart';
import '../../core/failures.dart';
import '../../core/usecase.dart';

/// Parámetros para búsqueda de usuarios
class SearchUsersParams {
  final String? query;
  final UserRole? role;
  final UserStatus? status;
  final String? department;

  const SearchUsersParams({
    this.query,
    this.role,
    this.status,
    this.department,
  });
}

/// Caso de uso para buscar usuarios
class SearchUsers implements UseCase<List<UserEntity>, SearchUsersParams> {
  final UserRepository repository;

  const SearchUsers({required this.repository});

  @override
  Future<Either<UserManagementFailure, List<UserEntity>>> call(SearchUsersParams params) async {
    return await repository.searchUsers(
      query: params.query,
      role: params.role,
      status: params.status,
      department: params.department,
    );
  }
}
