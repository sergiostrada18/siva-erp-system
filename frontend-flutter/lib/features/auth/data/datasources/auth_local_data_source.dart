import 'package:injectable/injectable.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/user_model.dart';

/// Local data source for authentication
@injectable
class AuthLocalDataSource {
  const AuthLocalDataSource(this._localStorage);

  final LocalStorage _localStorage;

  /// Save user data to local storage
  Future<void> saveUserData(UserModel user, String accessToken, [String? refreshToken]) async {
    await Future.wait([
      _localStorage.saveAuthToken(accessToken),
      _localStorage.saveUserId(user.id),
      _localStorage.saveUserEmail(user.email),
      _localStorage.saveUserRole(user.role),
      if (refreshToken != null) _localStorage.saveRefreshToken(refreshToken),
    ]);
  }

  /// Get stored user data
  Future<UserModel?> getStoredUser() async {
    final userId = await _localStorage.getUserId();
    final email = await _localStorage.getUserEmail();
    final role = await _localStorage.getUserRole();

    if (userId == null || email == null || role == null) {
      return null;
    }

    // This is a simplified version - in a real app you might store more user data
    return UserModel(
      id: userId,
      email: email,
      fullName: '', // Would need to be stored separately
      role: role,
      isActive: true,
      createdAt: DateTime.now(), // Would need to be stored separately
    );
  }

  /// Get stored access token
  Future<String?> getAccessToken() async {
    return _localStorage.getAuthToken();
  }

  /// Get stored refresh token
  Future<String?> getRefreshToken() async {
    return _localStorage.getRefreshToken();
  }

  /// Check if user is logged in
  Future<bool> isLoggedIn() async {
    final token = await _localStorage.getAuthToken();
    return token != null;
  }

  /// Clear all auth data
  Future<void> clearAuthData() async {
    await _localStorage.clearAuthData();
  }
}