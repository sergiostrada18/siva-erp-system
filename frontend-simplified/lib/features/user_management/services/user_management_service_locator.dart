// 🏗️ Clean Architecture - User Management Module
// 📁 Service Locator - Dependency Injection

import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../../core/config/environment_config.dart';

// Domain layer
import '../domain/repositories/user_repository.dart';
import '../domain/usecases/get_all_users.dart';
import '../domain/usecases/create_user.dart';
import '../domain/usecases/update_user.dart';
import '../domain/usecases/delete_user.dart';
import '../domain/usecases/change_password.dart';
import '../domain/usecases/search_users.dart';

// Data layer
import '../data/repositories/user_repository_impl.dart';
import '../data/datasources/user_remote_data_source.dart';
import '../data/datasources/user_remote_data_source_impl.dart';

// Presentation layer
import '../presentation/bloc/user_management_cubit.dart';

/// Service Locator para el módulo de gestión de usuarios
class UserManagementServiceLocator {
  static final GetIt _getIt = GetIt.instance;

  /// Inicializa todas las dependencias del módulo
  static Future<void> init() async {
    // External dependencies
    if (!_getIt.isRegistered<http.Client>()) {
      _getIt.registerLazySingleton<http.Client>(() => http.Client());
    }
    
    if (!_getIt.isRegistered<Connectivity>()) {
      _getIt.registerLazySingleton<Connectivity>(() => Connectivity());
    }

    // Data sources
    _getIt.registerLazySingleton<UserRemoteDataSource>(
      () => UserRemoteDataSourceImpl(
        client: _getIt<http.Client>(),
        baseUrl: EnvironmentConfig.apiUrl,
      ),
    );

    // Repositories
    _getIt.registerLazySingleton<UserRepository>(
      () => UserRepositoryImpl(
        remoteDataSource: _getIt<UserRemoteDataSource>(),
        connectivity: _getIt<Connectivity>(),
      ),
    );

    // Use cases
    _getIt.registerLazySingleton<GetAllUsers>(
      () => GetAllUsers(repository: _getIt<UserRepository>()),
    );

    _getIt.registerLazySingleton<CreateUser>(
      () => CreateUser(repository: _getIt<UserRepository>()),
    );

    _getIt.registerLazySingleton<UpdateUser>(
      () => UpdateUser(repository: _getIt<UserRepository>()),
    );

    _getIt.registerLazySingleton<DeleteUser>(
      () => DeleteUser(repository: _getIt<UserRepository>()),
    );

    _getIt.registerLazySingleton<ChangeUserPassword>(
      () => ChangeUserPassword(repository: _getIt<UserRepository>()),
    );

    _getIt.registerLazySingleton<SearchUsers>(
      () => SearchUsers(repository: _getIt<UserRepository>()),
    );

    // Presentation layer - Cubit
    _getIt.registerFactory<UserManagementCubit>(
      () => UserManagementCubit(
        getAllUsers: _getIt<GetAllUsers>(),
        createUser: _getIt<CreateUser>(),
        updateUser: _getIt<UpdateUser>(),
        deleteUser: _getIt<DeleteUser>(),
        changePassword: _getIt<ChangeUserPassword>(),
        searchUsers: _getIt<SearchUsers>(),
      ),
    );
  }

  /// Libera todos los recursos del módulo
  static Future<void> dispose() async {
    // Dispose de recursos específicos si es necesario
    _getIt<http.Client>().close();
  }

  // Getters for dependencies
  static UserRepository get userRepository => _getIt<UserRepository>();
  static UserManagementCubit get userManagementCubit => _getIt<UserManagementCubit>();
  static GetAllUsers get getAllUsers => _getIt<GetAllUsers>();
  static CreateUser get createUser => _getIt<CreateUser>();
  static UpdateUser get updateUser => _getIt<UpdateUser>();
  static DeleteUser get deleteUser => _getIt<DeleteUser>();
  static ChangeUserPassword get changePassword => _getIt<ChangeUserPassword>();
  static SearchUsers get searchUsers => _getIt<SearchUsers>();
}
