// 🧪 Unit Tests - IT Asset Entity
// Tests para la entidad principal ITAsset

import 'package:flutter_test/flutter_test.dart';
import '../../../../../../lib/features/it_management/domain/entities/it_asset.dart';

void main() {
  group('ITAsset Entity Tests', () {
    late ITAsset testAsset;

    setUp(() {
      testAsset = ITAsset(
        id: 'test-id-123',
        name: 'Test Laptop',
        model: 'ThinkPad X1',
        brand: 'Lenovo',
        serialNumber: 'SN123456789',
        type: ITAssetType.laptop,
        status: AssetStatus.active,
        description: 'Test laptop for development',
        location: 'Office 1',
        assignedToEmployeeId: 'emp-001',
        assignedToEmployeeName: 'John Doe',
        specifications: const {
          'processor': 'Intel i7',
          'ram': '16GB',
          'storage': '512GB SSD'
        },
        imageUrls: const ['https://example.com/laptop.jpg'],
        purchasePrice: 1500.0,
        purchaseDate: null,
        warrantyExpiration: null,
        supplier: 'Lenovo Store',
        invoiceNumber: 'INV-2024-001',
        isProtectedByUPS: true,
        isProtectedByRegulator: false,
        networkTopologyPosition: null,
        ipAddress: '192.168.1.100',
        macAddress: '00:1B:44:11:3A:B7',
        cameraSettings: const {},
        cameraPreviewUrl: null,
        createdAt: DateTime.parse('2024-01-01T10:00:00Z'),
        updatedAt: DateTime.parse('2024-01-01T10:00:00Z'),
        createdBy: 'admin@erp.com',
        lastModifiedBy: null,
      );
    });

    test('should create ITAsset with all required fields', () {
      expect(testAsset.id, 'test-id-123');
      expect(testAsset.name, 'Test Laptop');
      expect(testAsset.type, ITAssetType.laptop);
      expect(testAsset.status, AssetStatus.active);
      expect(testAsset.brand, 'Lenovo');
      expect(testAsset.serialNumber, 'SN123456789');
    });

    test('should support equality comparison', () {
      final asset1 = testAsset;
      final asset2 = testAsset.copyWith();
      final asset3 = testAsset.copyWith(name: 'Different Name');

      expect(asset1, equals(asset2));
      expect(asset1, isNot(equals(asset3)));
    });

    test('should support copyWith functionality', () {
      final modifiedAsset = testAsset.copyWith(
        name: 'Modified Laptop',
        status: AssetStatus.maintenance,
        purchasePrice: 1800.0,
      );

      expect(modifiedAsset.name, 'Modified Laptop');
      expect(modifiedAsset.status, AssetStatus.maintenance);
      expect(modifiedAsset.purchasePrice, 1800.0);
      // Campos no modificados deben permanecer igual
      expect(modifiedAsset.id, testAsset.id);
      expect(modifiedAsset.brand, testAsset.brand);
      expect(modifiedAsset.serialNumber, testAsset.serialNumber);
    });

    test('should validate asset status transitions', () {
      // Test de transiciones válidas de estado
      expect(testAsset.canTransitionTo(AssetStatus.maintenance), isTrue);
      expect(testAsset.canTransitionTo(AssetStatus.assigned), isTrue);
      expect(testAsset.canTransitionTo(AssetStatus.inactive), isTrue);
    });

    test('should check if asset is assignable', () {
      // Activo disponible y sin asignar
      final availableAsset = ITAsset(
        id: 'available-asset',
        name: 'Available Asset',
        model: 'Model',
        brand: 'Brand',
        serialNumber: 'SN001',
        type: ITAssetType.laptop,
        status: AssetStatus.available,
        assignedToEmployeeId: null,
        assignedToEmployeeName: null,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        createdBy: 'admin',
      );
      
      // Activo asignado
      final assignedAsset = testAsset.copyWith(
        status: AssetStatus.assigned,
        assignedToEmployeeId: 'emp-001',
      );
      
      // Activo en mantenimiento
      final maintenanceAsset = testAsset.copyWith(
        status: AssetStatus.maintenance,
      );

      expect(availableAsset.isAssignable, isTrue);
      expect(assignedAsset.isAssignable, isFalse);
      expect(maintenanceAsset.isAssignable, isFalse);
    });

    test('should check if asset is under warranty', () {
      final futureDate = DateTime.now().add(const Duration(days: 30));
      final pastDate = DateTime.now().subtract(const Duration(days: 30));
      
      final assetWithWarranty = testAsset.copyWith(
        warrantyExpiration: futureDate,
      );
      final assetWithoutWarranty = testAsset.copyWith(
        warrantyExpiration: pastDate,
      );
      final assetNoWarrantyInfo = testAsset.copyWith(
        warrantyExpiration: null,
      );

      expect(assetWithWarranty.isUnderWarranty, isTrue);
      expect(assetWithoutWarranty.isUnderWarranty, isFalse);
      expect(assetNoWarrantyInfo.isUnderWarranty, isFalse);
    });

    test('should calculate warranty days remaining', () {
      final futureDate = DateTime.now().add(const Duration(days: 45));
      final assetWithWarranty = testAsset.copyWith(
        warrantyExpiration: futureDate,
      );

      final daysRemaining = assetWithWarranty.warrantyDaysRemaining;
      expect(daysRemaining, isA<int>());
      expect(daysRemaining! >= 44 && daysRemaining <= 45, isTrue);
    });

    test('should validate network asset properties', () {
      final networkAsset = testAsset.copyWith(
        type: ITAssetType.network,
        ipAddress: '192.168.1.1',
        macAddress: '00:1B:44:11:3A:B7',
        networkTopologyPosition: 'Core Switch',
      );

      expect(networkAsset.type, ITAssetType.network);
      expect(networkAsset.hasNetworkConfiguration, isTrue);
      expect(networkAsset.ipAddress, '192.168.1.1');
      expect(networkAsset.networkTopologyPosition, 'Core Switch');
    });

    test('should validate camera asset properties', () {
      final cameraAsset = testAsset.copyWith(
        type: ITAssetType.camera,
        cameraSettings: {
          'resolution': '4K',
          'night_vision': true,
          'motion_detection': true,
        },
        cameraPreviewUrl: 'http://192.168.1.200/live',
      );

      expect(cameraAsset.type, ITAssetType.camera);
      expect(cameraAsset.hasCameraConfiguration, isTrue);
      expect(cameraAsset.cameraSettings['resolution'], '4K');
      expect(cameraAsset.cameraPreviewUrl, 'http://192.168.1.200/live');
    });

    test('should handle asset specifications properly', () {
      expect(testAsset.specifications, isA<Map<String, dynamic>>());
      expect(testAsset.specifications['processor'], 'Intel i7');
      expect(testAsset.specifications['ram'], '16GB');
      expect(testAsset.hasSpecifications, isTrue);

      final assetWithoutSpecs = testAsset.copyWith(specifications: {});
      expect(assetWithoutSpecs.hasSpecifications, isFalse);
    });

    test('should handle image URLs properly', () {
      expect(testAsset.imageUrls, isA<List<String>>());
      expect(testAsset.imageUrls.length, 1);
      expect(testAsset.hasImages, isTrue);

      final assetWithoutImages = testAsset.copyWith(imageUrls: []);
      expect(assetWithoutImages.hasImages, isFalse);
    });

    test('should validate toString contains key information', () {
      final stringRepresentation = testAsset.toString();
      
      expect(stringRepresentation, contains('Test Laptop'));
      expect(stringRepresentation, contains('Lenovo'));
      expect(stringRepresentation, contains('SN123456789'));
      expect(stringRepresentation, contains('laptop'));
    });
  });

  group('ITAssetType Tests', () {
    test('should have all expected asset types', () {
      const expectedTypes = [
        ITAssetType.computer,
        ITAssetType.laptop,
        ITAssetType.server,
        ITAssetType.printer,
        ITAssetType.camera,
        ITAssetType.network,
        ITAssetType.mobile,
        ITAssetType.tablet,
        ITAssetType.monitor,
        ITAssetType.ups,
        ITAssetType.other,
      ];

      expect(ITAssetType.values, containsAll(expectedTypes));
    });

    test('should provide display names for asset types', () {
      expect(ITAssetType.computer.displayName, 'Computadora');
      expect(ITAssetType.laptop.displayName, 'Laptop');
      expect(ITAssetType.printer.displayName, 'Impresora');
      expect(ITAssetType.camera.displayName, 'Cámara');
      expect(ITAssetType.network.displayName, 'Equipo de Red');
    });
  });

  group('AssetStatus Tests', () {
    test('should have all expected asset statuses', () {
      const expectedStatuses = [
        AssetStatus.active,
        AssetStatus.inactive,
        AssetStatus.maintenance,
        AssetStatus.damaged,
        AssetStatus.retired,
        AssetStatus.assigned,
        AssetStatus.available,
      ];

      expect(AssetStatus.values, containsAll(expectedStatuses));
    });

    test('should provide display names for asset statuses', () {
      expect(AssetStatus.active.displayName, 'Activo');
      expect(AssetStatus.inactive.displayName, 'Inactivo');
      expect(AssetStatus.maintenance.displayName, 'Mantenimiento');
      expect(AssetStatus.assigned.displayName, 'Asignado');
      expect(AssetStatus.available.displayName, 'Disponible');
    });

    test('should provide colors for asset statuses', () {
      expect(AssetStatus.active.color, isNotNull);
      expect(AssetStatus.maintenance.color, isNotNull);
      expect(AssetStatus.damaged.color, isNotNull);
      expect(AssetStatus.retired.color, isNotNull);
    });
  });
}
