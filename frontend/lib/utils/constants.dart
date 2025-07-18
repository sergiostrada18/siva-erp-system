// Constantes para el sistema ERP

import '../core/config/environment_config.dart';

class Constants {
  // URLs y configuración de API
  static String get baseUrl => EnvironmentConfig.baseUrl;
  static String get apiUrl => EnvironmentConfig.apiUrl;
  static const String apiVersion = 'v1';
  
  // Configuración de la aplicación
  static const String appName = 'Sistema ERP';
  static const String appVersion = '1.0.0';
  
  // Límites y configuraciones
  static const int defaultPageSize = 50;
  static const int maxPageSize = 100;
  static const int maxFileSize = 10 * 1024 * 1024; // 10MB
  
  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 30);
  static const Duration connectionTimeout = Duration(seconds: 10);
  
  // Formatos de fecha
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String timeFormat = 'HH:mm';
  
  // Configuración del módulo de izaje
  static const double minSlingAngle = 30.0;
  static const double maxSlingAngle = 90.0;
  static const double defaultSafetyFactor = 2.0;
  static const int maxSlingLegs = 8;
  static const int minSlingLegs = 1;
  
  // Factores de seguridad por tipo de operación
  static const Map<String, double> safetyFactors = {
    'general': 2.0,
    'critical': 3.0,
    'personnel': 4.0,
  };
  
  // Tipos de equipos de izaje
  static const List<String> equipmentTypes = [
    'crane',
    'hoist',
    'winch',
    'pulley',
    'chain_block',
  ];
  
  // Tipos de accesorios
  static const List<String> accessoryTypes = [
    'sling',
    'chain',
    'hook',
    'shackle',
    'rigging_hardware',
  ];
  
  // Materiales de eslingas
  static const List<String> slingMaterials = [
    'steel',
    'synthetic',
    'chain',
    'wire_rope',
  ];
  
  // Estados de equipos
  static const List<String> equipmentStatus = [
    'available',
    'in_use',
    'maintenance',
    'out_of_service',
  ];
  
  // Estados de planes de izaje
  static const List<String> planStatus = [
    'draft',
    'pending_approval',
    'approved',
    'in_progress',
    'completed',
    'cancelled',
  ];
}

// Endpoints específicos para cada módulo
class ApiEndpoints {
  static const String auth = '/auth';
  static const String users = '/users';
  static const String employees = '/employees';
  static const String assets = '/assets';
  static const String custody = '/custody';
  static const String inventory = '/inventory';
  static const String procurement = '/procurement';
  static const String reports = '/reports';
  static const String it = '/it';
  static const String audit = '/audit';
  static const String attendance = '/attendance';
  static const String files = '/files';
  static const String bonus = '/bonus';
  static const String overtime = '/overtime';
  static const String notifications = '/notifications';
  static const String lifting = '/lifting';
  static const String logistics = '/logistics';
  
  // Endpoints específicos de logística
  static const String logisticsAssets = '/logistics/assets';
  static const String logisticsMaintenance = '/logistics/maintenance';
  static const String logisticsFuel = '/logistics/fuel';
  static const String logisticsTires = '/logistics/tires';
  static const String logisticsDocuments = '/logistics/documents';
  static const String logisticsStats = '/logistics/stats';
  static const String logisticsAlerts = '/logistics/alerts';
  
  // Endpoints específicos de seguros
  static const String logisticsInsurance = '/logistics/insurance';
  static const String logisticsInsuranceAlerts = '/logistics/insurance/alerts';
  static const String logisticsInsuranceRenewals = '/logistics/insurance/renewals';
}

// Constantes para el módulo de logística
class LogisticsConstants {
  // Tipos de activos
  static const List<String> assetTypes = [
    'vehicle',
    'air_conditioning',
    'boat',
    'welding_machine',
    'specialized_equipment',
  ];

  // Estados de activos
  static const List<String> assetStatuses = [
    'active',
    'maintenance',
    'out_of_service',
    'repair',
    'available',
    'in_use',
  ];

  // Tipos de mantenimiento
  static const List<String> maintenanceTypes = [
    'preventive',
    'corrective',
    'emergency',
    'inspection',
  ];

  // Estados de mantenimiento
  static const List<String> maintenanceStatuses = [
    'scheduled',
    'in_progress',
    'completed',
    'cancelled',
    'overdue',
  ];

  // Tipos de combustible
  static const List<String> fuelTypes = [
    'gasoline',
    'diesel',
    'electric',
    'hybrid',
  ];

  // Intervalos de mantenimiento (en días)
  static const Map<String, int> maintenanceIntervals = {
    'daily': 1,
    'weekly': 7,
    'monthly': 30,
    'quarterly': 90,
    'semi_annual': 180,
    'annual': 365,
  };

  // Prioridades de mantenimiento
  static const Map<String, int> maintenancePriorities = {
    'low': 3,
    'medium': 2,
    'high': 1,
    'critical': 0,
  };

  // Tipos de seguros
  static const List<String> insuranceTypes = [
    'liability',
    'comprehensive',
    'collision',
    'theft',
    'fire',
    'equipment',
    'third_party',
  ];

  // Estados de pólizas de seguro
  static const List<String> insuranceStatuses = [
    'active',
    'expired',
    'pending_renewal',
    'cancelled',
    'suspended',
  ];

  // Frecuencias de pago de seguros
  static const List<String> paymentFrequencies = [
    'monthly',
    'quarterly',
    'semi_annual',
    'annual',
  ];

  // Tipos de alertas de seguros
  static const List<String> insuranceAlertTypes = [
    'expiry_warning',
    'renewal_reminder',
    'payment_due',
    'document_missing',
    'coverage_insufficient',
  ];
}

class ErrorMessages {
  static const String networkError = 'Error de conexión. Verifique su conexión a internet.';
  static const String serverError = 'Error del servidor. Intente nuevamente más tarde.';
  static const String invalidCredentials = 'Credenciales inválidas.';
  static const String sessionExpired = 'Su sesión ha expirado. Por favor, inicie sesión nuevamente.';
  static const String permissionDenied = 'No tiene permisos para realizar esta acción.';
  static const String invalidData = 'Los datos ingresados no son válidos.';
  static const String requiredField = 'Este campo es requerido.';
  static const String invalidEmail = 'Ingrese un email válido.';
  static const String invalidPhone = 'Ingrese un número de teléfono válido.';
  static const String fileTooLarge = 'El archivo es demasiado grande.';
  static const String unsupportedFileType = 'Tipo de archivo no soportado.';
  
  // Errores específicos del módulo de izaje
  static const String invalidSlingAngle = 'El ángulo de eslinga debe estar entre 30° y 90°.';
  static const String invalidSafetyFactor = 'Factor de seguridad insuficiente.';
  static const String equipmentNotAvailable = 'El equipo seleccionado no está disponible.';
  static const String calculationError = 'Error en el cálculo. Verifique los datos ingresados.';
  static const String noSuitableCrane = 'No se encontraron grúas adecuadas para esta operación.';
}

class SuccessMessages {
  static const String saveSuccess = 'Guardado exitosamente.';
  static const String updateSuccess = 'Actualizado exitosamente.';
  static const String deleteSuccess = 'Eliminado exitosamente.';
  static const String createSuccess = 'Creado exitosamente.';
  static const String uploadSuccess = 'Archivo subido exitosamente.';
  static const String emailSent = 'Email enviado exitosamente.';
  static const String passwordChanged = 'Contraseña cambiada exitosamente.';
  static const String loginSuccess = 'Sesión iniciada exitosamente.';
  static const String logoutSuccess = 'Sesión cerrada exitosamente.';
  
  // Mensajes específicos del módulo de izaje
  static const String calculationComplete = 'Cálculo completado exitosamente.';
  static const String planCreated = 'Plan de izaje creado exitosamente.';
  static const String planApproved = 'Plan de izaje aprobado exitosamente.';
  static const String equipmentAdded = 'Equipo agregado exitosamente.';
}
