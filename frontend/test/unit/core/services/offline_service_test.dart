import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/services.dart';
import 'package:mocktail/mocktail.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../../../../lib/core/services/offline_service.dart';

// Mock classes
class MockConnectivity extends Mock implements Connectivity {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  
  // Set up SharedPreferences mock
  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/shared_preferences'),
      (MethodCall methodCall) async {
        switch (methodCall.method) {
          case 'getAll':
            return <String, dynamic>{};
          case 'setString':
            return true;
          case 'getString':
            return null;
          case 'remove':
            return true;
          case 'clear':
            return true;
          case 'getKeys':
            return <String>[];
          default:
            return null;
        }
      },
    );
  });
  
  group('OfflineService Tests', () {
    late OfflineService offlineService;

    setUp(() {
      offlineService = OfflineService.instance;
    });

    test('should initialize with default values', () {
      expect(offlineService.isOnline, isTrue);
      expect(offlineService.isSyncing, isFalse);
      expect(offlineService.pendingActionsCount, 0);
      expect(offlineService.lastSync, isNull);
    });

    test('should store and retrieve offline data', () async {
      final testData = {
        'id': 'test_123',
        'name': 'Test Asset',
        'type': 'laptop',
      };

      await offlineService.storeOfflineData('test_key', testData);
      final retrievedData = await offlineService.getOfflineData('test_key');

      expect(retrievedData, isNotNull);
      expect(retrievedData!['id'], equals('test_123'));
      expect(retrievedData['name'], equals('Test Asset'));
      expect(retrievedData['type'], equals('laptop'));
    });

    test('should store and retrieve multiple offline data items', () async {
      final testData1 = {'id': '1', 'name': 'Asset 1'};
      final testData2 = {'id': '2', 'name': 'Asset 2'};

      await offlineService.storeOfflineData('asset_1', testData1);
      await offlineService.storeOfflineData('asset_2', testData2);

      final allData = await offlineService.getAllOfflineData('asset_');
      expect(allData.length, equals(2));
      expect(allData['asset_1'], isNotNull);
      expect(allData['asset_2'], isNotNull);
    });

    test('should store and retrieve pending actions', () async {
      final pendingAction = PendingAction(
        id: 'action_123',
        type: PendingActionType.create,
        entityType: 'it_asset',
        entityId: 'asset_123',
        data: {'name': 'Test Asset'},
        createdAt: DateTime.now(),
      );

      await offlineService.storePendingAction(pendingAction);
      final actions = await offlineService.getPendingActions();

      expect(actions.length, equals(1));
      expect(actions.first.id, equals('action_123'));
      expect(actions.first.type, equals(PendingActionType.create));
      expect(actions.first.entityType, equals('it_asset'));
      expect(actions.first.entityId, equals('asset_123'));
    });

    test('should update pending actions count', () async {
      final initialCount = offlineService.pendingActionsCount;
      
      final pendingAction = PendingAction(
        id: 'action_count_test',
        type: PendingActionType.update,
        entityType: 'it_asset',
        entityId: 'asset_456',
        data: {'status': 'maintenance'},
        createdAt: DateTime.now(),
      );

      await offlineService.storePendingAction(pendingAction);
      
      expect(offlineService.pendingActionsCount, equals(initialCount + 1));
    });

    test('should clear offline data', () async {
      final testData = {'id': 'clear_test', 'name': 'Clear Test'};
      
      await offlineService.storeOfflineData('clear_test', testData);
      final beforeClear = await offlineService.getOfflineData('clear_test');
      expect(beforeClear, isNotNull);

      await offlineService.clearOfflineData();
      final afterClear = await offlineService.getOfflineData('clear_test');
      expect(afterClear, isNull);
    });

    test('should calculate offline data size', () async {
      await offlineService.clearOfflineData(); // Start fresh
      
      final testData = {'id': 'size_test', 'name': 'Size Test Asset'};
      await offlineService.storeOfflineData('size_test', testData);
      
      final size = await offlineService.getOfflineDataSize();
      expect(size, greaterThan(0));
    });

    test('should detect stale data', () async {
      final testData = {'id': 'stale_test', 'name': 'Stale Test'};
      
      await offlineService.storeOfflineData('stale_test', testData);
      
      // Data should not be stale immediately
      final isStaleImmediate = await offlineService.isDataStale(
        'stale_test',
        const Duration(minutes: 5),
      );
      expect(isStaleImmediate, isFalse);
      
      // Data should be stale with very short duration
      final isStaleShort = await offlineService.isDataStale(
        'stale_test',
        const Duration(milliseconds: 1),
      );
      expect(isStaleShort, isTrue);
    });

    test('PendingAction should serialize and deserialize correctly', () {
      final originalAction = PendingAction(
        id: 'serialize_test',
        type: PendingActionType.delete,
        entityType: 'it_asset',
        entityId: 'asset_789',
        data: {'reason': 'obsolete'},
        createdAt: DateTime(2024, 1, 1, 12, 0, 0),
        retryCount: 2,
      );

      final json = originalAction.toJson();
      final deserializedAction = PendingAction.fromJson(json);

      expect(deserializedAction.id, equals(originalAction.id));
      expect(deserializedAction.type, equals(originalAction.type));
      expect(deserializedAction.entityType, equals(originalAction.entityType));
      expect(deserializedAction.entityId, equals(originalAction.entityId));
      expect(deserializedAction.data['reason'], equals('obsolete'));
      expect(deserializedAction.createdAt, equals(originalAction.createdAt));
      expect(deserializedAction.retryCount, equals(originalAction.retryCount));
    });

    test('PendingAction copyWith should work correctly', () {
      final originalAction = PendingAction(
        id: 'copy_test',
        type: PendingActionType.create,
        entityType: 'it_asset',
        entityId: 'asset_copy',
        data: {'name': 'Original'},
        createdAt: DateTime.now(),
      );

      final copiedAction = originalAction.copyWith(
        retryCount: 1,
        data: {'name': 'Updated'},
      );

      expect(copiedAction.id, equals(originalAction.id));
      expect(copiedAction.type, equals(originalAction.type));
      expect(copiedAction.retryCount, equals(1));
      expect(copiedAction.data['name'], equals('Updated'));
    });

    test('should handle OfflineMixin functionality', () {
      // Create a test class with OfflineMixin
      final testRepository = TestOfflineRepository();
      
      expect(testRepository.offlineService, isNotNull);
      expect(testRepository.offlineService, same(OfflineService.instance));
    });

    test('OfflineMixin should store and retrieve entities', () async {
      final testRepository = TestOfflineRepository();
      final entityData = {
        'id': 'entity_123',
        'name': 'Test Entity',
        'status': 'active',
      };

      await testRepository.storeEntityOffline('test_entity', 'entity_123', entityData);
      final retrievedData = await testRepository.getEntityOffline('test_entity', 'entity_123');

      expect(retrievedData, isNotNull);
      expect(retrievedData!['id'], equals('entity_123'));
      expect(retrievedData['name'], equals('Test Entity'));
    });

    test('OfflineMixin should add pending actions', () async {
      final testRepository = TestOfflineRepository();
      final initialCount = offlineService.pendingActionsCount;

      await testRepository.addPendingAction(
        type: PendingActionType.update,
        entityType: 'test_entity',
        entityId: 'entity_456',
        data: {'status': 'updated'},
      );

      expect(offlineService.pendingActionsCount, equals(initialCount + 1));
    });
  });
}

// Test class that uses OfflineMixin
class TestOfflineRepository with OfflineMixin {
  // This class is just for testing the mixin functionality
}
