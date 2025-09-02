/// 🏗️ CLEAN ARCHITECTURE - Dependency Injection Configuration
/// 📋 Configuración de Get_it para inyección de dependencias
/// 
/// Este archivo centraliza la configuración de todas las dependencias
/// siguiendo los principios de Clean Architecture y SOLID.

import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dio/dio.dart';

// Core Services
import 'core/network/api_client.dart';
import 'core/storage/local_storage.dart';
import 'core/network/dio_client.dart';

// Task Management Module
import 'features/task_management/data/datasources/task_remote_datasource.dart';
import 'features/task_management/data/datasources/task_local_datasource.dart';
import 'features/task_management/data/repositories/task_repository_impl.dart';
import 'features/task_management/domain/repositories/task_repository.dart';
import 'features/task_management/domain/usecases/get_tasks.dart';
import 'features/task_management/domain/usecases/create_task.dart';
import 'features/task_management/domain/usecases/update_task.dart';
import 'features/task_management/domain/usecases/delete_task.dart';
import 'features/task_management/presentation/bloc/task_bloc.dart';

// HSE Module
import 'features/hse/data/datasources/hse_remote_datasource.dart';
import 'features/hse/data/datasources/hse_local_datasource.dart';
import 'features/hse/data/repositories/hse_repository_impl.dart';
import 'features/hse/domain/repositories/hse_repository.dart';
import 'features/hse/domain/usecases/get_safety_incidents.dart';
import 'features/hse/domain/usecases/create_safety_incident.dart';
import 'features/hse/domain/usecases/get_ppe_assignments.dart';
import 'features/hse/domain/usecases/create_ppe_assignment.dart';
import 'features/hse/domain/usecases/get_safety_trainings.dart';
import 'features/hse/domain/usecases/create_safety_training.dart';
import 'features/hse/presentation/bloc/hse_bloc.dart';

// Authentication Module (if exists)
import 'features/authentication/data/datasources/auth_remote_datasource.dart';
import 'features/authentication/data/datasources/auth_local_datasource.dart';
import 'features/authentication/data/repositories/auth_repository_impl.dart';
import 'features/authentication/domain/repositories/auth_repository.dart';
import 'features/authentication/domain/usecases/login.dart';
import 'features/authentication/domain/usecases/logout.dart';
import 'features/authentication/domain/usecases/get_current_user.dart';
import 'features/authentication/presentation/bloc/auth_bloc.dart';

/// Instancia global de GetIt para inyección de dependencias
final GetIt sl = GetIt.instance;

/// Inicializa todas las dependencias de la aplicación
/// 
/// Debe ser llamado en main() antes de inicializar la app
Future<void> initializeDependencies() async {
  // ========================================
  // DEPENDENCIAS EXTERNAS
  // ========================================
  
  // SharedPreferences para almacenamiento local
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);

  // Dio para peticiones HTTP
  sl.registerLazySingleton<Dio>(() => Dio(BaseOptions(
    baseUrl: 'http://localhost:8000/api/v1',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    sendTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  )));

  // ========================================
  // SERVICIOS CORE
  // ========================================

  // Cliente HTTP personalizado
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(dio: sl<Dio>()),
  );

  // Almacenamiento local
  sl.registerLazySingleton<LocalStorage>(
    () => LocalStorageImpl(sharedPreferences: sl<SharedPreferences>()),
  );

  // Cliente Dio configurado
  sl.registerLazySingleton<DioClient>(
    () => DioClient(
      dio: sl<Dio>(),
      localStorage: sl<LocalStorage>(),
    ),
  );

  // ========================================
  // MÓDULO DE AUTENTICACIÓN
  // ========================================

  // Data Sources
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );

  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(localStorage: sl<LocalStorage>()),
  );

  // Repository
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      localDataSource: sl<AuthLocalDataSource>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton<Login>(
    () => Login(repository: sl<AuthRepository>()),
  );

  sl.registerLazySingleton<Logout>(
    () => Logout(repository: sl<AuthRepository>()),
  );

  sl.registerLazySingleton<GetCurrentUser>(
    () => GetCurrentUser(repository: sl<AuthRepository>()),
  );

  // BLoC
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      login: sl<Login>(),
      logout: sl<Logout>(),
      getCurrentUser: sl<GetCurrentUser>(),
    ),
  );

  // ========================================
  // MÓDULO DE GESTIÓN DE TAREAS
  // ========================================

  // Data Sources
  sl.registerLazySingleton<TaskRemoteDataSource>(
    () => TaskRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );

  sl.registerLazySingleton<TaskLocalDataSource>(
    () => TaskLocalDataSourceImpl(localStorage: sl<LocalStorage>()),
  );

  // Repository
  sl.registerLazySingleton<TaskRepository>(
    () => TaskRepositoryImpl(
      remoteDataSource: sl<TaskRemoteDataSource>(),
      localDataSource: sl<TaskLocalDataSource>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton<GetTasks>(
    () => GetTasks(repository: sl<TaskRepository>()),
  );

  sl.registerLazySingleton<CreateTask>(
    () => CreateTask(repository: sl<TaskRepository>()),
  );

  sl.registerLazySingleton<UpdateTask>(
    () => UpdateTask(repository: sl<TaskRepository>()),
  );

  sl.registerLazySingleton<DeleteTask>(
    () => DeleteTask(repository: sl<TaskRepository>()),
  );

  // BLoC
  sl.registerFactory<TaskBloc>(
    () => TaskBloc(taskRepository: sl<TaskRepository>()),
  );

  // ========================================
  // MÓDULO HSE (Health, Safety & Environment)
  // ========================================

  // Data Sources
  sl.registerLazySingleton<HSERemoteDataSource>(
    () => HSERemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );

  sl.registerLazySingleton<HSELocalDataSource>(
    () => HSELocalDataSourceImpl(localStorage: sl<LocalStorage>()),
  );

  // Repository
  sl.registerLazySingleton<HSERepository>(
    () => HSERepositoryImpl(
      remoteDataSource: sl<HSERemoteDataSource>(),
      localDataSource: sl<HSELocalDataSource>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton<GetSafetyIncidents>(
    () => GetSafetyIncidents(repository: sl<HSERepository>()),
  );

  sl.registerLazySingleton<CreateSafetyIncident>(
    () => CreateSafetyIncident(repository: sl<HSERepository>()),
  );

  sl.registerLazySingleton<GetPPEAssignments>(
    () => GetPPEAssignments(repository: sl<HSERepository>()),
  );

  sl.registerLazySingleton<CreatePPEAssignment>(
    () => CreatePPEAssignment(repository: sl<HSERepository>()),
  );

  sl.registerLazySingleton<GetSafetyTrainings>(
    () => GetSafetyTrainings(repository: sl<HSERepository>()),
  );

  sl.registerLazySingleton<CreateSafetyTraining>(
    () => CreateSafetyTraining(repository: sl<HSERepository>()),
  );

  // BLoC
  sl.registerFactory<HSEBloc>(
    () => HSEBloc(
      getSafetyIncidents: sl<GetSafetyIncidents>(),
      createSafetyIncident: sl<CreateSafetyIncident>(),
      getPPEAssignments: sl<GetPPEAssignments>(),
      createPPEAssignment: sl<CreatePPEAssignment>(),
      getSafetyTrainings: sl<GetSafetyTrainings>(),
      createSafetyTraining: sl<CreateSafetyTraining>(),
    ),
  );
}

/// Reinicia todas las dependencias (útil para testing)
Future<void> resetDependencies() async {
  await sl.reset();
  await initializeDependencies();
}

/// Obtiene una dependencia del contenedor
T getDependency<T extends Object>() {
  return sl.get<T>();
}

/// Verifica si una dependencia está registrada
bool isDependencyRegistered<T extends Object>() {
  return sl.isRegistered<T>();
}

/// Configuración de dependencias para testing
Future<void> initializeTestDependencies() async {
  // Limpiar dependencias existentes
  await sl.reset();

  // Mock SharedPreferences
  final mockSharedPreferences = MockSharedPreferences();
  sl.registerLazySingleton<SharedPreferences>(() => mockSharedPreferences);

  // Mock Dio
  final mockDio = MockDio();
  sl.registerLazySingleton<Dio>(() => mockDio);

  // Continuar con el resto de inicialización...
  await initializeDependencies();
}

/// Clase mock para SharedPreferences (solo para testing)
class MockSharedPreferences implements SharedPreferences {
  final Map<String, dynamic> _storage = {};

  @override
  Future<bool> setBool(String key, bool value) async {
    _storage[key] = value;
    return true;
  }

  @override
  bool? getBool(String key) => _storage[key] as bool?;

  @override
  Future<bool> setString(String key, String value) async {
    _storage[key] = value;
    return true;
  }

  @override
  String? getString(String key) => _storage[key] as String?;

  @override
  Future<bool> setInt(String key, int value) async {
    _storage[key] = value;
    return true;
  }

  @override
  int? getInt(String key) => _storage[key] as int?;

  @override
  Future<bool> setDouble(String key, double value) async {
    _storage[key] = value;
    return true;
  }

  @override
  double? getDouble(String key) => _storage[key] as double?;

  @override
  Future<bool> setStringList(String key, List<String> value) async {
    _storage[key] = value;
    return true;
  }

  @override
  List<String>? getStringList(String key) => _storage[key] as List<String>?;

  @override
  Future<bool> remove(String key) async {
    _storage.remove(key);
    return true;
  }

  @override
  Future<bool> clear() async {
    _storage.clear();
    return true;
  }

  @override
  Set<String> getKeys() => _storage.keys.toSet();

  @override
  bool containsKey(String key) => _storage.containsKey(key);

  @override
  Future<void> reload() async {}
}

/// Clase mock para Dio (solo para testing)
class MockDio implements Dio {
  @override
  BaseOptions options = BaseOptions();

  @override
  Interceptors get interceptors => Interceptors();

  @override
  HttpClientAdapter get httpClientAdapter => throw UnimplementedError();

  @override
  set httpClientAdapter(HttpClientAdapter adapter) {}

  @override
  Transformer get transformer => throw UnimplementedError();

  @override
  set transformer(Transformer transformer) {}

  @override
  void close({bool force = false}) {}

  // Implementar otros métodos necesarios...
  @override
  Future<Response<T>> delete<T>(String path, {Object? data, Map<String, dynamic>? queryParameters, Options? options, CancelToken? cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Response<T>> download<T>(String urlPath, savePath, {ProgressCallback? onReceiveProgress, Map<String, dynamic>? queryParameters, CancelToken? cancelToken, bool deleteOnError = true, String lengthHeader = Headers.contentLengthHeader, Object? data, Options? options}) {
    throw UnimplementedError();
  }

  @override
  Future<Response<T>> fetch<T>(RequestOptions requestOptions) {
    throw UnimplementedError();
  }

  @override
  Future<Response<T>> get<T>(String path, {Object? data, Map<String, dynamic>? queryParameters, Options? options, CancelToken? cancelToken, ProgressCallback? onReceiveProgress}) {
    throw UnimplementedError();
  }

  @override
  Future<Response<T>> head<T>(String path, {Object? data, Map<String, dynamic>? queryParameters, Options? options, CancelToken? cancelToken}) {
    throw UnimplementedError();
  }

  @override
  Future<Response<T>> patch<T>(String path, {Object? data, Map<String, dynamic>? queryParameters, Options? options, CancelToken? cancelToken, ProgressCallback? onSendProgress, ProgressCallback? onReceiveProgress}) {
    throw UnimplementedError();
  }

  @override
  Future<Response<T>> post<T>(String path, {Object? data, Map<String, dynamic>? queryParameters, Options? options, CancelToken? cancelToken, ProgressCallback? onSendProgress, ProgressCallback? onReceiveProgress}) {
    throw UnimplementedError();
  }

  @override
  Future<Response<T>> put<T>(String path, {Object? data, Map<String, dynamic>? queryParameters, Options? options, CancelToken? cancelToken, ProgressCallback? onSendProgress, ProgressCallback? onReceiveProgress}) {
    throw UnimplementedError();
  }

  @override
  Future<Response<T>> request<T>(String path, {Object? data, Map<String, dynamic>? queryParameters, CancelToken? cancelToken, Options? options, ProgressCallback? onSendProgress, ProgressCallback? onReceiveProgress}) {
    throw UnimplementedError();
  }
}
