/// 🏗️ TEST - Construction Module UI Test
/// 🧪 Test básico para verificar la UI del módulo de construcción
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../lib/features/construction/presentation/screens/construction_main_screen.dart';

void main() {
  group('Construction Main Screen Tests', () {
    testWidgets('should display construction module title', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ConstructionMainScreen(),
        ),
      );

      expect(find.text('Módulo de Construcción'), findsOneWidget);
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('Proyectos'), findsOneWidget);
      expect(find.text('Supervisores'), findsOneWidget);
      expect(find.text('Tareas'), findsOneWidget);
    });

    testWidgets('should display dashboard tab by default', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ConstructionMainScreen(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Dashboard de Construcción'), findsOneWidget);
      expect(find.text('Estadísticas de Construcción - Próximamente'), findsOneWidget);
    });

    testWidgets('should navigate to projects tab', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ConstructionMainScreen(),
        ),
      );

      await tester.pumpAndSettle();

      // Tap on projects tab
      await tester.tap(find.text('Proyectos'));
      await tester.pumpAndSettle();

      expect(find.text('Proyectos de Construcción'), findsOneWidget);
      expect(find.text('Nuevo Proyecto'), findsOneWidget);
    });
  });
}
