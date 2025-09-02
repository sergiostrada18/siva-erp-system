import 'package:get_it/get_it.dart';
import 'data/datasources/audit_remote_data_source.dart';
import 'data/repositories/audit_repository_impl.dart';
import 'services/automatic_audit_service.dart';

final getIt = GetIt.instance;

void setupAuditInjection() {
  // Data Sources
  getIt.registerLazySingleton<AuditRemoteDataSource>(
    () => AuditRemoteDataSource(),
  );

  // Repositories  
  getIt.registerLazySingleton<AuditRepositoryImpl>(
    () => AuditRepositoryImpl(getIt<AuditRemoteDataSource>()),
  );

  // Services
  getIt.registerLazySingleton<AutomaticAuditService>(
    () => AutomaticAuditService.instance,
  );

  print('Audit dependencies registered');
}
