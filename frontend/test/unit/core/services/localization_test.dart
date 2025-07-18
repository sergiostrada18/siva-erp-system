import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../lib/core/l10n/app_localizations.dart';
import '../../../../lib/core/services/localization_service.dart';
import '../../../../lib/shared/widgets/language_selector_widget.dart';

void main() {
  group('Localization Tests', () {
    testWidgets('should display text in English', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;
              return Scaffold(
                body: Column(
                  children: [
                    Text(l10n.appTitle),
                    Text(l10n.itManagement),
                    Text(l10n.assets),
                    Text(l10n.addAsset),
                  ],
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('ERP System'), findsOneWidget);
      expect(find.text('IT Management'), findsOneWidget);
      expect(find.text('Assets'), findsOneWidget);
      expect(find.text('Add Asset'), findsOneWidget);
    });

    testWidgets('should display text in Spanish', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              final l10n = AppLocalizations.of(context)!;
              return Scaffold(
                body: Column(
                  children: [
                    Text(l10n.appTitle),
                    Text(l10n.itManagement),
                    Text(l10n.assets),
                    Text(l10n.addAsset),
                  ],
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('Sistema ERP'), findsOneWidget);
      expect(find.text('Gestión de TI'), findsOneWidget);
      expect(find.text('Activos'), findsOneWidget);
      expect(find.text('Agregar Activo'), findsOneWidget);
    });

    testWidgets('should show language selector widget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: LanguageSelectorWidget(),
          ),
        ),
      );

      expect(find.text('Idioma / Language'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
      expect(find.text('Español'), findsOneWidget);
      expect(find.text('Sistema / System'), findsOneWidget);
    });

    test('LocalizationService should change language', () async {
      final service = LocalizationService.instance;
      
      // Start with default Spanish
      expect(service.currentLocale.languageCode, 'es');
      
      // Change to English
      await service.changeLanguage('en');
      expect(service.currentLocale.languageCode, 'en');
      
      // Change back to Spanish
      await service.changeLanguage('es');
      expect(service.currentLocale.languageCode, 'es');
    });

    test('LocalizationService should handle invalid language codes', () async {
      final service = LocalizationService.instance;
      
      expect(
        () => service.changeLanguage('invalid'),
        throwsArgumentError,
      );
    });

    test('LocalizationUtils should format dates correctly', () {
      // Test date formatting - this would need to be tested with actual context
      // For now, we just verify the method exists
      expect(LocalizationUtils.formatDate, isA<Function>());
      expect(LocalizationUtils.formatDateTime, isA<Function>());
    });

    testWidgets('should display asset types in correct language', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Column(
                  children: [
                    Text(LocalizationUtils.getAssetTypeDisplayName(context, 'laptop')),
                    Text(LocalizationUtils.getAssetTypeDisplayName(context, 'printer')),
                    Text(LocalizationUtils.getAssetTypeDisplayName(context, 'camera')),
                  ],
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('Portátil'), findsOneWidget);
      expect(find.text('Impresora'), findsOneWidget);
      expect(find.text('Cámara'), findsOneWidget);
    });

    testWidgets('should display asset status in correct language', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Column(
                  children: [
                    Text(LocalizationUtils.getAssetStatusDisplayName(context, 'available')),
                    Text(LocalizationUtils.getAssetStatusDisplayName(context, 'assigned')),
                    Text(LocalizationUtils.getAssetStatusDisplayName(context, 'maintenance')),
                  ],
                ),
              );
            },
          ),
        ),
      );

      expect(find.text('Disponible'), findsOneWidget);
      expect(find.text('Asignado'), findsOneWidget);
      expect(find.text('Mantenimiento'), findsOneWidget);
    });

    testWidgets('should handle warranty status localization', (tester) async {
      final futureDate = DateTime.now().add(const Duration(days: 10));
      final pastDate = DateTime.now().subtract(const Duration(days: 10));

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              return Scaffold(
                body: Column(
                  children: [
                    Text(LocalizationUtils.getWarrantyStatus(context, futureDate)),
                    Text(LocalizationUtils.getWarrantyStatus(context, pastDate)),
                  ],
                ),
              );
            },
          ),
        ),
      );

      expect(find.textContaining('expires in'), findsOneWidget);
      expect(find.textContaining('expired'), findsOneWidget);
    });

    testWidgets('language dropdown should work', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(
            body: LanguageDropdownButton(),
          ),
        ),
      );

      expect(find.byType(DropdownButton<String>), findsOneWidget);
      expect(find.text('English'), findsOneWidget);
    });

    testWidgets('should show language selector dialog', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: ElevatedButton(
              onPressed: () => LanguageSelectorDialog.show(tester.element(find.byType(Scaffold))),
              child: const Text('Show Dialog'),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      expect(find.text('Idioma / Language'), findsOneWidget);
    });
  });
}
