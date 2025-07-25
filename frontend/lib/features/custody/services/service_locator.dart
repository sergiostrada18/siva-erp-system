import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

// Domain
import '../domain/repositories/custody_repository.dart';
import '../domain/usecases/get_custodies.dart';
import '../domain/usecases/create_custody.dart' as usecase;
import '../domain/usecases/return_custody.dart' as usecase;
import '../domain/usecases/get_active_custodies_by_employee.dart';
import '../domain/usecases/check_asset_in_custody.dart';
import '../domain/usecases/get_custody_stats.dart';

// Data
import '../data/repositories/custody_repository_impl.dart';
import '../data/datasources/custody_remote_data_source.dart';
import '../data/datasources/custody_remote_data_source_impl.dart';

// Presentation
import '../presentation/bloc/custody_bloc.dart';

final sl = GetIt.instance;

/// Inicializa todas las dependencias del módulo de Custody
Future<void> initCustodyDependencies() async {
  // External
  if (!sl.isRegistered<http.Client>()) {
    sl.registerLazySingleton<http.Client>(() => http.Client());
  }

  // Data sources
  sl.registerLazySingleton<CustodyRemoteDataSource>(
    () => CustodyRemoteDataSourceImpl(
      client: sl(),
      baseUrl: 'http://localhost:8000/api/v1',
    ),
  );

  // Repository
  sl.registerLazySingleton<CustodyRepository>(
    () => CustodyRepositoryImpl(
      remoteDataSource: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetCustodies(sl()));
  sl.registerLazySingleton(() => usecase.CreateCustody(sl()));
  sl.registerLazySingleton(() => usecase.ReturnCustody(sl()));
  sl.registerLazySingleton(() => GetActiveCustodiesByEmployee(sl()));
  sl.registerLazySingleton(() => CheckAssetInCustody(sl()));
  sl.registerLazySingleton(() => GetCustodyStats(sl()));

  // BLoC
  sl.registerFactory(() => CustodyBloc(
    getCustodies: sl(),
    createCustody: sl(),
    returnCustody: sl(),
    getActiveCustodiesByEmployee: sl(),
    checkAssetInCustody: sl(),
    getCustodyStats: sl(),
  ));
}

/// Limpia todas las dependencias del módulo (útil para testing)
void resetCustodyDependencies() {
  sl.unregister<CustodyBloc>();
  sl.unregister<GetCustodies>();
  sl.unregister<usecase.CreateCustody>();
  sl.unregister<usecase.ReturnCustody>();
  sl.unregister<GetActiveCustodiesByEmployee>();
  sl.unregister<CheckAssetInCustody>();
  sl.unregister<GetCustodyStats>();
  sl.unregister<CustodyRepository>();
  sl.unregister<CustodyRemoteDataSource>();
}
