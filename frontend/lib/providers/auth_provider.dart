import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../models/permissions.dart';
import './permission_provider.dart';
import '../utils/storage_util.dart';

class AuthProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();
  final PermissionProvider _permissionProvider = PermissionProvider();
  
  User? _user;
  String? _token;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  String? get token => _token;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null && _token != null;
  PermissionProvider get permissionProvider => _permissionProvider;

  // Initialize auth state from stored preferences
  Future<void> initializeAuth() async {
    try {
      final storedToken = await StorageUtil.getToken();
      final storedUserData = await StorageUtil.getUserData();
      
      if (storedToken != null && storedUserData != null) {
        _token = storedToken;
        _apiService.setToken(storedToken);
        _user = User(
          id: storedUserData['id'] ?? '1',
          email: storedUserData['email'] ?? 'admin@erp.com',
          fullName: storedUserData['fullName'] ?? 'Usuario',
          role: storedUserData['role'] ?? 'admin',
          isActive: storedUserData['isActive'] ?? true,
          createdAt: DateTime.parse(storedUserData['createdAt'] ?? DateTime.now().toIso8601String()),
        );
        _permissionProvider.setUserRoleFromString(_user!.role);
        notifyListeners();
      } else {
        // Auto-login for development
        if (kDebugMode) {
          print('No stored token found, attempting auto-login...');
          await login('admin@erp.com', 'admin123');
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing auth: $e');
      }
    }
  }

  Future<bool> login(String email, String password) async {
    _setLoading(true);
    _setError(null);

    try {
      final response = await _apiService.login(email, password);
      _token = response['access_token'];
      _apiService.setToken(_token!);
      
      // Store token using StorageUtil
      await StorageUtil.saveToken(_token!);
      
      // Create user data
      final userData = {
        'id': '1',
        'email': email,
        'fullName': 'Usuario Administrador',
        'role': 'admin',
        'isActive': true,
        'createdAt': DateTime.now().toIso8601String(),
      };
      
      // Store user data using StorageUtil
      await StorageUtil.saveUserData(userData);
      
      _user = User(
        id: userData['id'] as String,
        email: userData['email'] as String,
        fullName: userData['fullName'] as String,
        role: userData['role'] as String,
        isActive: userData['isActive'] as bool,
        createdAt: DateTime.parse(userData['createdAt'] as String),
      );
      
      _permissionProvider.setUserRoleFromString(_user!.role);
      
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  Future<bool> register(String email, String password, String fullName) async {
    _setLoading(true);
    _setError(null);

    try {
      await _apiService.register(email, password, fullName);
      _setLoading(false);
      notifyListeners();
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    try {
      // Clear stored data using StorageUtil
      await StorageUtil.removeToken();
      await StorageUtil.removeUserData();
      
      // Clear local state
      _user = null;
      _token = null;
      _permissionProvider.setUserRole(UserRole.viewer);
      _apiService.clearToken();
      notifyListeners();
    } catch (e) {
      if (kDebugMode) {
        print('Error during logout: $e');
      }
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
  }

  void _setError(String? error) {
    _error = error;
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
