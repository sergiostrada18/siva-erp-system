// 🧪 Widget Tests - IT Asset Card
// Tests para el widget ITAssetCard

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../../../lib/features/it_management/domain/entities/it_asset.dart';
import '../../../../../../lib/features/it_management/presentation/widgets/it_asset_card.dart';

void main() {
  group('ITAssetCard Widget Tests', () {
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
        assignedToEmployeeId: null,
        assignedToEmployeeName: null,
        specifications: const {
          'processor': 'Intel i7',
          'ram': '16GB',
          'storage': '512GB SSD'
        },
        imageUrls: const ['https://example.com/laptop.jpg'],
        purchasePrice: 1500.0,
        purchaseDate: DateTime.parse('2024-01-01T10:00:00.000Z'),
        warrantyExpiration: DateTime.parse('2026-01-01T10:00:00.000Z'),
        supplier: 'Lenovo Store',
        invoiceNumber: 'INV-2024-001',
        isProtectedByUPS: true,
        isProtectedByRegulator: false,
        networkTopologyPosition: null,
        ipAddress: '192.168.1.100',
        macAddress: '00:1B:44:11:3A:B7',
        cameraSettings: const {},
        cameraPreviewUrl: null,
        createdAt: DateTime.parse('2024-01-01T10:00:00.000Z'),
        updatedAt: DateTime.parse('2024-01-01T10:00:00.000Z'),
        createdBy: 'admin@erp.com',
        lastModifiedBy: null,
      );
    });

    Widget createWidgetUnderTest({
      ITAsset? asset,
      VoidCallback? onTap,
      VoidCallback? onEdit,
      VoidCallback? onAssign,
      VoidCallback? onUnassign,
      VoidCallback? onDelete,
    }) {
      return MaterialApp(
        home: Scaffold(
          body: ITAssetCard(
            asset: asset ?? testAsset,
            onTap: onTap,
            onEdit: onEdit,
            onAssign: onAssign,
            onUnassign: onUnassign,
            onDelete: onDelete,
          ),
        ),
      );
    }

    group('Rendering Tests', () {
      testWidgets('should display asset basic information', (WidgetTester tester) async {
        // arrange & act
        await tester.pumpWidget(createWidgetUnderTest());

        // assert
        expect(find.text('Test Laptop'), findsOneWidget);
        expect(find.text('Lenovo ThinkPad X1'), findsOneWidget);
        expect(find.text('SN123456789'), findsOneWidget);
        expect(find.text('Office 1'), findsOneWidget);
      });

      testWidgets('should display status chip', (WidgetTester tester) async {
        // arrange & act  
        await tester.pumpWidget(createWidgetUnderTest());

        // assert - Status is displayed in a Container, not Chip
        expect(find.text('Activo'), findsOneWidget);
        expect(find.byType(Container), findsAtLeastNWidgets(1));
      });

      testWidgets('should display purchase and warranty dates when available', (WidgetTester tester) async {
        // arrange & act
        await tester.pumpWidget(createWidgetUnderTest());

        // assert
        expect(find.textContaining('01/01/2024'), findsWidgets); // Purchase date
        expect(find.textContaining('01/01/2026'), findsWidgets); // Warranty date
      });

      testWidgets('should show assigned employee when asset is assigned', (WidgetTester tester) async {
        // arrange
        final assignedAsset = testAsset.copyWith(
          assignedToEmployeeId: 'emp-001',
          assignedToEmployeeName: 'John Doe',
          status: AssetStatus.assigned,
        );

        // act
        await tester.pumpWidget(createWidgetUnderTest(asset: assignedAsset));

        // assert
        expect(find.text('John Doe'), findsOneWidget);
        expect(find.byIcon(Icons.person), findsOneWidget);
      });

      testWidgets('should display correct icon for asset type', (WidgetTester tester) async {
        // arrange & act
        await tester.pumpWidget(createWidgetUnderTest());

        // assert - Should show laptop icon for laptop type
        expect(find.byIcon(Icons.laptop), findsOneWidget);
      });
    });

    group('Interaction Tests', () {
      testWidgets('should call onTap when card is tapped', (WidgetTester tester) async {
        // arrange
        bool tapped = false;
        await tester.pumpWidget(createWidgetUnderTest(
          onTap: () => tapped = true,
        ));

        // act
        await tester.tap(find.byType(InkWell));
        await tester.pump();

        // assert
        expect(tapped, isTrue);
      });

      testWidgets('should show edit button when onEdit callback is provided', (WidgetTester tester) async {
        // arrange
        bool editCalled = false;
        await tester.pumpWidget(createWidgetUnderTest(
          onEdit: () => editCalled = true,
        ));

        // act & assert
        expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
        
        await tester.tap(find.byIcon(Icons.edit_outlined));
        await tester.pump();
        
        expect(editCalled, isTrue);
      });

      testWidgets('should show assign button for unassigned assets', (WidgetTester tester) async {
        // arrange
        bool assignCalled = false;
        await tester.pumpWidget(createWidgetUnderTest(
          onAssign: () => assignCalled = true,
        ));

        // act & assert
        expect(find.byIcon(Icons.person_add_outlined), findsOneWidget);
        
        await tester.tap(find.byIcon(Icons.person_add_outlined));
        await tester.pump();
        
        expect(assignCalled, isTrue);
      });

      testWidgets('should show unassign button for assigned assets', (WidgetTester tester) async {
        // arrange
        final assignedAsset = testAsset.copyWith(
          assignedToEmployeeId: 'emp-001',
          assignedToEmployeeName: 'John Doe',
          status: AssetStatus.assigned,
        );
        
        bool unassignCalled = false;
        await tester.pumpWidget(createWidgetUnderTest(
          asset: assignedAsset,
          onUnassign: () => unassignCalled = true,
        ));

        // act & assert
        expect(find.byIcon(Icons.person_remove_outlined), findsOneWidget);
        
        await tester.tap(find.byIcon(Icons.person_remove_outlined));
        await tester.pump();
        
        expect(unassignCalled, isTrue);
      });

      testWidgets('should show delete button when onDelete callback is provided', (WidgetTester tester) async {
        // arrange
        bool deleteCalled = false;
        await tester.pumpWidget(createWidgetUnderTest(
          onDelete: () => deleteCalled = true,
        ));

        // act & assert
        expect(find.byIcon(Icons.delete_outline), findsOneWidget);
        
        await tester.tap(find.byIcon(Icons.delete_outline));
        await tester.pump();
        
        expect(deleteCalled, isTrue);
      });
    });

    group('Edge Cases', () {
      testWidgets('should handle asset with minimal information', (WidgetTester tester) async {
        // arrange
        final minimalAsset = ITAsset(
          id: 'minimal-id',
          name: 'Minimal Asset',
          model: '',
          brand: '',
          serialNumber: '',
          type: ITAssetType.other,
          status: AssetStatus.active,
          description: null,
          location: null,
          assignedToEmployeeId: null,
          assignedToEmployeeName: null,
          specifications: const {},
          imageUrls: const [],
          purchasePrice: null,
          purchaseDate: null,
          warrantyExpiration: null,
          supplier: null,
          invoiceNumber: null,
          isProtectedByUPS: false,
          isProtectedByRegulator: false,
          networkTopologyPosition: null,
          ipAddress: null,
          macAddress: null,
          cameraSettings: const {},
          cameraPreviewUrl: null,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          createdBy: 'admin',
          lastModifiedBy: null,
        );

        // act
        await tester.pumpWidget(createWidgetUnderTest(asset: minimalAsset));

        // assert - Should not crash and display minimal info
        expect(find.text('Minimal Asset'), findsOneWidget);
        expect(find.byType(ITAssetCard), findsOneWidget);
      });

      testWidgets('should display warning for expiring warranty', (WidgetTester tester) async {
        // arrange
        final expiringAsset = testAsset.copyWith(
          warrantyExpiration: DateTime.now().add(const Duration(days: 20)), // Expiring soon
        );

        // act
        await tester.pumpWidget(createWidgetUnderTest(asset: expiringAsset));

        // assert - Should show visual warning indicator
        expect(find.byType(ITAssetCard), findsOneWidget);
        // Note: Specific warning styling would need to be tested based on implementation
      });
    });

    group('Accessibility Tests', () {
      testWidgets('should have proper semantics for screen readers', (WidgetTester tester) async {
        // arrange & act
        await tester.pumpWidget(createWidgetUnderTest());

        // assert
        expect(find.byType(Semantics), findsWidgets);
        
        // Test that important text is accessible
        final semantics = tester.getSemantics(find.text('Test Laptop'));
        expect(semantics.label, contains('Test Laptop'));
      });

      testWidgets('should provide tooltips for action buttons', (WidgetTester tester) async {
        // arrange & act
        await tester.pumpWidget(createWidgetUnderTest(
          onEdit: () {},
          onAssign: () {},
          onDelete: () {},
        ));

        // assert
        expect(find.byTooltip('Editar'), findsOneWidget);
        expect(find.byTooltip('Asignar'), findsOneWidget);
        expect(find.byTooltip('Eliminar'), findsOneWidget);
      });
    });
  });
}
