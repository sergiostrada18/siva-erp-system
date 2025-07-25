import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;

// Domain
import 'domain/repositories/custody_repository.dart';
import 'domain/usecases/get_custodies.dart';
import 'domain/usecases/create_custody.dart';
import 'domain/usecases/return_custody.dart';

// Data
import 'data/repositories/custody_repository_impl.dart';
import 'data/datasources/custody_remote_data_source.dart';
import 'data/datasources/custody_remote_data_source_impl.dart';

// Presentation
import 'presentation/bloc/custody_bloc.dart';

final sl = GetIt.instance;

void initCustodyDependencies() {
  // Data sources
  sl.registerLazySingleton<CustodyRemoteDataSource>(
    () => CustodyRemoteDataSourceImpl(
      client: sl<http.Client>(),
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
  sl.registerLazySingleton(() => CreateCustody(sl()));
  sl.registerLazySingleton(() => ReturnCustody(sl()));

  // BLoC
  sl.registerFactory(
    () => CustodyBloc(),
  );

  // Core dependencies (if not already registered)
  if (!sl.isRegistered<http.Client>()) {
    sl.registerLazySingleton(() => http.Client());
  }
}
