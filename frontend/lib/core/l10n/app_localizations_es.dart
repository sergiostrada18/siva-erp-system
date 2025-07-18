import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

/// The translations for Spanish (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Sistema ERP';

  @override
  String get loading => 'Cargando...';

  @override
  String get error => 'Error';

  @override
  String get success => 'Éxito';

  @override
  String get cancel => 'Cancelar';

  @override
  String get confirm => 'Confirmar';

  @override
  String get save => 'Guardar';

  @override
  String get delete => 'Eliminar';

  @override
  String get edit => 'Editar';

  @override
  String get search => 'Buscar';

  @override
  String get filter => 'Filtrar';

  @override
  String get refresh => 'Actualizar';

  @override
  String get noData => 'No hay datos disponibles';

  @override
  String get retry => 'Reintentar';

  @override
  String get close => 'Cerrar';

  @override
  String get back => 'Atrás';

  @override
  String get next => 'Siguiente';

  @override
  String get previous => 'Anterior';

  @override
  String get yes => 'Sí';

  @override
  String get no => 'No';

  @override
  String get add => 'Agregar';

  @override
  String get remove => 'Quitar';

  @override
  String get select => 'Seleccionar';

  @override
  String get clear => 'Limpiar';

  @override
  String get apply => 'Aplicar';

  @override
  String get reset => 'Restablecer';

  // Navigation
  @override
  String get dashboard => 'Panel de Control';

  @override
  String get settings => 'Configuración';

  @override
  String get profile => 'Perfil';

  @override
  String get logout => 'Cerrar Sesión';

  @override
  String get home => 'Inicio';

  // IT Management
  @override
  String get itManagement => 'Gestión de TI';

  @override
  String get assets => 'Activos';

  @override
  String get myAssets => 'Mis Activos';

  @override
  String get allAssets => 'Todos los Activos';

  @override
  String get addAsset => 'Agregar Activo';

  @override
  String get editAsset => 'Editar Activo';

  @override
  String get deleteAsset => 'Eliminar Activo';

  @override
  String get assignAsset => 'Asignar Activo';

  @override
  String get unassignAsset => 'Desasignar Activo';

  @override
  String get assetDetails => 'Detalles del Activo';

  @override
  String get assetHistory => 'Historial del Activo';

  @override
  String get assetMaintenance => 'Mantenimiento del Activo';

  // Asset Fields
  @override
  String get assetTag => 'Etiqueta del Activo';

  @override
  String get serialNumber => 'Número de Serie';

  @override
  String get model => 'Modelo';

  @override
  String get brand => 'Marca';

  @override
  String get assetType => 'Tipo de Activo';

  @override
  String get status => 'Estado';

  @override
  String get location => 'Ubicación';

  @override
  String get assignedTo => 'Asignado a';

  @override
  String get purchaseDate => 'Fecha de Compra';

  @override
  String get warrantyExpiry => 'Vencimiento de Garantía';

  @override
  String get cost => 'Costo';

  @override
  String get supplier => 'Proveedor';

  @override
  String get notes => 'Notas';

  @override
  String get specifications => 'Especificaciones';

  // Asset Types
  @override
  String get laptop => 'Portátil';

  @override
  String get desktop => 'Escritorio';

  @override
  String get monitor => 'Monitor';

  @override
  String get keyboard => 'Teclado';

  @override
  String get mouse => 'Ratón';

  @override
  String get printer => 'Impresora';

  @override
  String get camera => 'Cámara';

  @override
  String get phone => 'Teléfono';

  @override
  String get tablet => 'Tableta';

  @override
  String get server => 'Servidor';

  @override
  String get networkEquipment => 'Equipo de Red';

  @override
  String get other => 'Otro';

  // Asset Status
  @override
  String get available => 'Disponible';

  @override
  String get assigned => 'Asignado';

  @override
  String get maintenance => 'Mantenimiento';

  @override
  String get retired => 'Retirado';

  @override
  String get lost => 'Perdido';

  @override
  String get damaged => 'Dañado';

  // Validation Messages
  @override
  String get fieldRequired => 'Este campo es obligatorio';

  @override
  String fieldMustBe(String field, String requirement) {
    return '$field debe ser $requirement';
  }

  @override
  String get invalidEmail => 'Por favor ingrese un correo electrónico válido';

  @override
  String get invalidDate => 'Por favor ingrese una fecha válida';

  @override
  String get invalidNumber => 'Por favor ingrese un número válido';

  @override
  String get passwordTooShort => 'La contraseña debe tener al menos 8 caracteres';

  @override
  String get passwordsDoNotMatch => 'Las contraseñas no coinciden';

  // Error Messages
  @override
  String get networkError => 'Error de conexión de red';

  @override
  String get serverError => 'Error del servidor';

  @override
  String get unauthorizedError => 'Acceso no autorizado';

  @override
  String get notFoundError => 'Recurso no encontrado';

  @override
  String get timeoutError => 'Tiempo de espera agotado';

  @override
  String get unknownError => 'Error desconocido';

  @override
  String get validationError => 'Error de validación';

  // Success Messages
  @override
  String get assetCreated => 'Activo creado exitosamente';

  @override
  String get assetUpdated => 'Activo actualizado exitosamente';

  @override
  String get assetDeleted => 'Activo eliminado exitosamente';

  @override
  String get assetAssigned => 'Activo asignado exitosamente';

  @override
  String get assetUnassigned => 'Activo desasignado exitosamente';

  // Dialogs
  @override
  String get deleteConfirmation => '¿Está seguro de que desea eliminar este elemento?';

  @override
  String deleteAssetConfirmation(String assetTag) {
    return '¿Está seguro de que desea eliminar el activo $assetTag?';
  }

  @override
  String get assignAssetTitle => 'Asignar Activo';

  @override
  String get selectEmployee => 'Seleccionar Empleado';

  @override
  String assignAssetConfirmation(String assetTag, String employee) {
    return '¿Asignar el activo $assetTag a $employee?';
  }

  @override
  String unassignAssetConfirmation(String assetTag) {
    return '¿Desasignar el activo $assetTag?';
  }

  // Date Formatting
  @override
  String formatDate(DateTime date) {
    return intl.DateFormat.yMd('es').format(date);
  }

  @override
  String formatDateTime(DateTime dateTime) {
    return intl.DateFormat.yMd('es').add_jm().format(dateTime);
  }

  @override
  String get today => 'Hoy';

  @override
  String get yesterday => 'Ayer';

  @override
  String get tomorrow => 'Mañana';

  @override
  String daysAgo(int days) {
    return 'hace $days días';
  }

  @override
  String daysFromNow(int days) {
    return 'en $days días';
  }

  // Warranty
  @override
  String get warrantyValid => 'Garantía Válida';

  @override
  String get warrantyExpired => 'Garantía Vencida';

  @override
  String get warrantyExpiringSoon => 'Garantía por Vencer';

  @override
  String warrantyExpiresIn(int days) {
    return 'La garantía vence en $days días';
  }

  @override
  String warrantyExpiredSince(int days) {
    return 'La garantía venció hace $days días';
  }

  // Search and Filter
  @override
  String get searchAssets => 'Buscar activos...';

  @override
  String get filterByType => 'Filtrar por Tipo';

  @override
  String get filterByStatus => 'Filtrar por Estado';

  @override
  String get filterByLocation => 'Filtrar por Ubicación';

  @override
  String get filterByEmployee => 'Filtrar por Empleado';

  @override
  String get clearFilters => 'Limpiar Filtros';

  @override
  String get sortBy => 'Ordenar por';

  @override
  String get sortByDate => 'Ordenar por Fecha';

  @override
  String get sortByName => 'Ordenar por Nombre';

  @override
  String get sortByStatus => 'Ordenar por Estado';

  @override
  String get ascending => 'Ascendente';

  @override
  String get descending => 'Descendente';

  // Pagination
  @override
  String get itemsPerPage => 'Elementos por página';

  @override
  String get page => 'Página';

  @override
  String get ofText => 'de';

  @override
  String showingResults(int start, int end, int total) {
    return 'Mostrando $start-$end de $total resultados';
  }

  // Export/Import
  @override
  String get exportData => 'Exportar Datos';

  @override
  String get importData => 'Importar Datos';

  @override
  String get exportToCsv => 'Exportar a CSV';

  @override
  String get exportToPdf => 'Exportar a PDF';

  @override
  String get exportToExcel => 'Exportar a Excel';

  @override
  String get selectFile => 'Seleccionar Archivo';

  @override
  String get uploadFile => 'Subir Archivo';

  @override
  String get downloadTemplate => 'Descargar Plantilla';

  // Notifications
  @override
  String get notifications => 'Notificaciones';

  @override
  String get markAsRead => 'Marcar como Leído';

  @override
  String get markAllAsRead => 'Marcar Todo como Leído';

  @override
  String get noNotifications => 'No hay notificaciones';

  @override
  String assetAssignedNotification(String assetTag) {
    return 'El activo $assetTag ha sido asignado a usted';
  }

  @override
  String assetUnassignedNotification(String assetTag) {
    return 'El activo $assetTag ha sido desasignado de usted';
  }

  @override
  String warrantyExpiringNotification(String assetTag, int days) {
    return 'La garantía del activo $assetTag vence en $days días';
  }

  @override
  String maintenanceRequiredNotification(String assetTag) {
    return 'El activo $assetTag requiere mantenimiento';
  }

  // Offline
  @override
  String get offlineMode => 'Modo Sin Conexión';

  @override
  String get syncData => 'Sincronizar Datos';

  @override
  String get lastSync => 'Última Sincronización';

  @override
  String get syncFailed => 'Sincronización Fallida';

  @override
  String get syncInProgress => 'Sincronizando...';

  @override
  String get dataOutOfSync => 'Datos desincronizados';

  @override
  String get workingOffline => 'Trabajando sin conexión';

  // Permissions
  @override
  String get permissions => 'Permisos';

  @override
  String get accessDenied => 'Acceso Denegado';

  @override
  String get insufficientPermissions => 'Permisos Insuficientes';

  @override
  String get requestPermission => 'Solicitar Permiso';

  @override
  String get viewAssets => 'Ver Activos';

  @override
  String get createAssets => 'Crear Activos';

  @override
  String get editAssets => 'Editar Activos';

  @override
  String get deleteAssets => 'Eliminar Activos';

  @override
  String get assignAssets => 'Asignar Activos';

  @override
  String get manageAssets => 'Gestionar Activos';

  @override
  String get adminAccess => 'Acceso de Administrador';

  // Forms
  @override
  String get requiredField => 'Campo obligatorio';

  @override
  String get optionalField => 'Campo opcional';

  @override
  String get selectOption => 'Seleccionar una opción';

  @override
  String get enterValue => 'Ingrese valor';

  @override
  String get chooseDate => 'Elegir fecha';

  @override
  String get uploadImage => 'Subir Imagen';

  @override
  String get removeImage => 'Quitar Imagen';

  @override
  String get addSpecification => 'Agregar Especificación';

  @override
  String get removeSpecification => 'Quitar Especificación';

  // Camera Specifications
  @override
  String get resolution => 'Resolución';

  @override
  String get lensType => 'Tipo de Lente';

  @override
  String get batteryLife => 'Duración de Batería';

  @override
  String get storageCapacity => 'Capacidad de Almacenamiento';

  @override
  String get connectivity => 'Conectividad';

  @override
  String get features => 'Características';

  // Common Specifications
  @override
  String get processor => 'Procesador';

  @override
  String get memory => 'Memoria';

  @override
  String get storage => 'Almacenamiento';

  @override
  String get screenSize => 'Tamaño de Pantalla';

  @override
  String get operatingSystem => 'Sistema Operativo';

  @override
  String get ports => 'Puertos';

  @override
  String get wireless => 'Inalámbrico';
}
