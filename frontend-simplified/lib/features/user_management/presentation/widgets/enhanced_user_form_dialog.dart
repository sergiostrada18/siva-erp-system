// 🏗️ Clean Architecture - User Management Module
// 📁 Presentation Layer - Enhanced User Form Dialog Widget

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user_entity.dart';
import '../bloc/user_management_cubit.dart';
import '../bloc/user_management_state.dart';

class EnhancedUserFormDialog extends StatefulWidget {
  final UserEntity? user; // null para crear, user para editar
  final Function()? onSuccess;

  const EnhancedUserFormDialog({
    super.key,
    this.user,
    this.onSuccess,
  });

  @override
  State<EnhancedUserFormDialog> createState() => _EnhancedUserFormDialogState();
}

class _EnhancedUserFormDialogState extends State<EnhancedUserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _departmentController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  UserRole _selectedRole = UserRole.employee;
  UserStatus _selectedStatus = UserStatus.active;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;

  // Errores de validación por campo
  Map<String, String> _fieldErrors = {};
  String? _generalError;

  bool get _isEditing => widget.user != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      _loadUserData();
    }
  }

  void _loadUserData() {
    final user = widget.user!;
    _nameController.text = user.fullName;
    _emailController.text = user.email;
    _phoneController.text = user.phoneNumber ?? '';
    _departmentController.text = user.department ?? '';
    _selectedRole = user.role;
    _selectedStatus = user.status;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _departmentController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<UserManagementCubit, UserManagementState>(
      listener: _handleStateChanges,
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 700),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: _buildForm(),
                ),
              ),
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  void _handleStateChanges(BuildContext context, UserManagementState state) {
    setState(() {
      _isSubmitting = state is UserManagementLoading;
    });

    if (state is UserManagementValidationError) {
      // Mostrar errores de validación específicos por campo
      setState(() {
        _fieldErrors = state.fieldErrors;
        _generalError = state.message;
      });
      
      // Mostrar snackbar con mensaje general
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.message),
          backgroundColor: Colors.orange[600],
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (state is UserManagementRecoverableError) {
      // Error recuperable - mantener formulario abierto
      setState(() {
        _fieldErrors = {};
        _generalError = state.message;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.warning, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(state.message)),
              TextButton(
                onPressed: () {
                  context.read<UserManagementCubit>().retryFromRecoverableError();
                },
                child: const Text(
                  'REINTENTAR',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red[600],
          duration: const Duration(seconds: 5),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } else if (state is UserOperationSuccess) {
      // Éxito - cerrar diálogo
      setState(() {
        _fieldErrors = {};
        _generalError = null;
      });

      Navigator.of(context).pop();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 8),
              Text(state.message),
            ],
          ),
          backgroundColor: Colors.green[600],
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );

      widget.onSuccess?.call();
    } else if (state is UserManagementError) {
      // Error crítico - mostrar diálogo de error pero mantener formulario
      setState(() {
        _fieldErrors = {};
        _generalError = state.message;
      });

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.error, color: Colors.red),
              SizedBox(width: 8),
              Text('Error'),
            ],
          ),
          content: Text(state.message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Entendido'),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildHeader() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.blue[700]!, Colors.blue[500]!],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Icon(
            _isEditing ? Icons.edit : Icons.person_add,
            color: Colors.white,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _isEditing ? 'Editar Usuario' : 'Crear Nuevo Usuario',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Mostrar error general si existe
          if (_generalError != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red[50],
                border: Border.all(color: Colors.red[200]!),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red[600], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _generalError!,
                      style: TextStyle(color: Colors.red[700]),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],

          _buildTextField(
            controller: _nameController,
            label: 'Nombre Completo',
            icon: Icons.person,
            errorText: _fieldErrors['fullName'],
            validator: (value) {
              if (value?.isEmpty ?? true) {
                return 'El nombre es requerido';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          _buildTextField(
            controller: _emailController,
            label: 'Email',
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            enabled: !_isEditing, // No editable en modo edición
            errorText: _fieldErrors['email'],
            validator: (value) {
              if (value?.isEmpty ?? true) {
                return 'El email es requerido';
              }
              if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
                return 'Email inválido';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          _buildTextField(
            controller: _phoneController,
            label: 'Teléfono',
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
            errorText: _fieldErrors['phoneNumber'],
          ),
          const SizedBox(height: 16),

          _buildTextField(
            controller: _departmentController,
            label: 'Departamento',
            icon: Icons.business,
            errorText: _fieldErrors['department'],
          ),
          const SizedBox(height: 16),

          _buildRoleDropdown(),
          const SizedBox(height: 16),

          if (_isEditing) ...[
            _buildStatusDropdown(),
            const SizedBox(height: 16),
          ],

          if (!_isEditing) ...[
            _buildPasswordField(),
            const SizedBox(height: 16),
            _buildConfirmPasswordField(),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    bool obscureText = false,
    Widget? suffixIcon,
    bool enabled = true,
    String? errorText,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      obscureText: obscureText,
      enabled: enabled,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        errorText: errorText, // Error específico del servidor
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: errorText != null ? Colors.red : Colors.grey[300]!,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: errorText != null ? Colors.red : Colors.blue[500]!,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.red),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[200]!),
        ),
        filled: !enabled,
        fillColor: enabled ? null : Colors.grey[50],
      ),
    );
  }

  Widget _buildPasswordField() {
    return _buildTextField(
      controller: _passwordController,
      label: 'Contraseña',
      icon: Icons.lock,
      obscureText: _obscurePassword,
      errorText: _fieldErrors['password'],
      suffixIcon: IconButton(
        icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
      ),
      validator: (value) {
        if (value?.isEmpty ?? true) {
          return 'La contraseña es requerida';
        }
        if (value!.length < 8) {
          return 'Mínimo 8 caracteres';
        }
        if (!RegExp(r'.*\d.*').hasMatch(value)) {
          return 'Debe contener al menos un número';
        }
        return null;
      },
    );
  }

  Widget _buildConfirmPasswordField() {
    return _buildTextField(
      controller: _confirmPasswordController,
      label: 'Confirmar Contraseña',
      icon: Icons.lock_outline,
      obscureText: _obscureConfirmPassword,
      suffixIcon: IconButton(
        icon: Icon(_obscureConfirmPassword ? Icons.visibility : Icons.visibility_off),
        onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
      ),
      validator: (value) {
        if (value?.isEmpty ?? true) {
          return 'Confirme la contraseña';
        }
        if (value != _passwordController.text) {
          return 'Las contraseñas no coinciden';
        }
        return null;
      },
    );
  }

  Widget _buildRoleDropdown() {
    return DropdownButtonFormField<UserRole>(
      value: _selectedRole,
      decoration: InputDecoration(
        labelText: 'Rol',
        prefixIcon: const Icon(Icons.admin_panel_settings),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue[500]!),
        ),
      ),
      items: UserRole.values.map((role) {
        return DropdownMenuItem<UserRole>(
          value: role,
          child: Text(_getRoleDisplayName(role)),
        );
      }).toList(),
      onChanged: (value) => setState(() => _selectedRole = value!),
      validator: (value) {
        if (value == null) {
          return 'Seleccione un rol';
        }
        return null;
      },
    );
  }

  Widget _buildStatusDropdown() {
    return DropdownButtonFormField<UserStatus>(
      value: _selectedStatus,
      decoration: InputDecoration(
        labelText: 'Estado',
        prefixIcon: const Icon(Icons.toggle_on),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.blue[500]!),
        ),
      ),
      items: UserStatus.values.map((status) {
        return DropdownMenuItem<UserStatus>(
          value: status,
          child: Text(_getStatusDisplayName(status)),
        );
      }).toList(),
      onChanged: (value) => setState(() => _selectedStatus = value!),
    );
  }

  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(16),
          bottomRight: Radius.circular(16),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            child: const Text('Cancelar'),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: _isSubmitting ? null : _submitForm,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: _isSubmitting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : Text(_isEditing ? 'Actualizar' : 'Crear'),
          ),
        ],
      ),
    );
  }

  void _submitForm() {
    // Limpiar errores previos
    setState(() {
      _fieldErrors = {};
      _generalError = null;
    });

    // Validar formulario localmente primero
    if (_formKey.currentState?.validate() ?? false) {
      final cubit = context.read<UserManagementCubit>();
      
      if (_isEditing) {
        // Actualizar usuario existente
        cubit.updateExistingUser(
          id: widget.user!.id,
          fullName: _nameController.text.trim(),
          role: _selectedRole,
          status: _selectedStatus,
          department: _departmentController.text.trim().isEmpty ? null : _departmentController.text.trim(),
          phoneNumber: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        );
      } else {
        // Crear nuevo usuario
        cubit.createNewUser(
          email: _emailController.text.trim(),
          fullName: _nameController.text.trim(),
          password: _passwordController.text,
          role: _selectedRole,
          department: _departmentController.text.trim().isEmpty ? null : _departmentController.text.trim(),
          phoneNumber: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        );
      }
    }
  }

  String _getRoleDisplayName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrador';
      case UserRole.manager:
        return 'Gerente';
      case UserRole.employee:
        return 'Empleado';
      case UserRole.viewer:
        return 'Visor';
      case UserRole.itManager:
        return 'Gerente IT';
      case UserRole.itTechnician:
        return 'Técnico IT';
    }
  }

  String _getStatusDisplayName(UserStatus status) {
    switch (status) {
      case UserStatus.active:
        return 'Activo';
      case UserStatus.inactive:
        return 'Inactivo';
      case UserStatus.suspended:
        return 'Suspendido';
      case UserStatus.pending:
        return 'Pendiente';
    }
  }
}
