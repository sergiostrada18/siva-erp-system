import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import '../models/user_model.dart';

part 'auth_api_service.g.dart';

/// Authentication API service
@RestApi()
abstract class AuthApiService {
  factory AuthApiService(Dio dio) = _AuthApiService;

  /// Login endpoint
  @POST('/auth/login')
  Future<AuthResultModel> login(@Body() Map<String, dynamic> loginData);

  /// Logout endpoint
  @POST('/auth/logout')
  Future<void> logout();

  /// Get current user
  @GET('/auth/me')
  Future<UserModel> getCurrentUser();

  /// Refresh token
  @POST('/auth/refresh')
  Future<AuthResultModel> refreshToken(@Body() Map<String, dynamic> refreshData);

  /// Forgot password
  @POST('/auth/forgot-password')
  Future<void> forgotPassword(@Body() Map<String, dynamic> emailData);

  /// Reset password
  @POST('/auth/reset-password')
  Future<void> resetPassword(@Body() Map<String, dynamic> resetData);

  /// Change password
  @PUT('/auth/change-password')
  Future<void> changePassword(@Body() Map<String, dynamic> passwordData);

  /// Update profile
  @PUT('/auth/profile')
  Future<UserModel> updateProfile(@Body() Map<String, dynamic> profileData);

  /// Delete account
  @DELETE('/auth/account')
  Future<void> deleteAccount(@Body() Map<String, dynamic> passwordData);
}