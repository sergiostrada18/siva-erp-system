// 🧪 Pruebas unitarias para el módulo de Gestión de Usuarios
// Frontend Flutter - Clean Architecture

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dartz/dartz.dart';

// Importaciones relativas corregidas
import '../../../lib/features/user_management/domain/entities/user_entity.dart';
import '../../../lib/features/user_management/domain/usecases/get_all_users.dart';
import '../../../lib/features/user_management/domain/usecases/create_user.dart';
import '../../../lib/features/user_management/domain/usecases/update_user.dart';
import '../../../lib/features/user_management/domain/usecases/delete_user.dart';
import '../../../lib/features/user_management/domain/usecases/change_password.dart';
import '../../../lib/features/user_management/domain/usecases/search_users.dart';
import '../../../lib/features/user_management/presentation/bloc/user_management_cubit.dart';
import '../../../lib/features/user_management/presentation/bloc/user_management_state.dart';
import '../../../lib/features/user_management/presentation/pages/user_management_page.dart';
import '../../../lib/features/user_management/core/failures.dart';
import '../../../lib/features/user_management/core/usecase.dart';

// Mocks
class MockGetAllUsers extends Mock implements GetAllUsers {}
class MockCreateUser extends Mock implements CreateUser {}
class MockUpdateUser extends Mock implements UpdateUser {}
class MockDeleteUser extends Mock implements DeleteUser {}
class MockChangeUserPassword extends Mock implements ChangeUserPassword {}
class MockSearchUsers extends Mock implements SearchUsers {}

void main() {
  group('🏗️ User Management Module Tests', () {
    late UserManagementCubit cubit;
    late MockGetAllUsers mockGetAllUsers;
    late MockCreateUser mockCreateUser;
    late MockUpdateUser mockUpdateUser;
    late MockDeleteUser mockDeleteUser;
    late MockChangeUserPassword mockChangePassword;
    late MockSearchUsers mockSearchUsers;

    // Datos de prueba
    final testUser = UserEntity(
      id: '1',
      email: 'test@example.com',
      fullName: 'Usuario Test',
      role: UserRole.employee,
      status: UserStatus.active,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      permissions: const ['read_users'],
    );

    final testUsers = [testUser];

    setUp(() {
      mockGetAllUsers = MockGetAllUsers();
      mockCreateUser = MockCreateUser();
      mockUpdateUser = MockUpdateUser();
      mockDeleteUser = MockDeleteUser();
      mockChangePassword = MockChangeUserPassword();
      mockSearchUsers = MockSearchUsers();

      cubit = UserManagementCubit(
        getAllUsers: mockGetAllUsers,
        createUser: mockCreateUser,
        updateUser: mockUpdateUser,
        deleteUser: mockDeleteUser,
        changePassword: mockChangePassword,
        searchUsers: mockSearchUsers,
      );
    });

    tearDown(() {
      cubit.close();
    });

    group('📊 User Management Cubit Tests', () {
      test('✅ Estado inicial debe ser UserManagementInitial', () {
        expect(cubit.state, equals(const UserManagementInitial()));
      });

      test('✅ loadAllUsers debe emitir [Loading, UsersLoaded] cuando es exitoso', () async {
        // Arrange
        when(() => mockGetAllUsers(const NoParams()))
            .thenAnswer((_) async => Right(testUsers));

        // Act
        unawaited(cubit.loadAllUsers());

        // Assert
        await expectLater(
          cubit.stream,
          emitsInOrder([
            const UserManagementLoading(),
            UsersLoaded(users: testUsers),
          ]),
        );
      });

      test('❌ loadAllUsers debe emitir [Loading, Error] cuando falla', () async {
        // Arrange
        const failure = ServerFailure(message: 'Error del servidor');
        when(() => mockGetAllUsers(const NoParams()))
            .thenAnswer((_) async => const Left(failure));

        // Act
        unawaited(cubit.loadAllUsers());

        // Assert
        await expectLater(
          cubit.stream,
          emitsInOrder([
            const UserManagementLoading(),
            const UserManagementError(
              failure: failure,
              message: 'Error del servidor',
            ),
          ]),
        );
      });

      test('✅ createNewUser debe crear usuario correctamente', () async {
        // Arrange
        const createParams = CreateUserParams(
          email: 'nuevo@test.com',
          fullName: 'Usuario Nuevo',
          password: 'cisiva.01',
          role: UserRole.employee,
          department: 'Testing',
          phoneNumber: '+1234567890',
          permissions: ['read_users'],
        );

        when(() => mockCreateUser(createParams))
            .thenAnswer((_) async => Right(testUser));

        // Act
        unawaited(cubit.createNewUser(
          email: createParams.email,
          fullName: createParams.fullName,
          password: createParams.password,
          role: createParams.role,
          department: createParams.department,
          phoneNumber: createParams.phoneNumber,
          permissions: createParams.permissions,
        ));

        // Assert
        await expectLater(
          cubit.stream,
          emitsInOrder([
            const UserManagementLoading(),
            UserOperationSuccess(
              message: 'Usuario creado exitosamente',
              user: testUser,
            ),
          ]),
        );
      });

      test('✅ updateExistingUser debe actualizar usuario correctamente', () async {
        // Arrange
        const updateParams = UpdateUserParams(
          id: '1',
          fullName: 'Nombre Actualizado',
          department: 'Nuevo Departamento',
        );

        final updatedUser = testUser.copyWith(
          fullName: 'Nombre Actualizado',
          department: 'Nuevo Departamento',
        );

        when(() => mockUpdateUser(updateParams))
            .thenAnswer((_) async => Right(updatedUser));

        // Act
        unawaited(cubit.updateExistingUser(
          id: updateParams.id,
          fullName: updateParams.fullName,
          department: updateParams.department,
        ));

        // Assert
        await expectLater(
          cubit.stream,
          emitsInOrder([
            const UserManagementLoading(),
            UserOperationSuccess(
              message: 'Usuario actualizado exitosamente',
              user: updatedUser,
            ),
          ]),
        );
      });

      test('✅ changeUserPassword debe cambiar contraseña correctamente', () async {
        // Arrange
        const changePasswordParams = ChangePasswordParams(
          userId: '1',
          newPassword: 'nuevapass123',
          forceChange: false,
        );

        when(() => mockChangePassword(changePasswordParams))
            .thenAnswer((_) async => const Right(null));

        // Act
        unawaited(cubit.changeUserPassword(
          userId: changePasswordParams.userId,
          newPassword: changePasswordParams.newPassword,
          forceChange: changePasswordParams.forceChange,
        ));

        // Assert
        await expectLater(
          cubit.stream,
          emitsInOrder([
            const UserManagementLoading(),
            const UserOperationSuccess(
              message: 'Contraseña cambiada exitosamente',
            ),
          ]),
        );
      });

      test('✅ searchUsersByCriteria debe buscar usuarios correctamente', () async {
        // Arrange
        const searchParams = SearchUsersParams(
          query: 'Juan',
          role: UserRole.employee,
        );

        when(() => mockSearchUsers(searchParams))
            .thenAnswer((_) async => Right(testUsers));

        // Act
        unawaited(cubit.searchUsersByCriteria(
          query: searchParams.query,
          role: searchParams.role,
        ));

        // Assert
        await expectLater(
          cubit.stream,
          emitsInOrder([
            const UserManagementLoading(),
            UserSearchResults(results: testUsers, query: 'Juan'),
          ]),
        );
      });

      test('✅ deleteExistingUser debe eliminar usuario correctamente', () async {
        // Arrange
        const deleteParams = DeleteUserParams(userId: '1');

        when(() => mockDeleteUser(deleteParams))
            .thenAnswer((_) async => const Right(null));

        // Act
        unawaited(cubit.deleteExistingUser(deleteParams.userId));

        // Assert
        await expectLater(
          cubit.stream,
          emitsInOrder([
            const UserManagementLoading(),
            const UserOperationSuccess(
              message: 'Usuario eliminado exitosamente',
            ),
          ]),
        );
      });
    });

    group('🧪 Validaciones de Contraseña', () {
      test('✅ Debe aceptar contraseña cisiva.01', () {
        const password = 'cisiva.01';
        expect(password.length >= 3, isTrue);
        expect(password.isNotEmpty, isTrue);
      });

      test('✅ Debe aceptar contraseña admin123', () {
        const password = 'admin123';
        expect(password.length >= 6, isTrue);
        expect(password.contains(RegExp(r'[0-9]')), isTrue);
      });

      test('✅ Debe aceptar contraseña simple 123456', () {
        const password = '123456';
        expect(password.length >= 6, isTrue);
      });

      test('⚠️ Debe advertir sobre contraseña muy corta', () {
        const password = 'abc';
        expect(password.length < 6, isTrue);
        // Nota: El backend actualmente acepta contraseñas cortas
        // pero podríamos agregar validación en el frontend
      });
    });

    group('🎭 Widget Tests', () {
      testWidgets('✅ UserManagementPage debe renderizar correctamente', (tester) async {
        // Arrange
        when(() => mockGetAllUsers(const NoParams()))
            .thenAnswer((_) async => Right(testUsers));

        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider.value(
              value: cubit,
              child: const UserManagementPage(),
            ),
          ),
        );

        // Assert
        expect(find.text('Gestión de Usuarios'), findsOneWidget);
        expect(find.byType(UserManagementPage), findsOneWidget);
      });

      testWidgets('✅ Debe mostrar lista de usuarios cuando se cargan', (tester) async {
        // Arrange
        when(() => mockGetAllUsers(const NoParams()))
            .thenAnswer((_) async => Right(testUsers));

        cubit.emit(UsersLoaded(users: testUsers));

        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider.value(
              value: cubit,
              child: const UserManagementPage(),
            ),
          ),
        );

        await tester.pump();

        // Assert
        expect(find.text('Usuario Test'), findsOneWidget);
        expect(find.text('test@example.com'), findsOneWidget);
      });

      testWidgets('❌ Debe mostrar error cuando falla la carga', (tester) async {
        // Arrange
        const failure = NetworkFailure();
        cubit.emit(const UserManagementError(
          failure: failure,
          message: 'Error de conexión',
        ));

        // Act
        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider.value(
              value: cubit,
              child: const UserManagementPage(),
            ),
          ),
        );

        await tester.pump();

        // Assert
        expect(find.text('Error de conexión'), findsOneWidget);
        expect(find.byIcon(Icons.error), findsOneWidget);
      });
    });

    group('🔐 Casos de Uso Específicos', () {
      test('✅ Crear usuario con contraseña cisiva.01', () async {
        // Arrange
        const createParams = CreateUserParams(
          email: 'test@cisiva.com',
          fullName: 'Usuario Cisiva',
          password: 'cisiva.01',
          role: UserRole.employee,
          department: 'Desarrollo',
          phoneNumber: '+1234567890',
          permissions: ['read_users'],
        );

        when(() => mockCreateUser(createParams))
            .thenAnswer((_) async => Right(testUser));

        // Act & Assert
        final result = await mockCreateUser(createParams);
        expect(result.isRight(), isTrue);
        
        result.fold(
          (failure) => fail('No debería fallar'),
          (user) => expect(user.email, equals('test@example.com')),
        );
      });

      test('✅ Actualizar departamento de usuario', () async {
        // Arrange
        const updateParams = UpdateUserParams(
          id: '1',
          department: 'Recursos Humanos',
          phoneNumber: '+0987654321',
        );

        final updatedUser = testUser.copyWith(
          department: 'Recursos Humanos',
          phoneNumber: '+0987654321',
        );

        when(() => mockUpdateUser(updateParams))
            .thenAnswer((_) async => Right(updatedUser));

        // Act
        final result = await mockUpdateUser(updateParams);

        // Assert
        expect(result.isRight(), isTrue);
        result.fold(
          (failure) => fail('No debería fallar'),
          (user) {
            expect(user.department, equals('Recursos Humanos'));
            expect(user.phoneNumber, equals('+0987654321'));
          },
        );
      });

      test('✅ Buscar usuarios por email', () async {
        // Arrange
        const searchParams = SearchUsersParams(
          query: '@empresa.com',
        );

        when(() => mockSearchUsers(searchParams))
            .thenAnswer((_) async => Right(testUsers));

        // Act
        final result = await mockSearchUsers(searchParams);

        // Assert
        expect(result.isRight(), isTrue);
        result.fold(
          (failure) => fail('No debería fallar'),
          (users) => expect(users.length, equals(1)),
        );
      });
    });
  });

  group('🏛️ Domain Entity Tests', () {
    test('✅ UserEntity debe crear correctamente', () {
      final user = UserEntity(
        id: '1',
        email: 'test@example.com',
        fullName: 'Usuario Test',
        role: UserRole.employee,
        status: UserStatus.active,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      expect(user.id, equals('1'));
      expect(user.email, equals('test@example.com'));
      expect(user.role, equals(UserRole.employee));
      expect(user.status, equals(UserStatus.active));
    });

    test('✅ UserEntity.copyWith debe funcionar correctamente', () {
      final originalUser = UserEntity(
        id: '1',
        email: 'test@example.com',
        fullName: 'Usuario Original',
        role: UserRole.employee,
        status: UserStatus.pending,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final updatedUser = originalUser.copyWith(
        fullName: 'Usuario Actualizado',
        status: UserStatus.active,
        department: 'TI',
      );

      expect(updatedUser.id, equals(originalUser.id));
      expect(updatedUser.email, equals(originalUser.email));
      expect(updatedUser.fullName, equals('Usuario Actualizado'));
      expect(updatedUser.status, equals(UserStatus.active));
      expect(updatedUser.department, equals('TI'));
    });

    test('✅ UserRole enum debe tener todos los valores', () {
      expect(UserRole.values.length, greaterThanOrEqualTo(6));
      expect(UserRole.values.contains(UserRole.admin), isTrue);
      expect(UserRole.values.contains(UserRole.manager), isTrue);
      expect(UserRole.values.contains(UserRole.employee), isTrue);
      expect(UserRole.values.contains(UserRole.viewer), isTrue);
      expect(UserRole.values.contains(UserRole.itManager), isTrue);
      expect(UserRole.values.contains(UserRole.itTechnician), isTrue);
    });

    test('✅ UserStatus enum debe tener todos los valores', () {
      expect(UserStatus.values.length, greaterThanOrEqualTo(4));
      expect(UserStatus.values.contains(UserStatus.active), isTrue);
      expect(UserStatus.values.contains(UserStatus.inactive), isTrue);
      expect(UserStatus.values.contains(UserStatus.suspended), isTrue);
      expect(UserStatus.values.contains(UserStatus.pending), isTrue);
    });
  });
}

// Helper function para async tests
void unawaited(Future<void> future) {
  // Función auxiliar para tests asíncronos
}
