import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// Core
import 'core/router/app_router.dart';

// Task Management - Clean Architecture BLoC
import 'features/task_management/presentation/bloc/task_bloc.dart';
import 'features/task_management/data/repositories/task_repository_impl.dart';
import 'features/task_management/data/datasources/task_remote_data_source.dart';

// Providers
import 'providers/auth_provider.dart';
import 'providers/employee_provider.dart';
import 'providers/asset_provider.dart';
import 'providers/asset_photo_provider.dart';
import 'providers/custody_provider.dart';
import 'providers/inventory_provider.dart';
import 'providers/procurement_provider.dart';
import 'providers/reports_provider.dart';
import 'providers/it_provider.dart';
import 'providers/audit_provider.dart';
import 'providers/attendance_provider.dart';
import 'providers/file_provider.dart';
import 'providers/bonus_provider.dart';
import 'providers/overtime_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/lifting_provider.dart';
import 'providers/logistics_provider.dart';
import 'providers/maintenance_provider.dart';
import 'services/logistics_service.dart';
import 'features/logistics/presentation/bloc/logistics_asset_bloc.dart';
import 'features/logistics/presentation/bloc/fuel_request_bloc.dart';
import 'features/custody/presentation/bloc/custody_bloc.dart';
import 'features/logistics/data/repositories/logistics_asset_repository_impl.dart';
import 'features/logistics/data/datasources/logistics_asset_remote_datasource_impl.dart';
import 'services/api_service.dart';
import 'features/it_management/services/service_locator.dart' as it_locator;
import 'features/it_management/presentation/bloc/it_ticket_cubit.dart';
// User Management Module imports
import 'features/user_management/services/user_management_service_locator.dart' as user_locator;
import 'features/user_management/presentation/bloc/user_management_cubit.dart';
// Construction module imports - Temporarily commented out
// import 'features/construction/presentation/bloc/project_bloc.dart';
// import 'features/construction/presentation/bloc/supervisor_bloc.dart';
// import 'features/construction/presentation/bloc/task_bloc.dart';
// import 'features/construction/data/repositories/mock_project_repository.dart';
// import 'features/construction/data/repositories/mock_supervisor_repository.dart';
// import 'features/construction/data/repositories/mock_task_repository.dart';
// import 'features/construction/domain/usecases/create_project.dart';
// import 'features/construction/domain/usecases/get_all_projects.dart';
// import 'features/construction/domain/usecases/get_project_by_id.dart';
// import 'features/construction/domain/usecases/search_projects.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar servicios del módulo IT
  await it_locator.ITServiceLocator.init();
  
  // Inicializar servicios del módulo User Management
  await user_locator.UserManagementServiceLocator.init();
  
  // Inicializar inyección de dependencias
  // await di.init();
  
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late AuthProvider _authProvider;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider();
    _authProvider.initializeAuth();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _authProvider),
        ChangeNotifierProvider(create: (_) => EmployeeProvider()),
        ChangeNotifierProvider(create: (_) => AssetProvider()),
        ChangeNotifierProvider(create: (_) => AssetPhotoProvider()),
        ChangeNotifierProvider(create: (_) => CustodyProvider()),
        ChangeNotifierProvider(create: (_) => InventoryProvider()),
        ChangeNotifierProvider(create: (_) => ProcurementProvider()),
        ChangeNotifierProvider(create: (_) => ReportsProvider()),
        ChangeNotifierProvider(create: (_) => ITProvider()),
        ChangeNotifierProvider(create: (_) => AuditProvider()),
        ChangeNotifierProvider(create: (_) => AttendanceProvider()),
        ChangeNotifierProvider(create: (_) => FileProvider()),
        ChangeNotifierProvider(create: (_) => BonusProvider()),
        ChangeNotifierProvider(create: (_) => OvertimeProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => LiftingProvider()),
        ChangeNotifierProvider(create: (_) => LogisticsProvider(LogisticsService())),
        ChangeNotifierProvider(create: (_) => MaintenanceProvider()),
      ],
      child: MultiBlocProvider(
        providers: [
          // Task Management - Clean Architecture BLoC
          BlocProvider<TaskBloc>(
            create: (context) => TaskBloc(
              taskRepository: TaskRepositoryImpl(
                remoteDataSource: TaskRemoteDataSourceImpl(),
              ),
            ),
          ),
          BlocProvider<LogisticsAssetBloc>(
            create: (context) => LogisticsAssetBloc(
              LogisticsAssetRepositoryImpl(
                LogisticsAssetRemoteDataSourceImpl(
                  ApiService(),
                ),
              ),
            ),
          ),
          BlocProvider<FuelRequestBloc>(
            create: (context) => FuelRequestBloc(),
          ),
          BlocProvider<CustodyBloc>(
            create: (context) => CustodyBloc.legacy(apiService: ApiService()),
          ),
          // IT Management Module Provider
          BlocProvider<ITTicketCubit>(
            create: (context) => it_locator.ITServiceLocator.itTicketCubit,
          ),
          // User Management Module Provider
          BlocProvider<UserManagementCubit>(
            create: (context) => user_locator.UserManagementServiceLocator.userManagementCubit,
          ),
        ],
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            return MaterialApp.router(
              title: 'SIVA ERP',
              theme: ThemeData(
                primarySwatch: Colors.blue,
                useMaterial3: true,
                scaffoldBackgroundColor: const Color(0xFFF8FAFC),
              ),
              routerConfig: AppRouter.createRouter(authProvider),
            );
          },
        ),
      ),
    );
  }
}
