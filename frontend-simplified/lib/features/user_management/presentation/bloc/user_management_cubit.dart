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

  /// Crea un nuevo usuario con validación mejorada
  Future<void> createNewUser({
    required String email,
    required String fullName,
    required String password,
    required UserRole role,
    String? department,
    String? phoneNumber,
    List<String> permissions = const [],
  }) async {
    // Validación local antes de enviar al servidor
    final validationErrors = _validateUserData(
      email: email,
      fullName: fullName,
      password: password,
      isCreating: true,
    );

    if (validationErrors.isNotEmpty) {
      emit(UserManagementValidationError(
        fieldErrors: validationErrors,
        message: 'Por favor corrige los errores en el formulario',
      ));
      return;
    }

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
      (failure) => _handleFailure(
        failure,
        context: {
          'email': email,
          'fullName': fullName,
          'role': role.toString(),
          'department': department,
          'phoneNumber': phoneNumber,
        },
      ),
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

  /// Actualiza un usuario existente con validación mejorada
  Future<void> updateExistingUser({
    required String id,
    String? fullName,
    UserRole? role,
    UserStatus? status,
    String? department,
    String? phoneNumber,
    List<String>? permissions,
  }) async {
    // Validación local antes de enviar al servidor
    final validationErrors = <String, String>{};
    
    if (fullName != null) {
      final nameErrors = _validateUserData(
        email: '', // No validamos email en update
        fullName: fullName,
        phoneNumber: phoneNumber,
      );
      validationErrors.addAll(nameErrors);
      validationErrors.remove('email'); // Removemos error de email
    }

    if (validationErrors.isNotEmpty) {
      emit(UserManagementValidationError(
        fieldErrors: validationErrors,
        message: 'Por favor corrige los errores en el formulario',
      ));
      return;
    }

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
      (failure) => _handleFailure(
        failure,
        context: {
          'id': id,
          'fullName': fullName,
          'role': role?.toString(),
          'status': status?.toString(),
          'department': department,
          'phoneNumber': phoneNumber,
        },
      ),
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

  /// Valida los datos del usuario localmente
  Map<String, String> _validateUserData({
    required String email,
    required String fullName,
    String? password,
    String? phoneNumber,
    bool isCreating = false,
  }) {
    final errors = <String, String>{};

    // Validar email
    if (email.trim().isEmpty) {
      errors['email'] = 'El email es requerido';
    } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email)) {
      errors['email'] = 'El formato del email es inválido';
    }

    // Validar nombre completo
    if (fullName.trim().isEmpty) {
      errors['fullName'] = 'El nombre completo es requerido';
    } else if (fullName.trim().length < 2) {
      errors['fullName'] = 'El nombre debe tener al menos 2 caracteres';
    }

    // Validar contraseña (solo al crear)
    if (isCreating) {
      if (password == null || password.isEmpty) {
        errors['password'] = 'La contraseña es requerida';
      } else if (password.length < 8) {
        errors['password'] = 'La contraseña debe tener al menos 8 caracteres';
      } else if (!RegExp(r'.*\d.*').hasMatch(password)) {
        errors['password'] = 'La contraseña debe contener al menos un número';
      }
    }

    // Validar teléfono (opcional)
    if (phoneNumber != null && phoneNumber.isNotEmpty) {
      if (!RegExp(r'^\+?[\d\s\-\(\)]+$').hasMatch(phoneNumber)) {
        errors['phoneNumber'] = 'El formato del teléfono es inválido';
      }
    }

    return errors;
  }

  /// Maneja diferentes tipos de errores de manera inteligente
  void _handleFailure(
    UserManagementFailure failure, {
    Map<String, dynamic>? context,
  }) {
    switch (failure.runtimeType) {
      case FieldValidationFailure:
        final validationFailure = failure as FieldValidationFailure;
        emit(UserManagementValidationError(
          fieldErrors: validationFailure.fieldErrors,
          message: 'Corrige los errores en el formulario',
        ));
        break;

      case DuplicateEmailFailure:
        emit(UserManagementValidationError(
          fieldErrors: {'email': failure.message},
          message: 'El email ya está en uso',
        ));
        break;

      case PasswordRequirementsFailure:
        emit(UserManagementValidationError(
          fieldErrors: {'password': failure.message},
          message: 'La contraseña no cumple los requisitos',
        ));
        break;

      case NetworkFailure:
      case AuthenticationFailure:
        // Errores recuperables - mantener contexto
        emit(UserManagementRecoverableError(
          message: _mapFailureToMessage(failure),
          failure: failure,
          context: context,
        ));
        break;

      default:
        // Errores críticos
        emit(UserManagementError(
          failure: failure,
          message: _mapFailureToMessage(failure),
        ));
        break;
    }
  }

  /// Intenta recuperar desde un error recuperable
  void retryFromRecoverableError() {
    if (state is UserManagementRecoverableError) {
      final errorState = state as UserManagementRecoverableError;
      final context = errorState.context;
      
      if (context != null) {
        // Intentar rehacer la operación con los datos guardados
        createNewUser(
          email: context['email'] ?? '',
          fullName: context['fullName'] ?? '',
          password: context['password'] ?? '',
          role: _parseRole(context['role']),
          department: context['department'],
          phoneNumber: context['phoneNumber'],
        );
      }
    }
  }

  /// Convierte string a UserRole
  UserRole _parseRole(String? roleString) {
    if (roleString == null) return UserRole.employee;
    
    for (final role in UserRole.values) {
      if (role.toString() == roleString) {
        return role;
      }
    }
    return UserRole.employee;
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
      case DuplicateEmailFailure:
        final duplicateFailure = failure as DuplicateEmailFailure;
        return 'El email ${duplicateFailure.email} ya está registrado';
      case InvalidPasswordFailure:
        return 'La contraseña no cumple con los requisitos.';
      case PasswordRequirementsFailure:
        final passwordFailure = failure as PasswordRequirementsFailure;
        return 'Contraseña inválida: ${passwordFailure.requirements.join(', ')}';
      case InvalidRoleFailure:
        return 'Rol de usuario inválido.';
      case FieldValidationFailure:
        return 'Hay errores en el formulario que deben corregirse';
      case CacheFailure:
        return 'Error en el almacenamiento local.';
      default:
        return 'Error inesperado. Inténtalo más tarde.';
    }
  }
}
