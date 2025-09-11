import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_api_service.dart';
import '../datasources/auth_local_data_source.dart';

/// Implementation of AuthRepository
@LazySingleton(as: AuthRepository)
class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(
    this._apiService,
    this._localDataSource,
  );

  final AuthApiService _apiService;
  final AuthLocalDataSource _localDataSource;

  @override
  Future<Either<Failure, AuthResult>> login({
    required String email,
    required String password,
  }) async {
    try {
      final result = await _apiService.login({
        'email': email,
        'password': password,
      });

      // Save to local storage
      await _localDataSource.saveUserData(
        result.user,
        result.accessToken,
        result.refreshToken,
      );

      return Right(result.toEntity());
    } on Exception catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      // Call API logout (if needed)
      await _apiService.logout();
      
      // Clear local storage
      await _localDataSource.clearAuthData();
      
      return const Right(null);
    } on Exception catch (e) {
      // Even if API call fails, clear local storage
      await _localDataSource.clearAuthData();
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      // First check if we have a cached user
      final cachedUser = await _localDataSource.getStoredUser();
      if (cachedUser != null) {
        return Right(cachedUser.toEntity());
      }

      // If no cached user but has token, fetch from API
      final isLoggedIn = await _localDataSource.isLoggedIn();
      if (isLoggedIn) {
        final user = await _apiService.getCurrentUser();
        return Right(user.toEntity());
      }

      return const Right(null);
    } on Exception catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    return _localDataSource.isLoggedIn();
  }

  @override
  Future<Either<Failure, AuthResult>> refreshToken() async {
    try {
      final refreshToken = await _localDataSource.getRefreshToken();
      if (refreshToken == null) {
        return const Left(AuthFailure(message: 'No refresh token available'));
      }

      final result = await _apiService.refreshToken({
        'refresh_token': refreshToken,
      });

      // Update local storage
      await _localDataSource.saveUserData(
        result.user,
        result.accessToken,
        result.refreshToken,
      );

      return Right(result.toEntity());
    } on Exception catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, void>> forgotPassword({
    required String email,
  }) async {
    try {
      await _apiService.forgotPassword({'email': email});
      return const Right(null);
    } on Exception catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    try {
      await _apiService.resetPassword({
        'token': token,
        'password': newPassword,
      });
      return const Right(null);
    } on Exception catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, void>> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    try {
      await _apiService.changePassword({
        'current_password': currentPassword,
        'new_password': newPassword,
      });
      return const Right(null);
    } on Exception catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, User>> updateProfile({
    required String userId,
    String? fullName,
    String? email,
  }) async {
    try {
      final data = <String, dynamic>{
        'user_id': userId,
      };
      
      if (fullName != null) data['full_name'] = fullName;
      if (email != null) data['email'] = email;

      final user = await _apiService.updateProfile(data);
      return Right(user.toEntity());
    } on Exception catch (e) {
      return Left(e.toFailure());
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount({
    required String password,
  }) async {
    try {
      await _apiService.deleteAccount({'password': password});
      await _localDataSource.clearAuthData();
      return const Right(null);
    } on Exception catch (e) {
      return Left(e.toFailure());
    }
  }
}