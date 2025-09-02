import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../error/exceptions.dart';

/// Abstracción para el almacenamiento local
/// Maneja el guardado y recuperación de datos de manera persistente
abstract class LocalStorage {
  // String operations
  Future<void> setString(String key, String value);
  Future<String?> getString(String key);
  
  // Int operations  
  Future<void> setInt(String key, int value);
  Future<int?> getInt(String key);
  
  // Bool operations
  Future<void> setBool(String key, bool value);
  Future<bool?> getBool(String key);
  
  // JSON operations
  Future<void> setJson(String key, Map<String, dynamic> value);
  Future<Map<String, dynamic>?> getJson(String key);
  
  // List operations
  Future<void> setStringList(String key, List<String> value);
  Future<List<String>?> getStringList(String key);
  
  // Remove operations
  Future<void> remove(String key);
  Future<void> clear();
  
  // Utility operations
  Future<bool> containsKey(String key);
  Future<Set<String>> getKeys();
  Future<bool> isHealthy();
}

/// Implementación concreta usando SharedPreferences
class LocalStorageImpl implements LocalStorage {
  final SharedPreferences _prefs;

  LocalStorageImpl(this._prefs);

  // ============================================================================
  // String operations
  // ============================================================================

  @override
  Future<void> setString(String key, String value) async {
    try {
      final success = await _prefs.setString(key, value);
      if (!success) {
        throw CacheException(message: 'Failed to save string to local storage: $key');
      }
    } catch (e) {
      throw CacheException(message: 'Error saving string to local storage: $e');
    }
  }

  @override
  Future<String?> getString(String key) async {
    try {
      return _prefs.getString(key);
    } catch (e) {
      throw CacheException(message: 'Error reading string from local storage: $e');
    }
  }

  // ============================================================================
  // Int operations
  // ============================================================================

  @override
  Future<void> setInt(String key, int value) async {
    try {
      final success = await _prefs.setInt(key, value);
      if (!success) {
        throw CacheException(message: 'Failed to save int to local storage: $key');
      }
    } catch (e) {
      throw CacheException(message: 'Error saving int to local storage: $e');
    }
  }

  @override
  Future<int?> getInt(String key) async {
    try {
      return _prefs.getInt(key);
    } catch (e) {
      throw CacheException(message: 'Error reading int from local storage: $e');
    }
  }

  // ============================================================================
  // Bool operations
  // ============================================================================

  @override
  Future<void> setBool(String key, bool value) async {
    try {
      final success = await _prefs.setBool(key, value);
      if (!success) {
        throw CacheException(message: 'Failed to save bool to local storage: $key');
      }
    } catch (e) {
      throw CacheException(message: 'Error saving bool to local storage: $e');
    }
  }

  @override
  Future<bool?> getBool(String key) async {
    try {
      return _prefs.getBool(key);
    } catch (e) {
      throw CacheException(message: 'Error reading bool from local storage: $e');
    }
  }

  // ============================================================================
  // JSON operations
  // ============================================================================

  @override
  Future<void> setJson(String key, Map<String, dynamic> value) async {
    try {
      final jsonString = json.encode(value);
      final success = await _prefs.setString(key, jsonString);
      if (!success) {
        throw CacheException(message: 'Failed to save JSON to local storage: $key');
      }
    } catch (e) {
      throw CacheException(message: 'Error saving JSON to local storage: $e');
    }
  }

  @override
  Future<Map<String, dynamic>?> getJson(String key) async {
    try {
      final jsonString = _prefs.getString(key);
      if (jsonString == null) return null;
      
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      throw CacheException(message: 'Error reading JSON from local storage: $e');
    }
  }

  // ============================================================================
  // List operations
  // ============================================================================

  @override
  Future<void> setStringList(String key, List<String> value) async {
    try {
      final success = await _prefs.setStringList(key, value);
      if (!success) {
        throw CacheException(message: 'Failed to save string list to local storage: $key');
      }
    } catch (e) {
      throw CacheException(message: 'Error saving string list to local storage: $e');
    }
  }

  @override
  Future<List<String>?> getStringList(String key) async {
    try {
      return _prefs.getStringList(key);
    } catch (e) {
      throw CacheException(message: 'Error reading string list from local storage: $e');
    }
  }

  // ============================================================================
  // Remove operations
  // ============================================================================

  @override
  Future<void> remove(String key) async {
    try {
      final success = await _prefs.remove(key);
      if (!success) {
        throw CacheException(message: 'Failed to remove key from local storage: $key');
      }
    } catch (e) {
      throw CacheException(message: 'Error removing key from local storage: $e');
    }
  }

  @override
  Future<void> clear() async {
    try {
      final success = await _prefs.clear();
      if (!success) {
        throw CacheException(message: 'Failed to clear local storage');
      }
    } catch (e) {
      throw CacheException(message: 'Error clearing local storage: $e');
    }
  }

  // ============================================================================
  // Utility operations
  // ============================================================================

  @override
  Future<bool> containsKey(String key) async {
    try {
      return _prefs.containsKey(key);
    } catch (e) {
      throw CacheException(message: 'Error checking key in local storage: $e');
    }
  }

  @override
  Future<Set<String>> getKeys() async {
    try {
      return _prefs.getKeys();
    } catch (e) {
      throw CacheException(message: 'Error getting keys from local storage: $e');
    }
  }

  @override
  Future<bool> isHealthy() async {
    try {
      // Test write and read operation
      const testKey = '_health_check_test_key';
      const testValue = 'health_check_test_value';
      
      await setString(testKey, testValue);
      final retrievedValue = await getString(testKey);
      await remove(testKey);
      
      return retrievedValue == testValue;
    } catch (e) {
      return false;
    }
  }
}

/// Extensiones de conveniencia para LocalStorage
extension LocalStorageExtensions on LocalStorage {
  // ============================================================================
  // Authentication helpers
  // ============================================================================

  Future<void> saveAuthToken(String token) async {
    await setString('auth_token', token);
  }

  Future<String?> getAuthToken() async {
    return await getString('auth_token');
  }

  Future<void> clearAuthToken() async {
    await remove('auth_token');
  }

  Future<void> saveRefreshToken(String token) async {
    await setString('refresh_token', token);
  }

  Future<String?> getRefreshToken() async {
    return await getString('refresh_token');
  }

  Future<void> clearRefreshToken() async {
    await remove('refresh_token');
  }

  Future<bool> isAuthenticated() async {
    final token = await getAuthToken();
    return token != null && token.isNotEmpty;
  }

  // ============================================================================
  // User preferences helpers
  // ============================================================================

  Future<void> saveUserPreferences(Map<String, dynamic> preferences) async {
    await setJson('user_preferences', preferences);
  }

  Future<Map<String, dynamic>?> getUserPreferences() async {
    return await getJson('user_preferences');
  }

  Future<void> clearUserPreferences() async {
    await remove('user_preferences');
  }

  // ============================================================================
  // App settings helpers
  // ============================================================================

  Future<void> setThemeMode(String mode) async {
    await setString('theme_mode', mode);
  }

  Future<String> getThemeMode() async {
    return await getString('theme_mode') ?? 'system';
  }

  Future<void> setLanguage(String language) async {
    await setString('language', language);
  }

  Future<String> getLanguage() async {
    return await getString('language') ?? 'es';
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await setBool('notifications_enabled', enabled);
  }

  Future<bool> getNotificationsEnabled() async {
    return await getBool('notifications_enabled') ?? true;
  }

  // ============================================================================
  // Cache management helpers
  // ============================================================================

  Future<void> saveTasksCache(List<Map<String, dynamic>> tasks) async {
    await setJson('tasks_cache', {
      'data': tasks,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Map<String, dynamic>>?> getTasksCache({Duration? maxAge}) async {
    final cacheData = await getJson('tasks_cache');
    if (cacheData == null) return null;

    if (maxAge != null) {
      final timestamp = cacheData['timestamp'] as int?;
      if (timestamp != null) {
        final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
        if (DateTime.now().difference(cacheTime) > maxAge) {
          return null; // Cache expired
        }
      }
    }

    return (cacheData['data'] as List?)?.cast<Map<String, dynamic>>();
  }

  Future<void> clearTasksCache() async {
    await remove('tasks_cache');
  }

  Future<void> saveIncidentsCache(List<Map<String, dynamic>> incidents) async {
    await setJson('incidents_cache', {
      'data': incidents,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<Map<String, dynamic>>?> getIncidentsCache({Duration? maxAge}) async {
    final cacheData = await getJson('incidents_cache');
    if (cacheData == null) return null;

    if (maxAge != null) {
      final timestamp = cacheData['timestamp'] as int?;
      if (timestamp != null) {
        final cacheTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
        if (DateTime.now().difference(cacheTime) > maxAge) {
          return null;
        }
      }
    }

    return (cacheData['data'] as List?)?.cast<Map<String, dynamic>>();
  }

  Future<void> clearIncidentsCache() async {
    await remove('incidents_cache');
  }

  // ============================================================================
  // Offline support helpers
  // ============================================================================

  Future<void> savePendingSync(String operation, Map<String, dynamic> data) async {
    final pendingOps = await getStringList('pending_sync') ?? [];
    final operationData = json.encode({
      'operation': operation,
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
    
    pendingOps.add(operationData);
    await setStringList('pending_sync', pendingOps);
  }

  Future<List<Map<String, dynamic>>> getPendingSync() async {
    final pendingOps = await getStringList('pending_sync') ?? [];
    return pendingOps.map((op) {
      return json.decode(op) as Map<String, dynamic>;
    }).toList();
  }

  Future<void> clearPendingSync() async {
    await remove('pending_sync');
  }

  Future<void> removePendingSyncOperation(int index) async {
    final pendingOps = await getStringList('pending_sync') ?? [];
    if (index >= 0 && index < pendingOps.length) {
      pendingOps.removeAt(index);
      await setStringList('pending_sync', pendingOps);
    }
  }

  // ============================================================================
  // Analytics and tracking helpers
  // ============================================================================

  Future<void> incrementCounter(String key) async {
    final currentValue = await getInt(key) ?? 0;
    await setInt(key, currentValue + 1);
  }

  Future<void> recordLastAction(String action) async {
    await setJson('last_action', {
      'action': action,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<Map<String, dynamic>?> getLastAction() async {
    return await getJson('last_action');
  }

  Future<void> saveAppUsageStats(Map<String, dynamic> stats) async {
    await setJson('app_usage_stats', stats);
  }

  Future<Map<String, dynamic>?> getAppUsageStats() async {
    return await getJson('app_usage_stats');
  }
}
