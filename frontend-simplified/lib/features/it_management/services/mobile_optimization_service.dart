// 📱 IT Management Module - Mobile Optimization Service
// Servicio de optimizaciones específicas para móvil

import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Tipos de feedback háptico
enum HapticType {
  light,
  medium,
  heavy,
  selection,
  impact,
  success,
  warning,
  error,
}

/// Configuración de gestos
class GestureConfig {
  final bool swipeToRefreshEnabled;
  final bool longPressEnabled;
  final bool doubleTapEnabled;
  final bool pinchToZoomEnabled;
  final Duration longPressDuration;
  final double swipeThreshold;

  const GestureConfig({
    this.swipeToRefreshEnabled = true,
    this.longPressEnabled = true,
    this.doubleTapEnabled = true,
    this.pinchToZoomEnabled = false,
    this.longPressDuration = const Duration(milliseconds: 500),
    this.swipeThreshold = 0.3,
  });
}

/// Métricas de rendimiento móvil
class MobilePerformanceMetrics {
  final double memoryUsage;
  final double cpuUsage;
  final double batteryLevel;
  final bool isLowPowerMode;
  final int frameRate;
  final Duration renderTime;

  const MobilePerformanceMetrics({
    required this.memoryUsage,
    required this.cpuUsage,
    required this.batteryLevel,
    required this.isLowPowerMode,
    required this.frameRate,
    required this.renderTime,
  });

  bool get isPerformanceGood => 
      memoryUsage < 80.0 && 
      cpuUsage < 70.0 && 
      frameRate >= 30 &&
      renderTime.inMilliseconds < 16;

  Map<String, dynamic> toJson() => {
    'memory_usage': memoryUsage,
    'cpu_usage': cpuUsage,
    'battery_level': batteryLevel,
    'is_low_power_mode': isLowPowerMode,
    'frame_rate': frameRate,
    'render_time_ms': renderTime.inMilliseconds,
    'performance_score': isPerformanceGood ? 'good' : 'poor',
  };
}

/// Servicio de optimizaciones móviles para el módulo IT
class ITMobileOptimizationService {
  static ITMobileOptimizationService? _instance;
  static ITMobileOptimizationService get instance => 
      _instance ??= ITMobileOptimizationService._();

  ITMobileOptimizationService._();

  GestureConfig _gestureConfig = const GestureConfig();
  final StreamController<MobilePerformanceMetrics> _performanceController = 
      StreamController<MobilePerformanceMetrics>.broadcast();

  /// Stream de métricas de rendimiento
  Stream<MobilePerformanceMetrics> get performanceStream => 
      _performanceController.stream;

  /// Configurar gestos para la aplicación
  void configureGestures(GestureConfig config) {
    _gestureConfig = config;
  }

  /// Obtener configuración actual de gestos
  GestureConfig get gestureConfig => _gestureConfig;

  /// Ejecutar feedback háptico
  Future<void> provideFeedback(HapticType type) async {
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
      try {
        switch (type) {
          case HapticType.light:
            await HapticFeedback.lightImpact();
            break;
          case HapticType.medium:
            await HapticFeedback.mediumImpact();
            break;
          case HapticType.heavy:
            await HapticFeedback.heavyImpact();
            break;
          case HapticType.selection:
            await HapticFeedback.selectionClick();
            break;
          case HapticType.impact:
            await HapticFeedback.mediumImpact();
            break;
          case HapticType.success:
            await HapticFeedback.lightImpact();
            break;
          case HapticType.warning:
            await HapticFeedback.mediumImpact();
            break;
          case HapticType.error:
            await HapticFeedback.heavyImpact();
            break;
        }
      } catch (e) {
        print('⚠️ Error proporcionando feedback háptico: $e');
      }
    }
  }

  /// Verificar si la plataforma es móvil
  bool get isMobilePlatform {
    if (kIsWeb) return false;
    return Platform.isAndroid || Platform.isIOS;
  }

  /// Verificar si está en modo tablet
  bool isTabletSize(double screenWidth) {
    return screenWidth >= 768; // Breakpoint común para tablets
  }

  /// Optimizar para dispositivos de baja gama
  Map<String, dynamic> getLowEndOptimizations() {
    return {
      'image_quality': 'medium',
      'animation_duration_multiplier': 0.7,
      'cache_size_mb': 50,
      'max_concurrent_requests': 2,
      'lazy_loading_threshold': 5,
      'background_sync_interval_minutes': 15,
      'enable_image_caching': true,
      'enable_offline_mode': true,
    };
  }

  /// Optimizar para dispositivos de alta gama
  Map<String, dynamic> getHighEndOptimizations() {
    return {
      'image_quality': 'high',
      'animation_duration_multiplier': 1.0,
      'cache_size_mb': 200,
      'max_concurrent_requests': 6,
      'lazy_loading_threshold': 10,
      'background_sync_interval_minutes': 5,
      'enable_image_caching': true,
      'enable_offline_mode': true,
      'enable_predictive_loading': true,
    };
  }

  /// Detectar capacidades del dispositivo
  Future<Map<String, dynamic>> detectDeviceCapabilities() async {
    try {
      // En una implementación real, usarías device_info_plus
      final capabilities = <String, dynamic>{
        'is_mobile': isMobilePlatform,
        'platform': _getPlatformName(),
        'supports_haptics': isMobilePlatform,
        'supports_camera': isMobilePlatform,
        'supports_file_picker': true,
        'supports_notifications': isMobilePlatform,
        'estimated_performance': 'medium', // Placeholder
      };

      return capabilities;
    } catch (e) {
      print('⚠️ Error detectando capacidades del dispositivo: $e');
      return {'error': e.toString()};
    }
  }

  /// Optimizar renderizado para móvil
  Map<String, dynamic> getMobileRenderingConfig(double screenWidth, double screenHeight) {
    final isTablet = isTabletSize(screenWidth);
    final isSmallScreen = screenWidth < 400;

    return {
      'grid_columns': isTablet ? 3 : (isSmallScreen ? 1 : 2),
      'card_elevation': isMobilePlatform ? 2.0 : 4.0,
      'button_height': isMobilePlatform ? 48.0 : 40.0,
      'text_scale_factor': isSmallScreen ? 0.9 : 1.0,
      'padding': isMobilePlatform ? 16.0 : 24.0,
      'icon_size': isMobilePlatform ? 24.0 : 20.0,
      'use_material_design': isMobilePlatform,
      'enable_pull_to_refresh': isMobilePlatform,
      'enable_swipe_actions': isMobilePlatform,
    };
  }

  /// Optimizar lista para rendimiento móvil
  Map<String, dynamic> getListOptimizationConfig(int itemCount) {
    final isLargeList = itemCount > 100;
    
    return {
      'use_lazy_loading': isLargeList,
      'items_per_page': isMobilePlatform ? 20 : 50,
      'preload_threshold': 5,
      'cache_extent': isMobilePlatform ? 250.0 : 500.0,
      'use_sliver_list': isLargeList,
      'enable_item_recycling': isLargeList,
      'max_cached_items': isMobilePlatform ? 50 : 100,
    };
  }

  /// Configurar navegación móvil
  Map<String, dynamic> getMobileNavigationConfig() {
    return {
      'use_bottom_navigation': isMobilePlatform,
      'enable_swipe_navigation': isMobilePlatform,
      'use_drawer': isMobilePlatform,
      'enable_back_gesture': isMobilePlatform,
      'transition_duration_ms': isMobilePlatform ? 300 : 200,
      'use_cupertino_style': !kIsWeb && Platform.isIOS,
      'enable_hero_animations': true,
    };
  }

  /// Monitorear rendimiento de la aplicación
  Future<void> startPerformanceMonitoring() async {
    if (!isMobilePlatform) return;

    Timer.periodic(const Duration(seconds: 10), (timer) {
      _collectPerformanceMetrics();
    });
  }

  /// Recopilar métricas de rendimiento
  Future<void> _collectPerformanceMetrics() async {
    try {
      // Simular recopilación de métricas (en implementación real usar APIs nativas)
      final metrics = MobilePerformanceMetrics(
        memoryUsage: 45.0, // Porcentaje de memoria usada
        cpuUsage: 25.0,    // Porcentaje de CPU usada
        batteryLevel: 80.0, // Nivel de batería
        isLowPowerMode: false,
        frameRate: 60,      // FPS actuales
        renderTime: const Duration(milliseconds: 12),
      );

      _performanceController.add(metrics);

      // Si el rendimiento es pobre, aplicar optimizaciones automáticas
      if (!metrics.isPerformanceGood) {
        await _applyPerformanceOptimizations();
      }
    } catch (e) {
      print('⚠️ Error recopilando métricas de rendimiento: $e');
    }
  }

  /// Aplicar optimizaciones automáticas cuando el rendimiento es pobre
  Future<void> _applyPerformanceOptimizations() async {
    try {
      // Reducir calidad de imágenes
      await _reduceImageQuality();
      
      // Limpiar cache innecesario
      await _clearUnnecessaryCache();
      
      // Reducir animaciones
      await _reduceAnimations();
      
      print('✅ Optimizaciones automáticas aplicadas');
    } catch (e) {
      print('⚠️ Error aplicando optimizaciones: $e');
    }
  }

  /// Reducir calidad de imágenes para mejorar rendimiento
  Future<void> _reduceImageQuality() async {
    // Implementación específica para reducir calidad de imágenes
    print('🖼️ Reduciendo calidad de imágenes para mejorar rendimiento');
  }

  /// Limpiar cache innecesario
  Future<void> _clearUnnecessaryCache() async {
    // Implementación para limpiar cache
    print('🧹 Limpiando cache innecesario');
  }

  /// Reducir animaciones para mejorar rendimiento
  Future<void> _reduceAnimations() async {
    // Implementación para reducir animaciones
    print('⚡ Reduciendo animaciones para mejorar rendimiento');
  }

  /// Obtener nombre de la plataforma
  String _getPlatformName() {
    if (kIsWeb) return 'web';
    if (!kIsWeb) {
      if (Platform.isAndroid) return 'android';
      if (Platform.isIOS) return 'ios';
      if (Platform.isWindows) return 'windows';
      if (Platform.isMacOS) return 'macos';
      if (Platform.isLinux) return 'linux';
    }
    return 'unknown';
  }

  /// Limpiar recursos
  void dispose() {
    _performanceController.close();
  }
}

/// Clase para gestión de gestos móviles específicos para IT
class ITMobileGestures {
  final ITMobileOptimizationService _service = ITMobileOptimizationService.instance;

  /// Manejar gesto de swipe para actualizar
  Future<void> handlePullToRefresh(Future<void> Function() onRefresh) async {
    if (_service.gestureConfig.swipeToRefreshEnabled) {
      await _service.provideFeedback(HapticType.light);
      await onRefresh();
      await _service.provideFeedback(HapticType.success);
    }
  }

  /// Manejar gesto de presión larga en activo
  Future<void> handleAssetLongPress(
    String assetId,
    Future<void> Function(String) onLongPress,
  ) async {
    if (_service.gestureConfig.longPressEnabled) {
      await _service.provideFeedback(HapticType.medium);
      await onLongPress(assetId);
    }
  }

  /// Manejar gesto de doble tap en activo
  Future<void> handleAssetDoubleTap(
    String assetId,
    Future<void> Function(String) onDoubleTap,
  ) async {
    if (_service.gestureConfig.doubleTapEnabled) {
      await _service.provideFeedback(HapticType.selection);
      await onDoubleTap(assetId);
    }
  }

  /// Manejar swipe para acciones rápidas
  Future<void> handleSwipeAction(
    String action,
    Future<void> Function(String) onAction,
  ) async {
    await _service.provideFeedback(HapticType.light);
    await onAction(action);
    await _service.provideFeedback(HapticType.success);
  }
}
