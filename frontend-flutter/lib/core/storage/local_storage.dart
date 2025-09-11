import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Local storage service using SharedPreferences
class LocalStorage {
  late final SharedPreferences _prefs;

  LocalStorage(this._prefs);

  /// Initialize storage
  static Future<LocalStorage> init() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorage(prefs);
  }

  // Auth-related methods
  Future<void> saveAuthToken(String token) async {
    await _prefs.setString(StorageKeys.authToken, token);
  }

  Future<String?> getAuthToken() async {
    return _prefs.getString(StorageKeys.authToken);
  }

  Future<void> saveRefreshToken(String token) async {
    await _prefs.setString(StorageKeys.refreshToken, token);
  }

  Future<String?> getRefreshToken() async {
    return _prefs.getString(StorageKeys.refreshToken);
  }

  Future<void> saveUserId(String userId) async {
    await _prefs.setString(StorageKeys.userId, userId);
  }

  Future<String?> getUserId() async {
    return _prefs.getString(StorageKeys.userId);
  }

  Future<void> saveUserEmail(String email) async {
    await _prefs.setString(StorageKeys.userEmail, email);
  }

  Future<String?> getUserEmail() async {
    return _prefs.getString(StorageKeys.userEmail);
  }

  Future<void> saveUserRole(String role) async {
    await _prefs.setString(StorageKeys.userRole, role);
  }

  Future<String?> getUserRole() async {
    return _prefs.getString(StorageKeys.userRole);
  }

  Future<void> clearAuthData() async {
    await Future.wait([
      _prefs.remove(StorageKeys.authToken),
      _prefs.remove(StorageKeys.refreshToken),
      _prefs.remove(StorageKeys.userId),
      _prefs.remove(StorageKeys.userEmail),
      _prefs.remove(StorageKeys.userRole),
    ]);
  }

  // App settings
  Future<void> saveLanguage(String language) async {
    await _prefs.setString(StorageKeys.language, language);
  }

  Future<String?> getLanguage() async {
    return _prefs.getString(StorageKeys.language);
  }

  Future<void> saveTheme(String theme) async {
    await _prefs.setString(StorageKeys.theme, theme);
  }

  Future<String?> getTheme() async {
    return _prefs.getString(StorageKeys.theme);
  }

  Future<void> setFirstLaunch(bool isFirst) async {
    await _prefs.setBool(StorageKeys.isFirstLaunch, isFirst);
  }

  Future<bool> isFirstLaunch() async {
    return _prefs.getBool(StorageKeys.isFirstLaunch) ?? true;
  }

  // Generic methods
  Future<void> setString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }

  Future<void> setInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  int? getInt(String key) {
    return _prefs.getInt(key);
  }

  Future<void> setBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  bool? getBool(String key) {
    return _prefs.getBool(key);
  }

  Future<void> setDouble(String key, double value) async {
    await _prefs.setDouble(key, value);
  }

  double? getDouble(String key) {
    return _prefs.getDouble(key);
  }

  Future<void> setStringList(String key, List<String> value) async {
    await _prefs.setStringList(key, value);
  }

  List<String>? getStringList(String key) {
    return _prefs.getStringList(key);
  }

  Future<void> remove(String key) async {
    await _prefs.remove(key);
  }

  Future<void> clear() async {
    await _prefs.clear();
  }

  bool containsKey(String key) {
    return _prefs.containsKey(key);
  }

  Set<String> getKeys() {
    return _prefs.getKeys();
  }
}