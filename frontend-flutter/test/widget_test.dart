import 'package:flutter_test/flutter_test.dart';
import 'package:siva_erp_flutter/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SivaErpApp());

    // Verify that the app starts
    expect(find.text('SIVA ERP'), findsOneWidget);
  });
}