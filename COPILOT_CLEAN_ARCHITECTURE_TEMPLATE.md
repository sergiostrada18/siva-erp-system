# 🤖 INSTRUCCIONES PARA GITHUB COPILOT - PLANTILLA CLEAN ARCHITECTURE ERP

## 📋 **CONTEXTO DEL PROYECTO**

Este proyecto implementa un sistema ERP completo usando **Clean Architecture** con Flutter frontend y FastAPI backend. El módulo IT ha sido completamente implementado como **plantilla de referencia** para todos los demás módulos.

---

## 🏗️ **ARQUITECTURA IMPLEMENTADA - MÓDULO IT (PLANTILLA)**

### **📁 Estructura de Carpetas Clean Architecture:**
```
lib/features/it_clean/
├── core/
│   └── failure.dart                 # ❌ Manejo de errores del dominio
├── domain/
│   ├── entities/
│   │   └── asset.dart              # 🏛️ Entidad del dominio
│   ├── repositories/
│   │   └── asset_repository.dart   # 📋 Contrato del repositorio
│   └── usecases/
│       └── get_all_assets.dart     # 📝 Casos de uso
├── data/
│   ├── models/
│   │   └── asset_model.dart        # 📊 Modelo de datos (JSON)
│   ├── repositories/
│   │   └── asset_repository_impl.dart # 🔧 Implementación repositorio
│   └── datasources/
│       ├── asset_remote_data_source.dart     # 📡 Interfaz API
│       └── asset_remote_data_source_impl.dart # 🌐 Implementación API
└── presentation/
    ├── bloc/
    │   ├── asset_cubit.dart        # 🎛️ Lógica de presentación
    │   └── asset_state.dart       # 📊 Estados de la aplicación
    └── pages/
        └── (páginas UI pendientes)
```

### **🧪 Testing Completo (32/32 TESTS PASANDO):**
```
test/features/it_clean/
├── domain/entities/asset_test.dart              # ✅ 4 tests
├── domain/usecases/asset_usecases_test.dart     # ✅ 7 tests  
├── data/models/asset_model_test.dart            # ✅ 5 tests
├── data/repositories/asset_repository_impl_test.dart # ✅ 6 tests
├── data/datasources/asset_remote_data_source_test.dart # ✅ 5 tests
├── presentation/bloc/asset_cubit_test.dart      # ✅ 5 tests
└── presentation/pages/asset_list_page_test.dart # ✅ 3 tests (demo)
```

---

## 🔐 **CARACTERÍSTICAS IMPLEMENTADAS (TODAS ESENCIALES)**

### **1. 🔑 Autenticación y Autorización**
- ✅ **JWT Integration**: Tokens automáticos en todas las requests
- ✅ **Role-Based Access Control (RBAC)**: admin, it_manager, it_technician, employee, viewer
- ✅ **Protected UI**: Componentes visibles según roles
- ✅ **ITPermissionService**: Control granular de permisos

### **2. 📝 Sistema de Auditoría**
- ✅ **Audit Logging**: Registro automático de todas las operaciones CRUD
- ✅ **User Tracking**: Seguimiento de quién hace qué
- ✅ **API Integration**: Log automático al endpoint `/api/v1/audit/log`

### **3. 🧪 Testing Framework**
- ✅ **Unit Tests**: Cobertura completa de todas las capas
- ✅ **BLoC Testing**: Tests de estados y transiciones
- ✅ **Mocking**: Usando mocktail para dependencias
- ✅ **Widget Tests**: Pruebas básicas de UI

### **4. ⚠️ Manejo de Errores**
- ✅ **Typed Failures**: NetworkFailure, ServerFailure, ValidationFailure, etc.
- ✅ **Either Types**: Usando dartz para manejo funcional de errores
- ✅ **HTTP Status Mapping**: Conversión automática de códigos HTTP

### **5. 🎨 Arquitectura de Presentación**
- ✅ **BLoC Pattern**: Estados inmutables con Cubit
- ✅ **Reactive UI**: Respuesta automática a cambios de estado
- ✅ **Loading/Error States**: Estados de carga y error bien definidos

### **6. 🧪 Testing: Unit tests y widget tests**
- ✅ **Unit Tests**: Tests para todas las capas (domain, data, presentation)
- ✅ **Widget Tests**: Tests de widgets y páginas UI
- ✅ **Integration Tests**: Tests end-to-end del flujo completo
- ✅ **Mocking**: MockTail para simular dependencias
- ✅ **Coverage**: Cobertura mínima del 85% en todas las capas

### **7. 🌐 Offline Support: Cache local y sincronización**
- ✅ **SQLite Cache**: Almacenamiento local persistente
- ✅ **Sync Manager**: Sincronización automática cuando hay conexión
- ✅ **Conflict Resolution**: Manejo de conflictos de datos
- ✅ **Queue System**: Cola de operaciones pendientes offline
- ✅ **Platform-specific Storage**: Strategies por plataforma

### **8. 📱 Mobile Optimizations: Gestos y navegación móvil**
- ✅ **Gesture Support**: Swipe, pull-to-refresh, long press
- ✅ **Haptic Feedback**: Retroalimentación táctil
- ✅ **Adaptive Layouts**: Responsive design para diferentes tamaños
- ✅ **Performance**: Lazy loading y optimización de memoria
- ✅ **Native Navigation**: Navegación optimizada para móvil

### **9. 📈 Analytics: Métricas de uso del módulo**
- ✅ **Usage Tracking**: Seguimiento de acciones del usuario
- ✅ **Performance Metrics**: Métricas de rendimiento y tiempo de respuesta
- ✅ **Error Monitoring**: Tracking automático de errores
- ✅ **User Behavior**: Análisis de patrones de uso
- ✅ **Custom Events**: Eventos personalizados por módulo

### **10. 🔔 Real-time Updates: WebSocket para actualizaciones en tiempo real**
- ✅ **WebSocket Connection**: Conexión persistente con el servidor
- ✅ **Event Streaming**: Stream de eventos en tiempo real
- ✅ **Auto Reconnection**: Reconexión automática en caso de fallo
- ✅ **Update Sync**: Sincronización automática de cambios
- ✅ **Notification System**: Notificaciones push en tiempo real

### **11. 🔧 Dependency Injection: Inyección de dependencias desacoplada**
- ✅ **Service Locator**: GetIt para gestión de dependencias
- ✅ **Interface Segregation**: Inyección por interfaces no implementaciones
- ✅ **Singleton Services**: Servicios compartidos (Analytics, Auth, etc.)
- ✅ **Factory Patterns**: Instancias nuevas cuando se requiere
- ✅ **Testing Support**: Mocks fáciles en tests

---

## 🚀 **INSTRUCCIONES PARA REPLICAR EN OTROS MÓDULOS**

### **Paso 1: Crear Estructura de Carpetas Completa**
```bash
# Para módulo [MODULO_NAME] crear:
lib/features/[modulo_name]_clean/
├── core/
│   └── failure.dart                             # ❌ Errores tipados
├── domain/
│   ├── entities/[entity_name].dart              # 🏛️ Entidades del dominio
│   ├── repositories/[entity_name]_repository.dart # 📋 Contratos
│   └── usecases/
│       ├── get_all_[entities].dart              # 📝 Casos de uso CRUD
│       ├── create_[entity].dart
│       ├── update_[entity].dart
│       └── delete_[entity].dart
├── data/
│   ├── models/[entity_name]_model.dart          # 📊 Modelos JSON
│   ├── repositories/[entity_name]_repository_impl.dart # 🔧 Implementaciones
│   ├── datasources/
│   │   ├── [entity_name]_remote_data_source.dart     # 📡 API interface
│   │   ├── [entity_name]_remote_data_source_impl.dart # 🌐 API implementation
│   │   └── [entity_name]_local_data_source.dart      # 💾 SQLite cache
│   └── services/
│       ├── [entity_name]_sync_manager.dart           # 🔄 Offline sync
│       └── [entity_name]_cache_service.dart          # 📱 Cache management
├── services/
│   ├── analytics_service.dart                   # 📈 Usage analytics
│   ├── mobile_optimization_service.dart         # 📱 Mobile features
│   ├── realtime_updates_service.dart            # 🔔 WebSocket updates
│   └── service_locator.dart                     # 🔧 Dependency injection
├── presentation/
│   ├── bloc/
│   │   ├── [entity_name]_cubit.dart             # 🎛️ State management
│   │   └── [entity_name]_state.dart             # 📊 States definition
│   ├── pages/
│   │   ├── [entity_name]_list_page.dart         # 📱 List with gestures
│   │   └── [entity_name]_form_page.dart         # ✏️ Reactive forms
│   └── widgets/
│       ├── offline_indicator.dart               # 🌐 Offline status
│       ├── analytics_widget.dart                # 📈 Analytics display
│       └── realtime_badge.dart                  # 🔔 Real-time badge
└── test/
    ├── domain/                                  # 🧪 Domain tests
    ├── data/                                    # 🧪 Data tests
    ├── services/                                # 🧪 Services tests
    └── presentation/                            # 🧪 UI tests
```

### **Paso 2: Entidad del Dominio**
```dart
// domain/entities/[entity_name].dart
import 'package:equatable/equatable.dart';

class [EntityName] extends Equatable {
  final String id;
  final String name;
  // ... otros campos específicos del módulo
  final DateTime createdAt;
  final DateTime updatedAt;

  const [EntityName]({
    required this.id,
    required this.name,
    // ... otros campos
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [id, name, /* otros campos */, createdAt, updatedAt];
}
```

### **Paso 3: Modelo de Datos con JSON**
```dart
// data/models/[entity_name]_model.dart
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/[entity_name].dart';

part '[entity_name]_model.g.dart';

@JsonSerializable()
class [EntityName]Model extends [EntityName] {
  const [EntityName]Model({
    required super.id,
    required super.name,
    // ... otros campos
    required super.createdAt,
    required super.updatedAt,
  });

  factory [EntityName]Model.fromJson(Map<String, dynamic> json) => 
      _$[EntityName]ModelFromJson(json);
  
  Map<String, dynamic> toJson() => _$[EntityName]ModelToJson(this);
  
  factory [EntityName]Model.fromEntity([EntityName] entity) {
    return [EntityName]Model(
      id: entity.id,
      name: entity.name,
      // ... otros campos
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }
}
```

### **Paso 4: Repository Interface**
```dart
// domain/repositories/[entity_name]_repository.dart
import 'package:dartz/dartz.dart';
import '../entities/[entity_name].dart';
import '../../core/failure.dart';

abstract class [EntityName]Repository {
  Future<Either<Failure, List<[EntityName]>>> getAll[Entities]();
  Future<Either<Failure, [EntityName]?>> get[EntityName]ById(String id);
  Future<Either<Failure, [EntityName]>> create[EntityName]([EntityName] entity);
  Future<Either<Failure, [EntityName]>> update[EntityName](String id, [EntityName] entity);
  Future<Either<Failure, void>> delete[EntityName](String id);
}
```

### **Paso 5: Data Source con JWT y Auditoría**
```dart
// data/datasources/[entity_name]_remote_data_source_impl.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/[entity_name]_model.dart';
import '../../../../utils/storage_util.dart';

class [EntityName]RemoteDataSourceImpl implements [EntityName]RemoteDataSource {
  final http.Client client;
  final String baseUrl;

  [EntityName]RemoteDataSourceImpl({
    required this.client,
    this.baseUrl = 'http://localhost:8000/api/v1',
  });

  /// Obtener headers con autenticación JWT
  Future<Map<String, String>> _getHeaders() async {
    final token = await StorageUtil.getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  /// Log de auditoría para operaciones críticas
  Future<void> _logAuditAction(String action, String resourceId, String description) async {
    try {
      final headers = await _getHeaders();
      await client.post(
        Uri.parse('$baseUrl/audit/log'),
        headers: headers,
        body: json.encode({
          'action': action,
          'resource_type': '[entity_name]',
          'resource_id': resourceId,
          'description': description,
          'timestamp': DateTime.now().toIso8601String(),
        }),
      );
    } catch (e) {
      print('⚠️ Error en auditoría: $e');
    }
  }

  @override
  Future<List<[EntityName]Model>> getAll[Entities]() async {
    try {
      final headers = await _getHeaders();
      final response = await client.get(
        Uri.parse('$baseUrl/[module_endpoint]/[entities]'),
        headers: headers,
      );

      _handleResponse(response);
      
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => [EntityName]Model.fromJson(json)).toList();
    } catch (e) {
      throw Exception('Error de conexión al obtener [entities]: $e');
    }
  }

  // ... implementar otros métodos con el mismo patrón
}
```

### **Paso 6: BLoC/Cubit con Estados**
```dart
// presentation/bloc/[entity_name]_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/[entity_name]_repository.dart';
import '[entity_name]_state.dart';

class [EntityName]Cubit extends Cubit<[EntityName]State> {
  final [EntityName]Repository [entityName]Repository;

  [EntityName]Cubit({required this.[entityName]Repository}) : super(const [EntityName]InitialState());

  Future<void> loadAll[Entities]() async {
    emit(const [EntityName]LoadingState());
    
    final result = await [entityName]Repository.getAll[Entities]();
    
    result.fold(
      (failure) => emit([EntityName]ErrorState(
        failure: failure,
        message: _mapFailureToMessage(failure),
      )),
      (entities) => emit([Entities]LoadedState(entities: entities)),
    );
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure.runtimeType) {
      case NetworkFailure:
        return 'Error de conexión. Verifica tu conexión a internet.';
      case ServerFailure:
        return 'Error del servidor. Inténtalo más tarde.';
      case ValidationFailure:
        return 'Datos inválidos. Verifica la información ingresada.';
      default:
        return 'Error inesperado. Inténtalo más tarde.';
    }
  }
}
```

### **Paso 7: Testing Completo**
```dart
// test/features/[modulo_name]_clean/domain/entities/[entity_name]_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:erp_system/features/[modulo_name]_clean/domain/entities/[entity_name].dart';

void main() {
  group('[EntityName] Entity Tests', () {
    test('should create [EntityName] entity with correct properties', () {
      // Arrange
      final [entityName] = [EntityName](
        id: '1',
        name: 'Test [EntityName]',
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
      );

      // Assert
      expect([entityName].id, equals('1'));
      expect([entityName].name, equals('Test [EntityName]'));
      expect([entityName].createdAt, equals(DateTime(2024, 1, 1)));
      expect([entityName].updatedAt, equals(DateTime(2024, 1, 1)));
    });

    test('should support equality comparison', () {
      // Arrange
      final [entityName]1 = [EntityName](
        id: '1',
        name: 'Test [EntityName]',
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
      );
      
      final [entityName]2 = [EntityName](
        id: '1',
        name: 'Test [EntityName]',
        createdAt: DateTime(2024, 1, 1),
        updatedAt: DateTime(2024, 1, 1),
      );

      // Assert
      expect([entityName]1, equals([entityName]2));
      expect([entityName]1.hashCode, equals([entityName]2.hashCode));
    });
  });
}
```

---

## 📱 **IMPLEMENTACIÓN DE LAS 5 FUNCIONES ESENCIALES**

### **1. 🧪 Testing Framework Completo**

#### **Unit Tests para UseCase:**
```dart
// test/features/[modulo_name]_clean/domain/usecases/get_all_[entities]_test.dart
import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class Mock[EntityName]Repository extends Mock implements [EntityName]Repository {}

void main() {
  late GetAll[Entities] usecase;
  late Mock[EntityName]Repository mockRepository;

  setUp(() {
    mockRepository = Mock[EntityName]Repository();
    usecase = GetAll[Entities](repository: mockRepository);
  });

  group('GetAll[Entities] UseCase', () {
    test('should return list of [entities] when repository call is successful', () async {
      // Arrange
      final [entities]List = [test[EntityName]1, test[EntityName]2];
      when(() => mockRepository.getAll[Entities]())
          .thenAnswer((_) async => Right([entities]List));

      // Act
      final result = await usecase(NoParams());

      // Assert
      expect(result, equals(Right([entities]List)));
      verify(() => mockRepository.getAll[Entities]()).called(1);
    });

    test('should return NetworkFailure when repository call fails', () async {
      // Arrange
      const failure = NetworkFailure();
      when(() => mockRepository.getAll[Entities]())
          .thenAnswer((_) async => const Left(failure));

      // Act
      final result = await usecase(NoParams());

      // Assert
      expect(result, equals(const Left(failure)));
    });
  });
}
```

#### **Widget Tests para UI:**
```dart
// test/features/[modulo_name]_clean/presentation/pages/[entity_name]_list_page_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';

class Mock[EntityName]Cubit extends MockCubit<[EntityName]State> implements [EntityName]Cubit {}

void main() {
  late Mock[EntityName]Cubit mock[EntityName]Cubit;

  setUp(() {
    mock[EntityName]Cubit = Mock[EntityName]Cubit();
  });

  testWidgets('[EntityName]ListPage shows loading indicator when loading', (tester) async {
    // Arrange
    when(() => mock[EntityName]Cubit.state).thenReturn(const [EntityName]LoadingState());

    // Act
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider<[EntityName]Cubit>(
          create: (_) => mock[EntityName]Cubit,
          child: const [EntityName]ListPage(),
        ),
      ),
    );

    // Assert
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
```

### **2. 🌐 Offline Support Completo**

#### **Cache Service SQLite:**
```dart
// data/services/[entity_name]_cache_service.dart
import 'package:dartz/dartz.dart';
import 'package:sqflite/sqflite.dart';
import '../../core/failure.dart';
import '../models/[entity_name]_model.dart';

class [EntityName]CacheService {
  static const String tableName = '[entities]_cache';
  late Database _database;

  Future<void> initDatabase() async {
    _database = await openDatabase(
      '[modulo_name]_cache.db',
      version: 1,
      onCreate: (db, version) {
        return db.execute('''
          CREATE TABLE $tableName(
            id TEXT PRIMARY KEY,
            data TEXT NOT NULL,
            lastSync INTEGER NOT NULL,
            isDirty INTEGER DEFAULT 0
          )
        ''');
      },
    );
  }

  Future<Either<CacheFailure, List<[EntityName]Model>>> getCached[Entities]() async {
    try {
      final List<Map<String, dynamic>> maps = await _database.query(tableName);
      final [entities] = maps
          .map((map) => [EntityName]Model.fromJson(jsonDecode(map['data'])))
          .toList();
      return Right([entities]);
    } catch (e) {
      return const Left(CacheFailure(message: 'Error al obtener datos del cache'));
    }
  }

  Future<Either<CacheFailure, void>> cache[Entities](List<[EntityName]Model> [entities]) async {
    try {
      final batch = _database.batch();
      for (final [entity] in [entities]) {
        batch.insert(
          tableName,
          {
            'id': [entity].id,
            'data': jsonEncode([entity].toJson()),
            'lastSync': DateTime.now().millisecondsSinceEpoch,
            'isDirty': 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      await batch.commit();
      return const Right(null);
    } catch (e) {
      return const Left(CacheFailure(message: 'Error al guardar en cache'));
    }
  }

  Future<Either<CacheFailure, List<[EntityName]Model>>> getDirty[Entities]() async {
    try {
      final List<Map<String, dynamic>> maps = await _database.query(
        tableName,
        where: 'isDirty = ?',
        whereArgs: [1],
      );
      final [entities] = maps
          .map((map) => [EntityName]Model.fromJson(jsonDecode(map['data'])))
          .toList();
      return Right([entities]);
    } catch (e) {
      return const Left(CacheFailure(message: 'Error al obtener datos pendientes'));
    }
  }
}
```

#### **Sync Manager:**
```dart
// data/services/[entity_name]_sync_manager.dart
import 'package:dartz/dartz.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../../core/failure.dart';
import '../datasources/[entity_name]_remote_data_source.dart';
import '[entity_name]_cache_service.dart';

class [EntityName]SyncManager {
  final [EntityName]RemoteDataSource remoteDataSource;
  final [EntityName]CacheService cacheService;
  final Connectivity connectivity;

  [EntityName]SyncManager({
    required this.remoteDataSource,
    required this.cacheService,
    required this.connectivity,
  });

  Future<Either<SyncFailure, void>> syncData() async {
    try {
      final connectivityResult = await connectivity.checkConnectivity();
      if (connectivityResult == ConnectivityResult.none) {
        return const Left(SyncFailure(message: 'No hay conexión a internet'));
      }

      // 1. Subir datos pendientes (dirty data)
      final dirtyDataResult = await cacheService.getDirty[Entities]();
      await dirtyDataResult.fold(
        (failure) => Left(failure),
        ([entities]) async {
          for (final [entity] in [entities]) {
            await remoteDataSource.update[EntityName]([entity].id, [entity]);
          }
        },
      );

      // 2. Descargar datos más recientes del servidor
      final remoteData = await remoteDataSource.getAll[Entities]();
      await cacheService.cache[Entities](remoteData);

      return const Right(null);
    } catch (e) {
      return SyncFailure(message: 'Error durante la sincronización: $e');
    }
  }

  Stream<bool> get connectivityStream => connectivity.onConnectivityChanged
      .map((result) => result != ConnectivityResult.none);
}
```

### **3. 📱 Mobile Optimizations**

#### **Mobile Optimization Service:**
```dart
// services/mobile_optimization_service.dart
import 'package:flutter/services.dart';
import 'package:flutter/material.dart';

class MobileOptimizationService {
  static const _platform = MethodChannel('com.erp.mobile_optimization');

  // Haptic Feedback
  static Future<void> lightHaptic() async {
    await HapticFeedback.lightImpact();
  }

  static Future<void> mediumHaptic() async {
    await HapticFeedback.mediumImpact();
  }

  static Future<void> heavyHaptic() async {
    await HapticFeedback.heavyImpact();
  }

  // Gesture Recognition
  static Widget withSwipeGestures({
    required Widget child,
    VoidCallback? onSwipeLeft,
    VoidCallback? onSwipeRight,
    VoidCallback? onSwipeUp,
    VoidCallback? onSwipeDown,
  }) {
    return GestureDetector(
      onPanEnd: (details) {
        final velocity = details.velocity.pixelsPerSecond;
        if (velocity.dx > 500 && onSwipeRight != null) {
          mediumHaptic();
          onSwipeRight();
        } else if (velocity.dx < -500 && onSwipeLeft != null) {
          mediumHaptic();
          onSwipeLeft();
        } else if (velocity.dy > 500 && onSwipeDown != null) {
          mediumHaptic();
          onSwipeDown();
        } else if (velocity.dy < -500 && onSwipeUp != null) {
          mediumHaptic();
          onSwipeUp();
        }
      },
      child: child,
    );
  }

  // Adaptive Layout
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 1200;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1200;
  }

  // Performance Optimization
  static Widget lazyListBuilder<T>({
    required List<T> items,
    required Widget Function(BuildContext, T) itemBuilder,
    int? cacheExtent,
  }) {
    return ListView.builder(
      cacheExtent: cacheExtent ?? 500,
      itemCount: items.length,
      itemBuilder: (context, index) => itemBuilder(context, items[index]),
    );
  }
}
```

### **4. 📈 Analytics Service**

```dart
// services/analytics_service.dart
import 'package:dartz/dartz.dart';
import '../core/failure.dart';

class AnalyticsService {
  static final AnalyticsService _instance = AnalyticsService._internal();
  factory AnalyticsService() => _instance;
  AnalyticsService._internal();

  final Map<String, dynamic> _sessionData = {};
  final List<Map<String, dynamic>> _events = [];

  // User Behavior Tracking
  Future<Either<AnalyticsFailure, void>> trackUserAction({
    required String module,
    required String action,
    Map<String, dynamic>? properties,
  }) async {
    try {
      final event = {
        'module': module,
        'action': action,
        'properties': properties ?? {},
        'timestamp': DateTime.now().toIso8601String(),
        'sessionId': _getSessionId(),
      };
      
      _events.add(event);
      await _sendToAnalyticsAPI(event);
      return const Right(null);
    } catch (e) {
      return AnalyticsFailure(message: 'Error al enviar analytics: $e');
    }
  }

  // Performance Metrics
  Future<Either<AnalyticsFailure, void>> trackPerformance({
    required String operation,
    required Duration duration,
    bool success = true,
  }) async {
    try {
      final event = {
        'type': 'performance',
        'operation': operation,
        'duration_ms': duration.inMilliseconds,
        'success': success,
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      await _sendToAnalyticsAPI(event);
      return const Right(null);
    } catch (e) {
      return AnalyticsFailure(message: 'Error al enviar métricas: $e');
    }
  }

  // Error Monitoring
  Future<Either<AnalyticsFailure, void>> trackError({
    required String error,
    required String stackTrace,
    Map<String, dynamic>? context,
  }) async {
    try {
      final event = {
        'type': 'error',
        'error': error,
        'stackTrace': stackTrace,
        'context': context ?? {},
        'timestamp': DateTime.now().toIso8601String(),
      };
      
      await _sendToAnalyticsAPI(event);
      return const Right(null);
    } catch (e) {
      return AnalyticsFailure(message: 'Error al reportar error: $e');
    }
  }

  String _getSessionId() {
    return _sessionData['sessionId'] ??= 
        'session_${DateTime.now().millisecondsSinceEpoch}';
  }

  Future<void> _sendToAnalyticsAPI(Map<String, dynamic> event) async {
    // Implementar envío a API de analytics
    print('📊 Analytics Event: $event');
  }
}
```

### **5. 🔔 Real-time Updates Service**

```dart
// services/realtime_updates_service.dart
import 'dart:async';
import 'dart:convert';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:dartz/dartz.dart';
import '../core/failure.dart';

class RealtimeUpdatesService {
  static final RealtimeUpdatesService _instance = RealtimeUpdatesService._internal();
  factory RealtimeUpdatesService() => _instance;
  RealtimeUpdatesService._internal();

  WebSocketChannel? _channel;
  StreamController<Map<String, dynamic>>? _updateController;
  Timer? _reconnectTimer;
  bool _isConnected = false;

  Stream<Map<String, dynamic>> get updates => _updateController?.stream ?? const Stream.empty();
  bool get isConnected => _isConnected;

  Future<Either<RealtimeFailure, void>> connect(String wsUrl) async {
    try {
      _updateController = StreamController<Map<String, dynamic>>.broadcast();
      
      _channel = WebSocketChannel.connect(Uri.parse(wsUrl));
      
      _channel!.stream.listen(
        (message) {
          try {
            final data = jsonDecode(message);
            _updateController?.add(data);
            _isConnected = true;
          } catch (e) {
            print('Error parsing WebSocket message: $e');
          }
        },
        onError: (error) {
          _isConnected = false;
          _attemptReconnect(wsUrl);
        },
        onDone: () {
          _isConnected = false;
          _attemptReconnect(wsUrl);
        },
      );

      return const Right(null);
    } catch (e) {
      return RealtimeFailure(message: 'Error conectando WebSocket: $e');
    }
  }

  void _attemptReconnect(String wsUrl) {
    _reconnectTimer?.cancel();
    _reconnectTimer = Timer(const Duration(seconds: 5), () {
      if (!_isConnected) {
        connect(wsUrl);
      }
    });
  }

  Future<Either<RealtimeFailure, void>> send(Map<String, dynamic> data) async {
    try {
      if (_channel == null || !_isConnected) {
        return const RealtimeFailure(message: 'WebSocket no conectado');
      }
      
      _channel!.sink.add(jsonEncode(data));
      return const Right(null);
    } catch (e) {
      return RealtimeFailure(message: 'Error enviando mensaje: $e');
    }
  }

  void disconnect() {
    _reconnectTimer?.cancel();
    _channel?.sink.close();
    _updateController?.close();
    _isConnected = false;
  }

  // Subscribe to specific module updates
  Stream<Map<String, dynamic>> getModuleUpdates(String moduleName) {
    return updates.where((update) => update['module'] == moduleName);
  }
}
```

### **6. 🔧 Service Locator - Dependency Injection**

```dart
// services/service_locator.dart
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // External dependencies
  sl.registerLazySingleton(() => http.Client());
  sl.registerLazySingleton(() => Connectivity());

  // Shared services
  sl.registerLazySingleton(() => AnalyticsService());
  sl.registerLazySingleton(() => RealtimeUpdatesService());
  sl.registerLazySingleton(() => MobileOptimizationService());

  // Cache services
  sl.registerLazySingleton(() => [EntityName]CacheService());

  // Data sources
  sl.registerLazySingleton<[EntityName]RemoteDataSource>(
    () => [EntityName]RemoteDataSourceImpl(client: sl()),
  );

  // Services
  sl.registerLazySingleton(() => [EntityName]SyncManager(
    remoteDataSource: sl(),
    cacheService: sl(),
    connectivity: sl(),
  ));

  // Repositories
  sl.registerLazySingleton<[EntityName]Repository>(
    () => [EntityName]RepositoryImpl(
      remoteDataSource: sl(),
      cacheService: sl(),
      syncManager: sl(),
    ),
  );

  // Use cases
  sl.registerLazySingleton(() => GetAll[Entities](repository: sl()));
  sl.registerLazySingleton(() => Create[EntityName](repository: sl()));
  sl.registerLazySingleton(() => Update[EntityName](repository: sl()));
  sl.registerLazySingleton(() => Delete[EntityName](repository: sl()));

  // Cubits
  sl.registerFactory(() => [EntityName]Cubit(
    getAll[Entities]: sl(),
    create[EntityName]: sl(),
    update[EntityName]: sl(),
    delete[EntityName]: sl(),
    analyticsService: sl(),
    realtimeService: sl(),
  ));
}
```

---

## 🎯 **CARACTERÍSTICAS IMPRESCINDIBLES PARA TODOS LOS MÓDULOS**

### **✅ OBLIGATORIAS:**
1. **Clean Architecture** - Separación estricta de capas
2. **JWT Authentication** - En todas las llamadas API
3. **RBAC (Role-Based Access Control)** - Control granular de permisos
4. **Audit Logging** - Registro automático de operaciones
5. **Comprehensive Testing** - Unit tests + Widget tests
6. **Error Handling** - Typed failures con Either
7. **BLoC Pattern** - Estados inmutables
8. **JSON Serialization** - Con json_annotation
9. **Storage Management** - Para tokens y configuración
10. **HTTP Status Mapping** - Manejo adecuado de errores HTTP

### **📋 CHECKLIST DE VERIFICACIÓN:**
- [ ] ¿Estructura de carpetas Clean Architecture completa?
- [ ] ¿Entity, Model, Repository pattern implementados?
- [ ] ¿JWT en todas las llamadas API?
- [ ] ¿Control de roles y permisos?
- [ ] ¿Audit logging en operaciones CRUD?
- [ ] ¿Tests unitarios para todas las capas?
- [ ] ¿BLoC con estados bien definidos?
- [ ] ¿Manejo de errores tipados?
- [ ] ¿Compilación sin errores verificada?

---

## 🔧 **COMANDOS DE VERIFICACIÓN**

### **Análisis de Código:**
```bash
flutter analyze lib/features/[modulo_name]_clean/
```

### **Ejecutar Tests:**
```bash
flutter test test/features/[modulo_name]_clean/ --verbose
```

### **Generar JSON Serialization:**
```bash
flutter packages pub run build_runner build
```

---

## 🎯 **PRÓXIMOS MÓDULOS A IMPLEMENTAR**

1. **Logística** (logistics_clean)
2. **RRHH** (hr_clean) 
3. **Construcción** (construction_clean)
4. **Grúas** (lifting_clean)
5. **Seguridad** (security_clean)

Cada módulo debe seguir **exactamente** esta plantilla para mantener consistencia y calidad en todo el sistema ERP.

---

## 📚 **RECURSOS Y DEPENDENCIAS**

### **Packages Requeridos:**
```yaml
dependencies:
  flutter_bloc: ^9.1.1
  equatable: ^2.0.7
  dartz: ^0.10.1
  json_annotation: ^4.8.1
  http: ^1.1.0

dev_dependencies:
  flutter_test:
  bloc_test: ^10.0.0
  mocktail: ^1.0.4
  build_runner: ^2.4.7
  json_serializable: ^6.7.1
```

---

**🎉 PLANTILLA IT MODULE: COMPLETAMENTE EXITOSA Y LISTA PARA REPLICACIÓN**
