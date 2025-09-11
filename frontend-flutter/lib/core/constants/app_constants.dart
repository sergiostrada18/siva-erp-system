/// API Configuration
class ApiConstants {
  // Base URLs
  static const String baseUrl = 'http://localhost:8000/api/v1';
  static const String webBaseUrl = 'http://localhost:8000/api/v1';
  
  // Timeout durations
  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 10);
  static const Duration sendTimeout = Duration(seconds: 10);
  
  // Headers
  static const String contentType = 'application/json';
  static const String accept = 'application/json';
  static const String authorization = 'Authorization';
  static const String bearer = 'Bearer';
}

/// Storage Keys
class StorageKeys {
  static const String authToken = 'auth_token';
  static const String refreshToken = 'refresh_token';
  static const String userId = 'user_id';
  static const String userEmail = 'user_email';
  static const String userRole = 'user_role';
  static const String language = 'language';
  static const String theme = 'theme';
  static const String isFirstLaunch = 'is_first_launch';
}

/// Application Constants
class AppConstants {
  // Application
  static const String appName = 'SIVA ERP';
  static const String appVersion = '1.0.0';
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int maxPageSize = 100;
  
  // Validation
  static const int minPasswordLength = 8;
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  
  // Supported file types
  static const List<String> supportedImageTypes = [
    'jpg', 'jpeg', 'png', 'gif', 'webp'
  ];
  
  static const List<String> supportedDocumentTypes = [
    'pdf', 'doc', 'docx', 'txt', 'xls', 'xlsx'
  ];
}

/// UI Constants
class UIConstants {
  // Spacing
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;
  
  // Border Radius
  static const double radiusS = 4.0;
  static const double radiusM = 8.0;
  static const double radiusL = 12.0;
  static const double radiusXL = 16.0;
  
  // Icon Sizes
  static const double iconXS = 16.0;
  static const double iconS = 20.0;
  static const double iconM = 24.0;
  static const double iconL = 32.0;
  static const double iconXL = 48.0;
  
  // Animation Durations
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  
  // Breakpoints
  static const double mobileBreakpoint = 768.0;
  static const double tabletBreakpoint = 1024.0;
  static const double desktopBreakpoint = 1440.0;
}

/// Route Constants
class RouteConstants {
  // Auth
  static const String login = '/login';
  static const String forgotPassword = '/forgot-password';
  
  // Main
  static const String dashboard = '/dashboard';
  static const String profile = '/profile';
  static const String settings = '/settings';
  
  // Employee Management
  static const String employees = '/employees';
  static const String employeeDetail = '/employees/:id';
  static const String employeeForm = '/employees/form';
  static const String employeeEdit = '/employees/:id/edit';
  
  // Asset Management
  static const String assets = '/assets';
  static const String assetDetail = '/assets/:id';
  static const String assetForm = '/assets/form';
  static const String assetEdit = '/assets/:id/edit';
  
  // Custody Management
  static const String custody = '/custody';
  static const String custodyAssign = '/custody/assign';
  static const String custodyReturn = '/custody/return';
  
  // IT Management
  static const String itAssets = '/it/assets';
  static const String itConsumables = '/it/consumables';
  static const String itTickets = '/it/tickets';
  static const String itMaintenance = '/it/maintenance';
  
  // Logistics
  static const String logistics = '/logistics';
  static const String logisticsAssets = '/logistics/assets';
  static const String logisticsVehicles = '/logistics/vehicles';
  
  // Inventory
  static const String inventory = '/inventory';
  static const String inventoryCategories = '/inventory/categories';
  
  // Procurement
  static const String procurement = '/procurement';
  static const String procurementForm = '/procurement/form';
  
  // Reports
  static const String reports = '/reports';
  static const String customReports = '/reports/custom';
}

/// Error Messages
class ErrorMessages {
  // Network
  static const String noInternetConnection = 'No hay conexión a internet';
  static const String serverError = 'Error del servidor';
  static const String requestTimeout = 'Tiempo de espera agotado';
  
  // Authentication
  static const String invalidCredentials = 'Credenciales inválidas';
  static const String tokenExpired = 'Sesión expirada';
  static const String unauthorized = 'No autorizado';
  
  // Validation
  static const String emailRequired = 'El email es requerido';
  static const String passwordRequired = 'La contraseña es requerida';
  static const String passwordTooShort = 'La contraseña debe tener al menos 8 caracteres';
  static const String invalidEmail = 'Email inválido';
  static const String fieldRequired = 'Este campo es requerido';
  
  // General
  static const String unknownError = 'Error desconocido';
  static const String somethingWentWrong = 'Algo salió mal';
  static const String dataNotFound = 'Datos no encontrados';
}

/// Success Messages
class SuccessMessages {
  static const String loginSuccess = 'Inicio de sesión exitoso';
  static const String logoutSuccess = 'Cierre de sesión exitoso';
  static const String dataUpdated = 'Datos actualizados correctamente';
  static const String dataCreated = 'Datos creados correctamente';
  static const String dataDeleted = 'Datos eliminados correctamente';
  static const String fileSaved = 'Archivo guardado correctamente';
  static const String operationCompleted = 'Operación completada exitosamente';
}