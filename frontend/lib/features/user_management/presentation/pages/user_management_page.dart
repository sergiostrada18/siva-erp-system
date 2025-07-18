// 🏗️ Clean Architecture - User Management Module
// 📁 Presentation Layer - User Management Page

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../domain/entities/user_entity.dart';
import '../../services/user_management_service_locator.dart';
import '../bloc/user_management_cubit.dart';
import '../bloc/user_management_state.dart';
import '../widgets/user_list_widget.dart';
import '../widgets/user_form_dialog.dart';
import '../widgets/user_search_bar.dart';
import '../widgets/user_stats_card.dart';
import '../widgets/user_filters.dart';
import '../../../../utils/storage_util.dart';

/// Página principal de gestión de usuarios
/// Solo accesible para administradores
class UserManagementPage extends StatelessWidget {
  const UserManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        try {
          return UserManagementServiceLocator.userManagementCubit
            ..loadAllUsers();
        } catch (e) {
          // Si hay error con el service locator, crear un cubit mock
          print('Error initializing UserManagementCubit: $e');
          return _createMockCubit();
        }
      },
      child: const _UserManagementView(),
    );
  }

  /// Crea un cubit mock para testing cuando el backend no está disponible
  UserManagementCubit _createMockCubit() {
    // Por ahora retorna un cubit básico
    // TODO: Implementar mock data cuando el backend esté listo
    throw UnimplementedError('Backend not available');
  }
}

class _UserManagementView extends StatefulWidget {
  const _UserManagementView();

  @override
  State<_UserManagementView> createState() => _UserManagementViewState();
}

class _UserManagementViewState extends State<_UserManagementView> {
  String _searchQuery = '';
  UserRole? _selectedRole;
  UserStatus? _selectedStatus;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _checkUserPermissions();
  }

  Future<void> _checkUserPermissions() async {
    print('🔍 Verificando permisos de usuario...');
    
    try {
      final userRole = await StorageUtil.getUserRole();
      final userData = await StorageUtil.getUserData();
      final userEmail = userData?['email'];
      final token = await StorageUtil.getToken();
      
      print('📊 Datos de autenticación:');
      print('Role: $userRole');
      print('Email: $userEmail');
      print('Token exists: ${token != null}');
      print('User data: $userData');
      
      setState(() {
        _isAdmin = userRole == 'admin';
      });

      print('🔐 Es administrador: $_isAdmin');

      // Si no es admin, mostrar error y regresar
      if (!_isAdmin) {
        if (mounted) {
          print('❌ Usuario no es administrador, redirigiendo...');
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No tienes permisos para acceder a esta sección. Rol actual: $userRole'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 5),
            ),
          );
          // Usar router en lugar de Navigator.pop()
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              context.go('/dashboard');
            }
          });
        }
      } else {
        print('✅ Usuario autorizado, cargando módulo...');
      }
    } catch (e) {
      print('💥 Error verificando permisos: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error verificando permisos: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isAdmin) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Gestión de Usuarios',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue[800],
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () {
              context.read<UserManagementCubit>().loadAllUsers();
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: Colors.white),
            onPressed: () {
              _showUserManagementSettings(context);
            },
          ),
        ],
      ),
      body: BlocListener<UserManagementCubit, UserManagementState>(
        listener: (context, state) {
          if (state is UserOperationSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.green,
              ),
            );
          } else if (state is UserManagementError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        child: Column(
          children: [
            // Header con estadísticas
            _buildStatsHeader(),
            
            // Barra de búsqueda y filtros
            _buildSearchAndFilters(),
            
            // Lista de usuarios
            Expanded(
              child: BlocBuilder<UserManagementCubit, UserManagementState>(
                builder: (context, state) {
                  if (state is UserManagementLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  
                  if (state is UserManagementError) {
                    return _buildErrorState(state);
                  }
                  
                  if (state is UsersLoaded) {
                    return UserListWidget(
                      users: state.users,
                      onEditUser: _editUser,
                      onDeleteUser: _deleteUser,
                      onChangePassword: _changePassword,
                      onToggleStatus: _toggleUserStatus,
                    );
                  }
                  
                  if (state is UserSearchResults) {
                    return UserListWidget(
                      users: state.results,
                      onEditUser: _editUser,
                      onDeleteUser: _deleteUser,
                      onChangePassword: _changePassword,
                      onToggleStatus: _toggleUserStatus,
                    );
                  }
                  
                  if (state is UsersByRoleLoaded) {
                    return UserListWidget(
                      users: state.users,
                      onEditUser: _editUser,
                      onDeleteUser: _deleteUser,
                      onChangePassword: _changePassword,
                      onToggleStatus: _toggleUserStatus,
                    );
                  }
                  
                  if (state is UsersByStatusLoaded) {
                    return UserListWidget(
                      users: state.users,
                      onEditUser: _editUser,
                      onDeleteUser: _deleteUser,
                      onChangePassword: _changePassword,
                      onToggleStatus: _toggleUserStatus,
                    );
                  }
                  
                  return const Center(
                    child: Text('No hay usuarios disponibles'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createUser(context),
        icon: const Icon(Icons.person_add),
        label: const Text('Nuevo Usuario'),
        backgroundColor: Colors.blue[800],
      ),
    );
  }

  Widget _buildStatsHeader() {
    return BlocBuilder<UserManagementCubit, UserManagementState>(
      builder: (context, state) {
        List<UserEntity> users = [];
        
        if (state is UsersLoaded) {
          users = state.users;
        } else if (state is UserSearchResults) {
          users = state.results;
        } else if (state is UsersByRoleLoaded) {
          users = state.users;
        } else if (state is UsersByStatusLoaded) {
          users = state.users;
        }

        return UserStatsCard(users: users);
      },
    );
  }

  Widget _buildSearchAndFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          UserSearchBar(
            onSearch: (query) {
              setState(() => _searchQuery = query);
              if (query.isNotEmpty) {
                context.read<UserManagementCubit>().searchUsersByCriteria(
                  query: query,
                  role: _selectedRole,
                  status: _selectedStatus,
                );
              } else {
                context.read<UserManagementCubit>().loadAllUsers();
              }
            },
          ),
          const SizedBox(height: 12),
          UserFilters(
            selectedRole: _selectedRole,
            selectedStatus: _selectedStatus,
            selectedDepartment: null,
            availableDepartments: const ['IT', 'HR', 'Finanzas', 'Logística', 'Construcción'],
            onRoleChanged: (role) {
              setState(() => _selectedRole = role);
              _applyFilters();
            },
            onStatusChanged: (status) {
              setState(() => _selectedStatus = status);
              _applyFilters();
            },
            onDepartmentChanged: (department) {
              // Implementar filtro por departamento si es necesario
            },
            onClearFilters: () {
              setState(() {
                _selectedRole = null;
                _selectedStatus = null;
                _searchQuery = '';
              });
              context.read<UserManagementCubit>().loadAllUsers();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(UserManagementError state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.red[400],
          ),
          const SizedBox(height: 16),
          Text(
            'Error',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.red[700],
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            state.message,
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: () {
              context.read<UserManagementCubit>().loadAllUsers();
            },
            icon: const Icon(Icons.refresh),
            label: const Text('Reintentar'),
          ),
        ],
      ),
    );
  }

  void _applyFilters() {
    if (_selectedRole != null || _selectedStatus != null || _searchQuery.isNotEmpty) {
      context.read<UserManagementCubit>().searchUsersByCriteria(
        query: _searchQuery.isNotEmpty ? _searchQuery : null,
        role: _selectedRole,
        status: _selectedStatus,
      );
    } else {
      context.read<UserManagementCubit>().loadAllUsers();
    }
  }

  void _createUser(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<UserManagementCubit>(),
        child: UserFormDialog(
          onCreateUser: (params) {
            context.read<UserManagementCubit>().createNewUser(
              email: params.email,
              fullName: params.fullName,
              password: params.password,
              role: params.role,
              department: params.department,
              phoneNumber: params.phoneNumber,
            );
          },
          onUpdateUser: (userId, params) {
            // No aplica para crear usuario
          },
        ),
      ),
    );
  }

  void _editUser(UserEntity user) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => BlocProvider.value(
        value: context.read<UserManagementCubit>(),
        child: UserFormDialog(
          user: user,
          onCreateUser: (params) {
            // No aplica para editar usuario
          },
          onUpdateUser: (userId, params) {
            context.read<UserManagementCubit>().updateExistingUser(
              id: userId,
              fullName: params.fullName,
              role: params.role,
              status: params.status,
              department: params.department,
              phoneNumber: params.phoneNumber,
            );
          },
        ),
      ),
    );
  }

  void _deleteUser(UserEntity user) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text('¿Estás seguro de que deseas eliminar al usuario ${user.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.read<UserManagementCubit>().deleteExistingUser(user.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }

  void _changePassword(UserEntity user) {
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Cambiar contraseña - ${user.fullName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Nueva contraseña',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: confirmPasswordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Confirmar contraseña',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              if (passwordController.text == confirmPasswordController.text) {
                Navigator.of(dialogContext).pop();
                context.read<UserManagementCubit>().changeUserPassword(
                  userId: user.id,
                  newPassword: passwordController.text,
                  forceChange: true,
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Las contraseñas no coinciden'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Cambiar'),
          ),
        ],
      ),
    );
  }

  void _toggleUserStatus(UserEntity user) {
    final newStatus = user.status == UserStatus.active ? 'desactivar' : 'activar';
    
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('$newStatus usuario'),
        content: Text('¿Estás seguro de que deseas $newStatus al usuario ${user.fullName}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              // Implementar toggle status
              final newStatusEnum = user.status == UserStatus.active 
                  ? UserStatus.inactive 
                  : UserStatus.active;
              
              context.read<UserManagementCubit>().updateExistingUser(
                id: user.id,
                status: newStatusEnum,
              );
            },
            child: Text(newStatus.toUpperCase()),
          ),
        ],
      ),
    );
  }

  void _showUserManagementSettings(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Configuración de Usuarios'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: Icon(Icons.import_export),
              title: Text('Exportar usuarios'),
              subtitle: Text('Descargar lista de usuarios en CSV'),
            ),
            ListTile(
              leading: Icon(Icons.backup),
              title: Text('Respaldo de datos'),
              subtitle: Text('Crear respaldo de información de usuarios'),
            ),
            ListTile(
              leading: Icon(Icons.analytics),
              title: Text('Reportes'),
              subtitle: Text('Ver estadísticas detalladas'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }
}
