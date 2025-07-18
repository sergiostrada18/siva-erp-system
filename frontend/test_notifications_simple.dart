/// Test simplificado del sistema de notificaciones push
/// Valida la estructura de archivos y configuración
import 'dart:io';

void main() async {
  print('🔔 Iniciando validación del sistema de notificaciones push...\n');

  // 1. Verificar archivos principales del sistema de notificaciones
  await validateNotificationFiles();

  // 2. Verificar configuración de Firebase
  await validateFirebaseConfig();

  // 3. Verificar dependencias en pubspec.yaml
  await validateDependencies();

  // 4. Verificar integración con el service locator
  await validateServiceLocatorIntegration();

  print('\n✅ Validación del sistema de notificaciones completada');
}

/// Valida que todos los archivos de notificaciones existan
Future<void> validateNotificationFiles() async {
  print('📁 Validando archivos del sistema de notificaciones...');

  final files = [
    'lib/core/services/notification_service.dart',
    'lib/features/it_management/services/it_notification_service.dart',
    'lib/features/it_management/presentation/widgets/notification_widgets.dart',
    'lib/features/it_management/services/service_locator.dart',
  ];

  for (final filePath in files) {
    final file = File(filePath);
    if (await file.exists()) {
      final content = await file.readAsString();
      final lines = content.split('\n').length;
      print('  ✅ $filePath (${lines} líneas)');
    } else {
      print('  ❌ $filePath - NO ENCONTRADO');
    }
  }
}

/// Valida la configuración de Firebase en pubspec.yaml
Future<void> validateFirebaseConfig() async {
  print('\n🔥 Validando configuración de Firebase...');

  final pubspecFile = File('pubspec.yaml');
  if (await pubspecFile.exists()) {
    final content = await pubspecFile.readAsString();
    
    final firebaseDeps = [
      'firebase_core',
      'firebase_messaging',
      'flutter_local_notifications'
    ];

    print('  Dependencias Firebase en pubspec.yaml:');
    for (final dep in firebaseDeps) {
      if (content.contains(dep)) {
        // Extraer versión
        final lines = content.split('\n');
        final depLine = lines.firstWhere((line) => line.contains('$dep:'), orElse: () => '');
        print('    ✅ $depLine');
      } else {
        print('    ❌ $dep - NO ENCONTRADO');
      }
    }
  } else {
    print('  ❌ pubspec.yaml no encontrado');
  }
}

/// Valida las dependencias específicas
Future<void> validateDependencies() async {
  print('\n📦 Validando dependencias instaladas...');

  final pubspecLockFile = File('pubspec.lock');
  if (await pubspecLockFile.exists()) {
    final content = await pubspecLockFile.readAsString();
    
    final requiredPackages = [
      'firebase_core',
      'firebase_messaging',
      'firebase_messaging_platform_interface',
      'flutter_local_notifications',
      'shared_preferences',
      'get_it'
    ];

    for (final package in requiredPackages) {
      if (content.contains('$package:')) {
        print('    ✅ $package instalado');
      } else {
        print('    ❌ $package NO instalado');
      }
    }
  } else {
    print('  ❌ pubspec.lock no encontrado');
  }
}

/// Valida la integración con el service locator
Future<void> validateServiceLocatorIntegration() async {
  print('\n🔧 Validando integración con service locator...');

  final serviceLocatorFile = File('lib/features/it_management/services/service_locator.dart');
  if (await serviceLocatorFile.exists()) {
    final content = await serviceLocatorFile.readAsString();
    
    final integrations = [
      'NotificationService',
      'ITNotificationService',
      'registerLazySingleton',
      'dispose'
    ];

    for (final integration in integrations) {
      if (content.contains(integration)) {
        print('    ✅ $integration encontrado');
      } else {
        print('    ❌ $integration NO encontrado');
      }
    }
  } else {
    print('  ❌ service_locator.dart no encontrado');
  }
}
