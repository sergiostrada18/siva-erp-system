import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing offline capabilities and connectivity
class OfflineService {
  static const String _offlineDataKey = 'offline_data';
  static const String _pendingActionsKey = 'pending_actions';
  static const String _lastSyncKey = 'last_sync';
  
  static OfflineService? _instance;
  static OfflineService get instance => _instance ??= OfflineService._internal();
  
  OfflineService._internal();
  
  final Connectivity _connectivity = Connectivity();
  final ValueNotifier<bool> _isOnline = ValueNotifier(true);
  final ValueNotifier<DateTime?> _lastSync = ValueNotifier(null);
  final ValueNotifier<bool> _isSyncing = ValueNotifier(false);
  final ValueNotifier<int> _pendingActionsCount = ValueNotifier(0);
  
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  
  /// Current connectivity status
  ValueNotifier<bool> get isOnlineNotifier => _isOnline;
  bool get isOnline => _isOnline.value;
  bool get isOffline => !_isOnline.value;
  
  /// Last sync time notifier
  ValueNotifier<DateTime?> get lastSyncNotifier => _lastSync;
  DateTime? get lastSync => _lastSync.value;
  
  /// Sync status notifier
  ValueNotifier<bool> get isSyncingNotifier => _isSyncing;
  bool get isSyncing => _isSyncing.value;
  
  /// Pending actions count notifier
  ValueNotifier<int> get pendingActionsCountNotifier => _pendingActionsCount;
  int get pendingActionsCount => _pendingActionsCount.value;
  
  /// Initialize the offline service
  Future<void> initialize() async {
    await _loadLastSync();
    await _loadPendingActionsCount();
    await _checkConnectivity();
    _startConnectivityMonitoring();
  }
  
  /// Start monitoring connectivity changes
  void _startConnectivityMonitoring() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (List<ConnectivityResult> results) {
        _updateConnectivityStatus(results.isNotEmpty ? results.first : ConnectivityResult.none);
      },
    );
  }
  
  /// Check current connectivity status
  Future<void> _checkConnectivity() async {
    final results = await _connectivity.checkConnectivity();
    final result = results.isNotEmpty ? results.first : ConnectivityResult.none;
    _updateConnectivityStatus(result);
  }
  
  /// Update connectivity status based on result
  void _updateConnectivityStatus(ConnectivityResult result) {
    final wasOnline = _isOnline.value;
    final isNowOnline = result != ConnectivityResult.none;
    
    _isOnline.value = isNowOnline;
    
    // If we just came back online, trigger sync
    if (!wasOnline && isNowOnline) {
      _autoSync();
    }
  }
  
  /// Auto sync when coming back online
  Future<void> _autoSync() async {
    if (_pendingActionsCount.value > 0) {
      await syncPendingActions();
    }
  }
  
  /// Store data offline
  Future<void> storeOfflineData(String key, Map<String, dynamic> data) async {
    final prefs = await SharedPreferences.getInstance();
    final existingData = prefs.getString(_offlineDataKey);
    
    Map<String, dynamic> offlineData = {};
    if (existingData != null) {
      offlineData = json.decode(existingData);
    }
    
    offlineData[key] = {
      'data': data,
      'timestamp': DateTime.now().millisecondsSinceEpoch,
    };
    
    await prefs.setString(_offlineDataKey, json.encode(offlineData));
  }
  
  /// Retrieve data from offline storage
  Future<Map<String, dynamic>?> getOfflineData(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final existingData = prefs.getString(_offlineDataKey);
    
    if (existingData == null) return null;
    
    final offlineData = json.decode(existingData) as Map<String, dynamic>;
    final itemData = offlineData[key];
    
    if (itemData == null) return null;
    
    return itemData['data'] as Map<String, dynamic>;
  }
  
  /// Get all offline data for a prefix
  Future<Map<String, dynamic>> getAllOfflineData(String prefix) async {
    final prefs = await SharedPreferences.getInstance();
    final existingData = prefs.getString(_offlineDataKey);
    
    if (existingData == null) return {};
    
    final offlineData = json.decode(existingData) as Map<String, dynamic>;
    final filteredData = <String, dynamic>{};
    
    for (final entry in offlineData.entries) {
      if (entry.key.startsWith(prefix)) {
        filteredData[entry.key] = entry.value['data'];
      }
    }
    
    return filteredData;
  }
  
  /// Store a pending action for later sync
  Future<void> storePendingAction(PendingAction action) async {
    final prefs = await SharedPreferences.getInstance();
    final existingActions = prefs.getString(_pendingActionsKey);
    
    List<dynamic> actions = [];
    if (existingActions != null) {
      actions = json.decode(existingActions);
    }
    
    actions.add(action.toJson());
    
    await prefs.setString(_pendingActionsKey, json.encode(actions));
    _pendingActionsCount.value = actions.length;
  }
  
  /// Get all pending actions
  Future<List<PendingAction>> getPendingActions() async {
    final prefs = await SharedPreferences.getInstance();
    final existingActions = prefs.getString(_pendingActionsKey);
    
    if (existingActions == null) return [];
    
    final actions = json.decode(existingActions) as List<dynamic>;
    return actions.map((action) => PendingAction.fromJson(action)).toList();
  }
  
  /// Sync pending actions when online
  Future<bool> syncPendingActions() async {
    if (isOffline || isSyncing) return false;
    
    _isSyncing.value = true;
    
    try {
      final actions = await getPendingActions();
      
      for (final action in actions) {
        await _executePendingAction(action);
      }
      
      // Clear pending actions after successful sync
      await _clearPendingActions();
      
      // Update last sync time
      final now = DateTime.now();
      _lastSync.value = now;
      await _saveLastSync(now);
      
      return true;
    } catch (e) {
      debugPrint('Sync failed: $e');
      return false;
    } finally {
      _isSyncing.value = false;
    }
  }
  
  /// Execute a single pending action
  Future<void> _executePendingAction(PendingAction action) async {
    // This would be implemented by specific repositories
    // For now, we just mark it as processed
    debugPrint('Executing pending action: ${action.type} - ${action.id}');
  }
  
  /// Clear all pending actions
  Future<void> _clearPendingActions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingActionsKey);
    _pendingActionsCount.value = 0;
  }
  
  /// Remove a specific pending action
  Future<void> removePendingAction(String actionId) async {
    final prefs = await SharedPreferences.getInstance();
    final existingActions = prefs.getString(_pendingActionsKey);
    
    if (existingActions == null) return;
    
    final actions = json.decode(existingActions) as List<dynamic>;
    actions.removeWhere((action) => action['id'] == actionId);
    
    await prefs.setString(_pendingActionsKey, json.encode(actions));
    _pendingActionsCount.value = actions.length;
  }
  
  /// Load last sync time from storage
  Future<void> _loadLastSync() async {
    final prefs = await SharedPreferences.getInstance();
    final lastSyncMillis = prefs.getInt(_lastSyncKey);
    
    if (lastSyncMillis != null) {
      _lastSync.value = DateTime.fromMillisecondsSinceEpoch(lastSyncMillis);
    }
  }
  
  /// Save last sync time to storage
  Future<void> _saveLastSync(DateTime dateTime) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_lastSyncKey, dateTime.millisecondsSinceEpoch);
  }
  
  /// Load pending actions count
  Future<void> _loadPendingActionsCount() async {
    final actions = await getPendingActions();
    _pendingActionsCount.value = actions.length;
  }
  
  /// Clear all offline data
  Future<void> clearOfflineData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_offlineDataKey);
  }
  
  /// Get offline data size (in bytes)
  Future<int> getOfflineDataSize() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_offlineDataKey);
    return data?.length ?? 0;
  }
  
  /// Check if data is stale (older than specified duration)
  Future<bool> isDataStale(String key, Duration maxAge) async {
    final prefs = await SharedPreferences.getInstance();
    final existingData = prefs.getString(_offlineDataKey);
    
    if (existingData == null) return true;
    
    final offlineData = json.decode(existingData) as Map<String, dynamic>;
    final itemData = offlineData[key];
    
    if (itemData == null) return true;
    
    final timestamp = itemData['timestamp'] as int;
    final dataAge = DateTime.now().millisecondsSinceEpoch - timestamp;
    
    return dataAge > maxAge.inMilliseconds;
  }
  
  /// Dispose the service
  void dispose() {
    _connectivitySubscription?.cancel();
  }
}

/// Represents a pending action to be synced
class PendingAction {
  final String id;
  final PendingActionType type;
  final String entityType;
  final String entityId;
  final Map<String, dynamic> data;
  final DateTime createdAt;
  final int retryCount;
  
  const PendingAction({
    required this.id,
    required this.type,
    required this.entityType,
    required this.entityId,
    required this.data,
    required this.createdAt,
    this.retryCount = 0,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'entityType': entityType,
      'entityId': entityId,
      'data': data,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'retryCount': retryCount,
    };
  }
  
  factory PendingAction.fromJson(Map<String, dynamic> json) {
    return PendingAction(
      id: json['id'],
      type: PendingActionType.values.firstWhere(
        (e) => e.name == json['type'],
      ),
      entityType: json['entityType'],
      entityId: json['entityId'],
      data: json['data'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(json['createdAt']),
      retryCount: json['retryCount'] ?? 0,
    );
  }
  
  PendingAction copyWith({
    String? id,
    PendingActionType? type,
    String? entityType,
    String? entityId,
    Map<String, dynamic>? data,
    DateTime? createdAt,
    int? retryCount,
  }) {
    return PendingAction(
      id: id ?? this.id,
      type: type ?? this.type,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      data: data ?? this.data,
      createdAt: createdAt ?? this.createdAt,
      retryCount: retryCount ?? this.retryCount,
    );
  }
}

/// Types of pending actions
enum PendingActionType {
  create,
  update,
  delete,
  assign,
  unassign,
}

/// Mixin for repositories to add offline capabilities
mixin OfflineMixin {
  OfflineService get offlineService => OfflineService.instance;
  
  /// Store entity offline with a generated key
  Future<void> storeEntityOffline(String entityType, String entityId, Map<String, dynamic> data) async {
    final key = '${entityType}_$entityId';
    await offlineService.storeOfflineData(key, data);
  }
  
  /// Get entity from offline storage
  Future<Map<String, dynamic>?> getEntityOffline(String entityType, String entityId) async {
    final key = '${entityType}_$entityId';
    return await offlineService.getOfflineData(key);
  }
  
  /// Get all entities of a type from offline storage
  Future<List<Map<String, dynamic>>> getAllEntitiesOffline(String entityType) async {
    final data = await offlineService.getAllOfflineData('${entityType}_');
    return data.values.cast<Map<String, dynamic>>().toList();
  }
  
  /// Add a pending action for sync
  Future<void> addPendingAction({
    required PendingActionType type,
    required String entityType,
    required String entityId,
    required Map<String, dynamic> data,
  }) async {
    final action = PendingAction(
      id: '${type.name}_${entityType}_${entityId}_${DateTime.now().millisecondsSinceEpoch}',
      type: type,
      entityType: entityType,
      entityId: entityId,
      data: data,
      createdAt: DateTime.now(),
    );
    
    await offlineService.storePendingAction(action);
  }
}

/// Widget that rebuilds based on connectivity status
class ConnectivityBuilder extends StatelessWidget {
  final Widget Function(BuildContext context, bool isOnline) builder;
  final Widget? offlineWidget;
  
  const ConnectivityBuilder({
    super.key,
    required this.builder,
    this.offlineWidget,
  });
  
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: OfflineService.instance.isOnlineNotifier,
      builder: (context, isOnline, child) {
        if (!isOnline && offlineWidget != null) {
          return offlineWidget!;
        }
        return builder(context, isOnline);
      },
    );
  }
}
