import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Data Sources
import '../features/task_management/data/datasources/task_remote_datasource.dart';

// Repositories
import '../features/task_management/data/repositories/task_repository_impl.dart';
import '../features/task_management/domain/repositories/task_repository.dart';

// Use Cases
import '../features/task_management/domain/usecases/get_tasks.dart';
import '../features/task_management/domain/usecases/create_task.dart';
import '../features/task_management/domain/usecases/update_task.dart';
import '../features/task_management/domain/usecases/delete_task.dart';
import '../features/task_management/domain/usecases/complete_task.dart';
import '../features/task_management/domain/usecases/escalate_task.dart';
import '../features/task_management/domain/usecases/approve_task.dart';

// BLoC
import '../features/task_management/presentation/bloc/task_bloc.dart';

// Core
import '../core/network/api_client.dart';
import '../core/storage/local_storage.dart';

final sl = GetIt.instance;

/// Configuración de inyección de dependencias
/// Inicializa todos los servicios, repositorios, casos de uso y BLoCs
Future<void> initializeDependencies() async {
  // ============================================================================
  // Core - Servicios fundamentales
  // ============================================================================
  
  // Shared Preferences
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton(() => sharedPreferences);
  
  // Dio HTTP Client
  sl.registerLazySingleton(() => Dio()
    ..options = BaseOptions(
      baseUrl: 'http://localhost:8000/api/v1',
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    )
    ..interceptors.addAll([
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (obj) => print(obj),
      ),
      AuthInterceptor(sl()),
    ]));
  
  // API Client
  sl.registerLazySingleton<ApiClient>(() => ApiClient(sl()));
  
  // Local Storage
  sl.registerLazySingleton<LocalStorage>(() => LocalStorageImpl(sl()));

  // ============================================================================
  // Task Management Module
  // ============================================================================
  
  // Data Sources
  sl.registerLazySingleton<TaskRemoteDataSource>(
    () => TaskRemoteDataSourceImpl(sl()),
  );
  
  // Repositories
  sl.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(
      remoteDataSource: sl(),
      localStorage: sl(),
    ),
  );
  
  // Use Cases
  sl.registerLazySingleton(() => GetTasks(sl()));
  sl.registerLazySingleton(() => CreateTask(sl()));
  sl.registerLazySingleton(() => UpdateTask(sl()));
  sl.registerLazySingleton(() => DeleteTask(sl()));
  sl.registerLazySingleton(() => CompleteTask(sl()));
  sl.registerLazySingleton(() => EscalateTask(sl()));
  sl.registerLazySingleton(() => ApproveTask(sl()));
  
  // BLoC
  sl.registerFactory(() => TaskBloc(
    getTasks: sl(),
    createTask: sl(),
    updateTask: sl(),
    deleteTask: sl(),
    completeTask: sl(),
    escalateTask: sl(),
    approveTask: sl(),
  ));

  // ============================================================================
  // HSE Module (Health, Safety & Environment)
  // ============================================================================
  
  // TODO: Implementar cuando se tengan las entidades HSE definidas
  // sl.registerLazySingleton<HSERemoteDataSource>(() => HSERemoteDataSourceImpl(sl()));
  // sl.registerLazySingleton<HSERepository>(() => HSERepositoryImpl(sl()));
  // sl.registerFactory(() => HSEBloc(sl()));
}

/// Interceptor para autenticación automática
class AuthInterceptor extends Interceptor {
  final SharedPreferences sharedPreferences;
  
  AuthInterceptor(this.sharedPreferences);
  
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = sharedPreferences.getString('auth_token');
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
  
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    // Manejar errores de autenticación
    if (err.response?.statusCode == 401) {
      // Token expirado, redirigir a login
      _handleUnauthorized();
    }
    handler.next(err);
  }
  
  void _handleUnauthorized() {
    // Limpiar token y redirigir a login
    sharedPreferences.remove('auth_token');
    // TODO: Implementar navegación a login
  }
}

/// Extensiones para facilitar el acceso a dependencias
extension ServiceLocatorExtension on GetIt {
  // Task Management
  TaskBloc get taskBloc => get<TaskBloc>();
  TaskRepository get taskRepository => get<TaskRepository>();
  
  // Core Services
  ApiClient get apiClient => get<ApiClient>();
  LocalStorage get localStorage => get<LocalStorage>();
  SharedPreferences get sharedPreferences => get<SharedPreferences>();
}

/// Helper class para resetear dependencias en tests
class DependencyInjectionHelper {
  static Future<void> reset() async {
    await sl.reset();
  }
  
  static Future<void> initializeForTesting() async {
    // Configuración específica para testing
    await initializeDependencies();
    
    // Override con mocks si es necesario
    // sl.allowReassignment = true;
    // sl.registerLazySingleton<TaskRepository>(() => MockTaskRepository());
  }
}

/// Configuración de logging para debug
void setupLogging() {
  // En desarrollo, habilitar logging detallado
  if (const bool.fromEnvironment('dart.vm.product') == false) {
    print('🚀 SIVA ERP - Debug mode enabled');
    print('📡 API Base URL: ${sl<Dio>().options.baseUrl}');
  }
}

/// Verificación de salud de dependencias
Future<bool> checkDependenciesHealth() async {
  try {
    // Verificar servicios críticos
    final apiClient = sl<ApiClient>();
    final localStorage = sl<LocalStorage>();
    
    // Ping al API
    final apiHealthy = await apiClient.healthCheck();
    
    // Verificar storage local
    final storageHealthy = await localStorage.isHealthy();
    
    final allHealthy = apiHealthy && storageHealthy;
    
    if (allHealthy) {
      print('✅ All dependencies are healthy');
    } else {
      print('❌ Some dependencies are not healthy');
      print('   API: ${apiHealthy ? '✅' : '❌'}');
      print('   Storage: ${storageHealthy ? '✅' : '❌'}');
    }
    
    return allHealthy;
  } catch (e) {
    print('❌ Error checking dependencies health: $e');
    return false;
  }
}

/// Configuración específica por entorno
class EnvironmentConfig {
  static const String development = 'development';
  static const String staging = 'staging';
  static const String production = 'production';
  
  static String get current {
    return const String.fromEnvironment('ENVIRONMENT', defaultValue: development);
  }
  
  static Map<String, dynamic> get config {
    switch (current) {
      case development:
        return {
          'apiUrl': 'http://localhost:8000/api/v1',
          'enableLogging': true,
          'enableDebugTools': true,
        };
      case staging:
        return {
          'apiUrl': 'https://staging-api.sivaerp.com/api/v1',
          'enableLogging': true,
          'enableDebugTools': false,
        };
      case production:
        return {
          'apiUrl': 'https://api.sivaerp.com/api/v1',
          'enableLogging': false,
          'enableDebugTools': false,
        };
      default:
        return {
          'apiUrl': 'http://localhost:8000/api/v1',
          'enableLogging': true,
          'enableDebugTools': true,
        };
    }
  }
}

/// Inicialización completa de la aplicación
Future<void> initializeApp() async {
  print('🏗️  Initializing SIVA ERP Application...');
  
  try {
    // 1. Configurar dependencias
    await initializeDependencies();
    print('✅ Dependencies initialized');
    
    // 2. Configurar logging
    setupLogging();
    print('✅ Logging configured');
    
    // 3. Verificar salud del sistema
    final healthy = await checkDependenciesHealth();
    if (!healthy) {
      print('⚠️  Warning: Some dependencies are not healthy');
    }
    
    print('🎉 SIVA ERP Application initialized successfully!');
    
  } catch (e, stackTrace) {
    print('❌ Error initializing application: $e');
    print('Stack trace: $stackTrace');
    rethrow;
  }
}
