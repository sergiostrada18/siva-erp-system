// 🏗️ Clean Architecture - User Management Module
// 📁 Presentation Layer - User Management Cubit

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/get_all_users.dart';
import '../../domain/usecases/create_user.dart';
import '../../domain/usecases/update_user.dart';
import '../../domain/usecases/delete_user.dart';
import '../../domain/usecases/change_password.dart';
import '../../domain/usecases/search_users.dart';
import '../../core/usecase.dart';
import '../../core/failures.dart';
import 'user_management_state.dart';

/// Cubit para gestión de usuarios con todos los casos de uso
class UserManagementCubit extends Cubit<UserManagementState> {
  final GetAllUsers getAllUsers;
  final CreateUser createUser;
  final UpdateUser updateUser;
  final DeleteUser deleteUser;
  final ChangeUserPassword changePassword;
  final SearchUsers searchUsers;

  UserManagementCubit({
    required this.getAllUsers,
    required this.createUser,
    required this.updateUser,
    required this.deleteUser,
    required this.changePassword,
    required this.searchUsers,
  }) : super(const UserManagementInitial());

  /// Carga todos los usuarios del sistema
  Future<void> loadAllUsers() async {
    emit(const UserManagementLoading());
    
    final result = await getAllUsers(const NoParams());
    
    result.fold(
      (failure) => emit(UserManagementError(
        failure: failure,
        message: _mapFailureToMessage(failure),
      )),
      (users) => emit(UsersLoaded(users: users)),
    );
  }

  /// Crea un nuevo usuario
  Future<void> createNewUser({
    required String email,
    required String fullName,
    required String password,
    required UserRole role,
    String? department,
    String? phoneNumber,
    List<String> permissions = const [],
  }) async {
    emit(const UserManagementLoading());

    final params = CreateUserParams(
      email: email,
      fullName: fullName,
      password: password,
      role: role,
      department: department,
      phoneNumber: phoneNumber,
      permissions: permissions,
    );

    final result = await createUser(params);
    
    result.fold(
      (failure) => emit(UserManagementError(
        failure: failure,
        message: _mapFailureToMessage(failure),
      )),
      (user) {
        emit(UserOperationSuccess(
          message: 'Usuario creado exitosamente',
          user: user,
        ));
        // Recargar lista de usuarios
        loadAllUsers();
      },
    );
  }

  /// Actualiza un usuario existente
  Future<void> updateExistingUser({
    required String id,
    String? fullName,
    UserRole? role,
    UserStatus? status,
    String? department,
    String? phoneNumber,
    List<String>? permissions,
  }) async {
    emit(const UserManagementLoading());

    final params = UpdateUserParams(
      id: id,
      fullName: fullName,
      role: role,
      status: status,
      department: department,
      phoneNumber: phoneNumber,
      permissions: permissions,
    );

    final result = await updateUser(params);
    
    result.fold(
      (failure) => emit(UserManagementError(
        failure: failure,
        message: _mapFailureToMessage(failure),
      )),
      (user) {
        emit(UserOperationSuccess(
          message: 'Usuario actualizado exitosamente',
          user: user,
        ));
        // Recargar lista de usuarios
        loadAllUsers();
      },
    );
  }

  /// Elimina un usuario
  Future<void> deleteExistingUser(String userId) async {
    emit(const UserManagementLoading());

    final params = DeleteUserParams(userId: userId);
    final result = await deleteUser(params);
    
    result.fold(
      (failure) => emit(UserManagementError(
        failure: failure,
        message: _mapFailureToMessage(failure),
      )),
      (_) {
        emit(const UserOperationSuccess(
          message: 'Usuario eliminado exitosamente',
        ));
        // Recargar lista de usuarios
        loadAllUsers();
      },
    );
  }

  /// Cambia la contraseña de un usuario
  Future<void> changeUserPassword({
    required String userId,
    required String newPassword,
    bool forceChange = false,
  }) async {
    emit(const UserManagementLoading());

    final params = ChangePasswordParams(
      userId: userId,
      newPassword: newPassword,
      forceChange: forceChange,
    );

    final result = await changePassword(params);
    
    result.fold(
      (failure) => emit(UserManagementError(
        failure: failure,
        message: _mapFailureToMessage(failure),
      )),
      (_) => emit(const UserOperationSuccess(
        message: 'Contraseña cambiada exitosamente',
      )),
    );
  }

  /// Busca usuarios por criterios
  Future<void> searchUsersByCriteria({
    String? query,
    UserRole? role,
    UserStatus? status,
    String? department,
  }) async {
    emit(const UserManagementLoading());

    final params = SearchUsersParams(
      query: query,
      role: role,
      status: status,
      department: department,
    );

    final result = await searchUsers(params);
    
    result.fold(
      (failure) => emit(UserManagementError(
        failure: failure,
        message: _mapFailureToMessage(failure),
      )),
      (users) => emit(UserSearchResults(
        results: users,
        query: query ?? '',
      )),
    );
  }

  /// Filtra usuarios por rol
  Future<void> filterUsersByRole(UserRole role) async {
    emit(const UserManagementLoading());

    final params = SearchUsersParams(role: role);
    final result = await searchUsers(params);
    
    result.fold(
      (failure) => emit(UserManagementError(
        failure: failure,
        message: _mapFailureToMessage(failure),
      )),
      (users) => emit(UsersByRoleLoaded(
        users: users,
        role: role,
      )),
    );
  }

  /// Filtra usuarios por estado
  Future<void> filterUsersByStatus(UserStatus status) async {
    emit(const UserManagementLoading());

    final params = SearchUsersParams(status: status);
    final result = await searchUsers(params);
    
    result.fold(
      (failure) => emit(UserManagementError(
        failure: failure,
        message: _mapFailureToMessage(failure),
      )),
      (users) => emit(UsersByStatusLoaded(
        users: users,
        status: status,
      )),
    );
  }

  /// Limpia filtros y vuelve a mostrar todos los usuarios
  Future<void> clearFilters() async {
    await loadAllUsers();
  }

  /// Restablece el estado a inicial
  void resetState() {
    emit(const UserManagementInitial());
  }

  /// Mapea failures a mensajes de usuario
  String _mapFailureToMessage(UserManagementFailure failure) {
    switch (failure.runtimeType) {
      case NetworkFailure:
        return 'Error de conexión. Verifica tu conexión a internet.';
      case ServerFailure:
        return 'Error del servidor. Inténtalo más tarde.';
      case ValidationFailure:
        return failure.message;
      case AuthenticationFailure:
        return 'Error de autenticación. Inicia sesión nuevamente.';
      case AuthorizationFailure:
        return 'No tienes permisos para realizar esta operación.';
      case UserNotFoundFailure:
        return 'Usuario no encontrado.';
      case EmailAlreadyExistsFailure:
        return 'El email ya está registrado en el sistema.';
      case InvalidPasswordFailure:
        return 'La contraseña no cumple con los requisitos.';
      case InvalidRoleFailure:
        return 'Rol de usuario inválido.';
      case CacheFailure:
        return 'Error en el almacenamiento local.';
      default:
        return 'Error inesperado. Inténtalo más tarde.';
    }
  }
}
