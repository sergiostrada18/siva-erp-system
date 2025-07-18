import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../models/permissions.dart';
import './permission_provider.dart';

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
      final prefs = await SharedPreferences.getInstance();
      final storedToken = prefs.getString('auth_token');
      final storedEmail = prefs.getString('user_email');
      
      if (storedToken != null && storedEmail != null) {
        _token = storedToken;
        _apiService.setToken(storedToken);
        _user = User(
          id: '1',
          email: storedEmail,
          fullName: prefs.getString('user_name') ?? 'Usuario',
          role: prefs.getString('user_role') ?? 'admin', // Cambiar a admin por defecto
          isActive: true,
          createdAt: DateTime.now(),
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
      
      // Store token and user info
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', _token!);
      await prefs.setString('user_email', email);
      await prefs.setString('user_name', 'Usuario');
      await prefs.setString('user_role', 'admin');
      
      _user = User(
        id: '1',
        email: email,
        fullName: 'Usuario',
        role: 'admin', // Asignar rol de admin
        isActive: true,
        createdAt: DateTime.now(),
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
      // Clear stored preferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('user_email');
      await prefs.remove('user_name');
      await prefs.remove('user_role');
      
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
