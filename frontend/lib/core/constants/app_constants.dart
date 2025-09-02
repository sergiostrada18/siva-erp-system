/// 🏗️ CLEAN ARCHITECTURE - Core Constants
/// 📋 Constantes globales de la aplicación SIVA ERP
/// 
/// Define valores constantes utilizados a través de toda la aplicación,
/// incluyendo configuraciones, URLs, mensajes y valores por defecto.

class AppConstants {
  // ========================================
  // INFORMACIÓN DE LA APLICACIÓN
  // ========================================
  
  /// Nombre de la aplicación
  static const String appName = 'SIVA ERP';
  
  /// Versión de la aplicación
  static const String appVersion = '1.0.0';
  
  /// Código de versión
  static const int versionCode = 1;
  
  /// Descripción de la aplicación
  static const String appDescription = 'Sistema Integral de Gestión Empresarial';
  
  /// Autor/Empresa
  static const String appAuthor = 'SIVA Corporation';
  
  /// URL del sitio web
  static const String appWebsite = 'https://siva-erp.com';
  
  /// Email de soporte
  static const String supportEmail = 'soporte@siva-erp.com';

  // ========================================
  // CONFIGURACIÓN DE RED
  // ========================================
  
  /// URL base de la API
  static const String baseUrl = 'http://localhost:8000';
  
  /// URL de la API v1
  static const String apiV1Url = '$baseUrl/api/v1';
  
  /// Timeout para conexiones HTTP (segundos)
  static const int connectionTimeout = 30;
  
  /// Timeout para recepción de datos (segundos)
  static const int receiveTimeout = 30;
  
  /// Timeout para envío de datos (segundos)
  static const int sendTimeout = 30;
  
  /// Número máximo de reintentos para peticiones fallidas
  static const int maxRetries = 3;
  
  /// Delay entre reintentos (milisegundos)
  static const int retryDelay = 1000;

  // ========================================
  // ENDPOINTS DE API
  // ========================================
  
  // Autenticación
  static const String loginEndpoint = '/auth/login';
  static const String logoutEndpoint = '/auth/logout';
  static const String refreshTokenEndpoint = '/auth/refresh';
  static const String userProfileEndpoint = '/auth/profile';
  
  // Gestión de Tareas
  static const String tasksEndpoint = '/tasks';
  static const String myTasksEndpoint = '/tasks/my-tasks';
  static const String tasksByStatusEndpoint = '/tasks/by-status';
  static const String taskCommentsEndpoint = '/tasks/{id}/comments';
  static const String taskAttachmentsEndpoint = '/tasks/{id}/attachments';
  
  // HSE (Health, Safety & Environment)
  static const String hseEndpoint = '/hse';
  static const String safetyIncidentsEndpoint = '/hse/incidents';
  static const String ppeAssignmentsEndpoint = '/hse/ppe-assignments';
  static const String safetyTrainingsEndpoint = '/hse/trainings';
  
  // Notificaciones
  static const String notificationsEndpoint = '/notifications';
  static const String markAsReadEndpoint = '/notifications/{id}/read';

  // ========================================
  // CLAVES DE ALMACENAMIENTO LOCAL
  // ========================================
  
  /// Clave para el token de autenticación
  static const String authTokenKey = 'auth_token';
  
  /// Clave para el refresh token
  static const String refreshTokenKey = 'refresh_token';
  
  /// Clave para los datos del usuario
  static const String userDataKey = 'user_data';
  
  /// Clave para configuración de la aplicación
  static const String appConfigKey = 'app_config';
  
  /// Clave para cache de tareas
  static const String tasksCacheKey = 'tasks_cache';
  
  /// Clave para configuración de notificaciones
  static const String notificationSettingsKey = 'notification_settings';
  
  /// Clave para modo offline
  static const String offlineModeKey = 'offline_mode';
  
  /// Clave para tema seleccionado
  static const String themeKey = 'theme_mode';
  
  /// Clave para idioma seleccionado
  static const String languageKey = 'language';

  // ========================================
  // CONFIGURACIÓN DE CACHE
  // ========================================
  
  /// Tiempo de vida del cache en memoria (minutos)
  static const int cacheLifetime = 30;
  
  /// Tamaño máximo del cache en MB
  static const int maxCacheSize = 50;
  
  /// Tiempo para limpiar cache automáticamente (horas)
  static const int autoCacheCleanup = 24;

  // ========================================
  // CONFIGURACIÓN DE ARCHIVOS
  // ========================================
  
  /// Tamaño máximo de archivo para subir (MB)
  static const int maxFileSize = 10;
  
  /// Tipos de archivo permitidos para adjuntos
  static const List<String> allowedFileTypes = [
    'pdf', 'doc', 'docx', 'xls', 'xlsx', 'ppt', 'pptx',
    'txt', 'rtf', 'jpg', 'jpeg', 'png', 'gif', 'bmp',
    'mp4', 'avi', 'mov', 'mp3', 'wav', 'zip', 'rar'
  ];
  
  /// Directorio para almacenar archivos temporales
  static const String tempDirectory = 'temp';
  
  /// Directorio para cache de imágenes
  static const String imageCacheDirectory = 'image_cache';

  // ========================================
  // CONFIGURACIÓN DE UI/UX
  // ========================================
  
  /// Duración de animaciones por defecto (milisegundos)
  static const int defaultAnimationDuration = 300;
  
  /// Duración de animaciones rápidas (milisegundos)
  static const int fastAnimationDuration = 150;
  
  /// Duración de animaciones lentas (milisegundos)
  static const int slowAnimationDuration = 500;
  
  /// Número de elementos por página
  static const int defaultPageSize = 20;
  
  /// Número máximo de elementos por página
  static const int maxPageSize = 100;
  
  /// Tiempo de debounce para búsquedas (milisegundos)
  static const int searchDebounceTime = 500;
  
  /// Duración de mensajes Toast (milisegundos)
  static const int toastDuration = 3000;
  
  /// Duración de SnackBar (milisegundos)
  static const int snackBarDuration = 4000;

  // ========================================
  // CONFIGURACIÓN DE NOTIFICACIONES
  // ========================================
  
  /// Canal de notificaciones generales
  static const String generalNotificationChannel = 'general_notifications';
  
  /// Canal de notificaciones de tareas
  static const String taskNotificationChannel = 'task_notifications';
  
  /// Canal de notificaciones de seguridad
  static const String safetyNotificationChannel = 'safety_notifications';
  
  /// ID de notificación por defecto
  static const int defaultNotificationId = 0;

  // ========================================
  // MENSAJES DE ERROR
  // ========================================
  
  /// Mensaje de error de conexión
  static const String connectionErrorMessage = 
    'Error de conexión. Verifica tu conexión a internet e intenta nuevamente.';
  
  /// Mensaje de error del servidor
  static const String serverErrorMessage = 
    'Error del servidor. Intenta más tarde o contacta al soporte técnico.';
  
  /// Mensaje de error de autenticación
  static const String authErrorMessage = 
    'Tu sesión ha expirado. Por favor inicia sesión nuevamente.';
  
  /// Mensaje de error de datos inválidos
  static const String validationErrorMessage = 
    'Los datos ingresados no son válidos. Revisa la información e intenta nuevamente.';
  
  /// Mensaje de error genérico
  static const String genericErrorMessage = 
    'Ocurrió un error inesperado. Intenta nuevamente.';
  
  /// Mensaje de sin datos
  static const String noDataMessage = 
    'No hay datos disponibles en este momento.';
  
  /// Mensaje de carga
  static const String loadingMessage = 'Cargando...';
  
  /// Mensaje de procesando
  static const String processingMessage = 'Procesando...';

  // ========================================
  // MENSAJES DE ÉXITO
  // ========================================
  
  /// Mensaje de operación exitosa
  static const String successMessage = 'Operación completada exitosamente.';
  
  /// Mensaje de datos guardados
  static const String dataSavedMessage = 'Datos guardados correctamente.';
  
  /// Mensaje de datos actualizados
  static const String dataUpdatedMessage = 'Datos actualizados correctamente.';
  
  /// Mensaje de datos eliminados
  static const String dataDeletedMessage = 'Datos eliminados correctamente.';
  
  /// Mensaje de envío exitoso
  static const String sentSuccessfullyMessage = 'Enviado exitosamente.';

  // ========================================
  // PATRONES DE VALIDACIÓN
  // ========================================
  
  /// Patrón para validar email
  static const String emailPattern = 
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$';
  
  /// Patrón para validar teléfono colombiano
  static const String phonePattern = 
    r'^(\+57|57)?[3][0-9]{9}$';
  
  /// Patrón para validar cédula colombiana
  static const String cedulaPattern = 
    r'^[0-9]{7,10}$';
  
  /// Longitud mínima de contraseña
  static const int minPasswordLength = 8;
  
  /// Longitud máxima de contraseña
  static const int maxPasswordLength = 50;

  // ========================================
  // CONFIGURACIÓN DE MÓDULOS
  // ========================================
  
  /// Módulos habilitados en la aplicación
  static const List<String> enabledModules = [
    'task_management',
    'hse',
    'authentication',
    'notifications',
    'reports',
  ];
  
  /// Roles de usuario disponibles
  static const List<String> userRoles = [
    'admin',
    'supervisor',
    'employee',
    'viewer',
  ];
  
  /// Estados de tarea disponibles
  static const List<String> taskStatuses = [
    'pending',
    'in_progress',
    'completed',
    'cancelled',
    'on_hold',
  ];
  
  /// Prioridades de tarea disponibles
  static const List<String> taskPriorities = [
    'low',
    'medium',
    'high',
    'urgent',
  ];

  // ========================================
  // CONFIGURACIÓN DE DESARROLLO
  // ========================================
  
  /// Habilitar logs de debug
  static const bool enableDebugLogs = true;
  
  /// Habilitar modo debug para HTTP
  static const bool enableHttpLogs = true;
  
  /// Habilitar crash analytics
  static const bool enableCrashAnalytics = false;
  
  /// Habilitar analytics de uso
  static const bool enableUsageAnalytics = false;

  // ========================================
  // MÉTODOS DE UTILIDAD
  // ========================================
  
  /// Construye URL completa para un endpoint
  static String buildApiUrl(String endpoint) {
    return '$apiV1Url$endpoint';
  }
  
  /// Verifica si un módulo está habilitado
  static bool isModuleEnabled(String module) {
    return enabledModules.contains(module);
  }
  
  /// Obtiene la configuración de timeout para HTTP
  static Duration get httpTimeout => const Duration(seconds: connectionTimeout);
  
  /// Obtiene la configuración de debounce para búsquedas
  static Duration get searchDebounce => const Duration(milliseconds: searchDebounceTime);
}
