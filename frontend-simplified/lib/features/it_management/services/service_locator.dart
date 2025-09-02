// 🔧 IT Management Module - Service Locator
// Inyección de dependencias para el módulo IT

import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import '../../../core/config/environment_config.dart';

// Domain
import '../domain/repositories/it_asset_repository.dart';
import '../domain/repositories/it_ticket_repository.dart';

// Data
import '../data/repositories/it_asset_repository_impl.dart';
import '../data/repositories/it_ticket_repository_impl.dart';
import '../data/datasources/it_asset_remote_data_source.dart';
import '../data/services/it_asset_cache_service.dart';
import '../data/services/it_asset_sync_manager.dart';

// Services
import 'analytics_service.dart';
import 'mobile_optimization_service.dart';
import 'realtime_updates_service.dart';
import 'it_notification_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/services/logger_service.dart';

// Presentation
import '../presentation/bloc/it_asset_cubit.dart';
import '../presentation/bloc/it_ticket_cubit.dart';

/// Service Locator para el módulo IT Management
class ITServiceLocator {
  static final GetIt _getIt = GetIt.instance;
  static bool _isInitialized = false;

  /// Inicializar todas las dependencias del módulo IT
  static Future<void> init() async {
    if (_isInitialized) return;

    print('🔧 Inicializando IT Service Locator...');

    // ==========================================
    // 🌐 SERVICIOS EXTERNOS Y CLIENTE DIO
    // ==========================================
    
    if (!_getIt.isRegistered<Dio>()) {
      final dio = Dio();
      
      // Configurar Dio con interceptores
      dio.options.baseUrl = EnvironmentConfig.apiUrl;
      dio.options.connectTimeout = const Duration(seconds: 30);
      dio.options.receiveTimeout = const Duration(seconds: 30);
      dio.options.sendTimeout = const Duration(seconds: 30);
      
      // Interceptor para agregar JWT automáticamente
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) async {
          // El token se agregará en cada data source individualmente
          handler.next(options);
        },
        onResponse: (response, handler) {
          handler.next(response);
        },
        onError: (error, handler) {
          print('🚨 IT DIO Error: ${error.message}');
          handler.next(error);
        },
      ));
      
      _getIt.registerSingleton<Dio>(dio);
      print('✅ Dio registrado');
    }

    // ==========================================
    // 📡 DATA SOURCES (REMOTE & LOCAL)
    // ==========================================
    
    // Remote Data Source Interface
    _getIt.registerLazySingleton<ITAssetRemoteDataSource>(
      () => ITAssetRemoteDataSourceImpl(
        dio: _getIt<Dio>(),
      ),
    );
    print('✅ Remote Data Source registrado');

    // ==========================================
    // 💾 SERVICIOS DE CACHE Y SINCRONIZACIÓN
    // ==========================================
    
    // Cache Service
    _getIt.registerLazySingleton<ITAssetCacheService>(
      () => ITAssetCacheService(),
    );
    print('✅ Cache Service registrado');

    // Sync Manager
    _getIt.registerLazySingleton<ITAssetSyncManager>(
      () => ITAssetSyncManager(
        remoteDataSource: _getIt<ITAssetRemoteDataSource>(),
        cacheService: _getIt<ITAssetCacheService>(),
      ),
    );
    print('✅ Sync Manager registrado');

    // ==========================================
    // 🏛️ REPOSITORIES (DOMAIN LAYER)
    // ==========================================
    
    _getIt.registerLazySingleton<ITAssetRepository>(
      () => ITAssetRepositoryImpl(
        remoteDataSource: _getIt<ITAssetRemoteDataSource>(),
      ),
    );
    print('✅ IT Asset Repository registrado');

    // IT Ticket Repository (Mock Data for Development)
    _getIt.registerLazySingleton<ITTicketRepository>(
      () => ITTicketRepositoryImpl(),
    );
    print('✅ IT Ticket Repository registrado');

    // ==========================================
    // 🛠️ SERVICIOS ESPECIALIZADOS
    // ==========================================
    
    // Analytics Service
    _getIt.registerLazySingleton<ITAnalyticsService>(
      () => ITAnalyticsService(
        dio: _getIt<Dio>(),
      ),
    );
    print('✅ Analytics Service registrado');

    // Mobile Optimization Service
    _getIt.registerLazySingleton<ITMobileOptimizationService>(
      () => ITMobileOptimizationService.instance,
    );
    print('✅ Mobile Optimization Service registrado');

    // Realtime Updates Service
    _getIt.registerLazySingleton<ITRealtimeUpdatesService>(
      () => ITRealtimeUpdatesService.instance,
    );
    print('✅ Realtime Updates Service registrado');

    // Notification Service
    _getIt.registerLazySingleton<NotificationService>(
      () => NotificationService.instance,
    );
    print('✅ Notification Service registrado');

    // IT Notification Service
    _getIt.registerLazySingleton<ITNotificationService>(
      () => ITNotificationService(
        notificationService: _getIt<NotificationService>(),
        logger: LoggerService(),
      ),
    );
    print('✅ IT Notification Service registrado');

    // ==========================================
    // 🎯 PRESENTATION LAYER - CUBITS/BLOCS
    // ==========================================
    
    // IT Asset Cubit
    _getIt.registerFactory<ITAssetCubit>(
      () => ITAssetCubit(
        repository: _getIt<ITAssetRepository>(),
        analyticsService: _getIt<ITAnalyticsService>(),
      ),
    );
    print('✅ IT Asset Cubit registrado');

    // IT Ticket Cubit
    _getIt.registerFactory<ITTicketCubit>(
      () => ITTicketCubit(
        repository: _getIt<ITTicketRepository>(),
        analyticsService: _getIt<ITAnalyticsService>(),
      ),
    );
    print('✅ IT Ticket Cubit registrado');

    _isInitialized = true;
    print('✅ IT Service Locator inicializado exitosamente');
  }

  /// Obtener instancia del repositorio
  static ITAssetRepository get repository => _getIt<ITAssetRepository>();

  /// Obtener instancia del sync manager
  static ITAssetSyncManager get syncManager => _getIt<ITAssetSyncManager>();

  /// Obtener instancia del cache service
  static ITAssetCacheService get cacheService => _getIt<ITAssetCacheService>();

  /// Obtener instancia del analytics service
  static ITAnalyticsService get analyticsService => _getIt<ITAnalyticsService>();

  /// Obtener instancia del mobile optimization service
  static ITMobileOptimizationService get mobileOptimizationService => 
      _getIt<ITMobileOptimizationService>();

  /// Obtener instancia del realtime updates service
  static ITRealtimeUpdatesService get realtimeUpdatesService => 
      _getIt<ITRealtimeUpdatesService>();

  /// Obtener instancia del notification service
  static NotificationService get notificationService => 
      _getIt<NotificationService>();

  /// Obtener instancia del IT notification service
  static ITNotificationService get itNotificationService => 
      _getIt<ITNotificationService>();

  /// Obtener nueva instancia del IT Asset Cubit
  static ITAssetCubit get itAssetCubit => _getIt<ITAssetCubit>();

  /// Obtener nueva instancia del IT Ticket Cubit
  static ITTicketCubit get itTicketCubit => _getIt<ITTicketCubit>();

  /// Obtener instancia del IT Ticket Repository
  static ITTicketRepository get ticketRepository => _getIt<ITTicketRepository>();

  /// Verificar si está inicializado
  static bool get isInitialized => _isInitialized;

  /// Limpiar todas las dependencias registradas (para testing)
  static Future<void> dispose() async {
    try {
      print('🧹 Disposing IT Service Locator...');
      
      if (_getIt.isRegistered<ITRealtimeUpdatesService>()) {
        _getIt<ITRealtimeUpdatesService>().dispose();
      }
      
      if (_getIt.isRegistered<NotificationService>()) {
        await _getIt<NotificationService>().dispose();
      }
      
      if (_getIt.isRegistered<ITNotificationService>()) {
        await _getIt<ITNotificationService>().dispose();
      }
      
      if (_getIt.isRegistered<ITMobileOptimizationService>()) {
        _getIt<ITMobileOptimizationService>().dispose();
      }
      
      if (_getIt.isRegistered<ITAnalyticsService>()) {
        _getIt<ITAnalyticsService>().dispose();
      }
      
      // Note: Sync Manager and Cache Service don't have dispose methods
      // They will be cleaned up when the GetIt container is reset

      // Resetear registro completo para IT module
      if (_getIt.isRegistered<ITAssetRepository>()) {
        _getIt.resetLazySingleton<ITAssetRepository>();
      }
      if (_getIt.isRegistered<ITAssetRemoteDataSource>()) {
        _getIt.resetLazySingleton<ITAssetRemoteDataSource>();
      }
      if (_getIt.isRegistered<ITAssetCacheService>()) {
        _getIt.resetLazySingleton<ITAssetCacheService>();
      }
      if (_getIt.isRegistered<ITAssetSyncManager>()) {
        _getIt.resetLazySingleton<ITAssetSyncManager>();
      }
      if (_getIt.isRegistered<ITAnalyticsService>()) {
        _getIt.resetLazySingleton<ITAnalyticsService>();
      }
      if (_getIt.isRegistered<ITMobileOptimizationService>()) {
        _getIt.resetLazySingleton<ITMobileOptimizationService>();
      }
      if (_getIt.isRegistered<ITRealtimeUpdatesService>()) {
        _getIt.resetLazySingleton<ITRealtimeUpdatesService>();
      }
      if (_getIt.isRegistered<NotificationService>()) {
        _getIt.resetLazySingleton<NotificationService>();
      }
      if (_getIt.isRegistered<ITNotificationService>()) {
        _getIt.resetLazySingleton<ITNotificationService>();
      }
      
      _isInitialized = false;
      print('✅ IT Service Locator disposed successfully');
    } catch (e) {
      print('⚠️ Error disposing IT Service Locator: $e');
    }
  }

  /// Reset para testing individual
  static Future<void> resetForTesting() async {
    try {
      await dispose();
      await init();
      print('🔄 IT Service Locator reset for testing');
    } catch (e) {
      print('⚠️ Error resetting IT Service Locator for testing: $e');
    }
  }

  /// Verificar dependencias críticas
  static bool validateDependencies() {
    try {
      final hasRepo = _getIt.isRegistered<ITAssetRepository>();
      final hasRemoteDS = _getIt.isRegistered<ITAssetRemoteDataSource>();
      final hasCache = _getIt.isRegistered<ITAssetCacheService>();
      final hasSync = _getIt.isRegistered<ITAssetSyncManager>();
      final hasAnalytics = _getIt.isRegistered<ITAnalyticsService>();
      final hasMobile = _getIt.isRegistered<ITMobileOptimizationService>();
      final hasRealtime = _getIt.isRegistered<ITRealtimeUpdatesService>();
      final hasNotifications = _getIt.isRegistered<NotificationService>();
      final hasITNotifications = _getIt.isRegistered<ITNotificationService>();
      
      final isValid = hasRepo && hasRemoteDS && hasCache && hasSync && 
                      hasAnalytics && hasMobile && hasRealtime && hasNotifications && hasITNotifications;
      
      if (!isValid) {
        print('❌ IT Service Locator validation failed');
        print('Repository: $hasRepo');
        print('Remote DataSource: $hasRemoteDS');
        print('Cache Service: $hasCache');
        print('Sync Manager: $hasSync');
        print('Analytics: $hasAnalytics');
        print('Mobile Optimization: $hasMobile');
        print('Realtime Updates: $hasRealtime');
        print('Notifications: $hasNotifications');
        print('IT Notifications: $hasITNotifications');
      } else {
        print('✅ All IT Service Locator dependencies validated');
      }
      
      return isValid;
    } catch (e) {
      print('⚠️ Error validating IT Service Locator dependencies: $e');
      return false;
    }
  }

  /// Status del service locator
  static Map<String, dynamic> getStatus() {
    return {
      'initialized': _isInitialized,
      'dependencies': {
        'repository': _getIt.isRegistered<ITAssetRepository>(),
        'remoteDataSource': _getIt.isRegistered<ITAssetRemoteDataSource>(),
        'cacheService': _getIt.isRegistered<ITAssetCacheService>(),
        'syncManager': _getIt.isRegistered<ITAssetSyncManager>(),
        'analyticsService': _getIt.isRegistered<ITAnalyticsService>(),
        'mobileOptimizationService': _getIt.isRegistered<ITMobileOptimizationService>(),
        'realtimeUpdatesService': _getIt.isRegistered<ITRealtimeUpdatesService>(),
      },
      'timestamp': DateTime.now().toIso8601String(),
    };
  }

  /// Debug info
  static void printDebugInfo() {
    final status = getStatus();
    print('🔍 IT Service Locator Debug Info:');
    print('Initialized: ${status['initialized']}');
    print('Dependencies:');
    (status['dependencies'] as Map<String, dynamic>).forEach((key, value) {
      print('  $key: $value');
    });
    print('Timestamp: ${status['timestamp']}');
  }
}
