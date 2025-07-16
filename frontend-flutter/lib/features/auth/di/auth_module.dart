import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../core/network/network_client.dart';
import '../data/datasources/auth_api_service.dart';
import '../domain/usecases/get_current_user.dart';
import '../domain/usecases/login.dart';
import '../domain/usecases/logout.dart';
import '../domain/repositories/auth_repository.dart';

/// Authentication dependency injection module
@module
abstract class AuthModule {
  /// Provide AuthApiService
  @injectable
  AuthApiService authApiService(NetworkClient networkClient) {
    return AuthApiService(networkClient.dio);
  }

  /// Provide LoginUseCase
  @injectable
  LoginUseCase loginUseCase(AuthRepository repository) {
    return LoginUseCase(repository);
  }

  /// Provide LogoutUseCase
  @injectable
  LogoutUseCase logoutUseCase(AuthRepository repository) {
    return LogoutUseCase(repository);
  }

  /// Provide GetCurrentUserUseCase
  @injectable
  GetCurrentUserUseCase getCurrentUserUseCase(AuthRepository repository) {
    return GetCurrentUserUseCase(repository);
  }
}