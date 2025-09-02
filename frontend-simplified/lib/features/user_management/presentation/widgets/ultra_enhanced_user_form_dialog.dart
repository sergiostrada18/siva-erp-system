// 🏗️ Clean Architecture - User Management Module
// 📁 Presentation Layer - Ultra Enhanced User Form Dialog
// ✨ Con validación en tiempo real, animaciones, borradores y progreso visual

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'dart:async';
import '../../domain/entities/user_entity.dart';
import '../../core/user_form_draft_service.dart';
import '../bloc/user_management_cubit.dart';
import '../bloc/user_management_state.dart';

class UltraEnhancedUserFormDialog extends StatefulWidget {
  final UserEntity? user; // null para crear, user para editar
  final Function()? onSuccess;

  const UltraEnhancedUserFormDialog({
    super.key,
    this.user,
    this.onSuccess,
  });

  @override
  State<UltraEnhancedUserFormDialog> createState() => _UltraEnhancedUserFormDialogState();
}

class _UltraEnhancedUserFormDialogState extends State<UltraEnhancedUserFormDialog>
    with TickerProviderStateMixin {
  
  // Controladores del formulario
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _departmentController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Estado del formulario
  UserRole _selectedRole = UserRole.employee;
  UserStatus _selectedStatus = UserStatus.active;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isSubmitting = false;

  // Sistema de errores mejorado
  Map<String, String> _fieldErrors = {};
  String? _generalError;

  // Sistema de validación en tiempo real
  Map<String, bool> _fieldValidStates = {};
  bool _realTimeValidationEnabled = false;

  // Animaciones
  late AnimationController _errorAnimationController;
  late AnimationController _progressAnimationController;
  late Animation<double> _errorShakeAnimation;
  late Animation<double> _progressAnimation;

  // Auto-save de borradores
  Timer? _autoSaveTimer;
  bool _hasUnsavedChanges = false;

  // Indicador de progreso
  double _formCompletionProgress = 0.0;

  bool get _isEditing => widget.user != null;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadInitialData();
    _setupAutoSave();
    _setupRealTimeValidation();
  }

  void _initializeAnimations() {
    // Animación de error (shake)
    _errorAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _errorShakeAnimation = Tween<double>(
      begin: 0.0,
      end: 10.0,
    ).animate(CurvedAnimation(
      parent: _errorAnimationController,
      curve: Curves.elasticIn,
    ));

    // Animación de progreso
    _progressAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _progressAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _progressAnimationController,
      curve: Curves.easeOutCubic,
    ));
  }

  Future<void> _loadInitialData() async {
    if (_isEditing) {
      // Cargar datos del usuario existente
      _loadUserData();
    } else {
      // Intentar cargar borrador guardado
      await _loadDraftData();
    }
    _calculateProgress();
  }

  void _loadUserData() {
    final user = widget.user!;
    _nameController.text = user.fullName;
    _emailController.text = user.email;
    _phoneController.text = user.phoneNumber ?? '';
    _departmentController.text = user.department ?? '';
    _selectedRole = user.role;
    _selectedStatus = user.status;
    _calculateProgress();
  }

  Future<void> _loadDraftData() async {
    final draft = await UserFormDraftService.getCreateUserDraft();
    
    if (draft != null && draft.isRecent && mounted) {
      // Mostrar diálogo para preguntar si quiere cargar el borrador
      final shouldLoadDraft = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.restore, color: Colors.blue),
              SizedBox(width: 8),
              Text('Borrador encontrado'),
            ],
          ),
          content: Text(
            'Se encontró un borrador guardado hace ${_getTimeAgo(draft.savedAt)}. '
            '¿Deseas recuperar los datos?'
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Nuevo formulario'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Recuperar borrador'),
            ),
          ],
        ),
      );

      if (shouldLoadDraft == true) {
        setState(() {
          _nameController.text = draft.fullName;
          _emailController.text = draft.email;
          _phoneController.text = draft.phoneNumber;
          _departmentController.text = draft.department;
          _passwordController.text = draft.password;
          _confirmPasswordController.text = draft.confirmPassword;
          _selectedRole = _parseRole(draft.role);
          _selectedStatus = _parseStatus(draft.status);
        });
        _calculateProgress();
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.restore, color: Colors.white),
                SizedBox(width: 8),
                Text('Borrador recuperado exitosamente'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  void _setupAutoSave() {
    // Auto-guardar cada 30 segundos
    _autoSaveTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (_hasUnsavedChanges && !_isEditing) {
        _saveDraft();
      }
    });

    // Detectar cambios en los campos
    for (final controller in [
      _nameController,
      _emailController,
      _phoneController,
      _departmentController,
      _passwordController,
      _confirmPasswordController,
    ]) {
      controller.addListener(() {
        setState(() {
          _hasUnsavedChanges = true;
        });
        _calculateProgress();
        
        if (_realTimeValidationEnabled) {
          _validateFieldInRealTime(controller);
        }
      });
    }
  }

  void _setupRealTimeValidation() {
    // Habilitar validación en tiempo real después de primera interacción
    Timer(const Duration(seconds: 2), () {
      setState(() {
        _realTimeValidationEnabled = true;
      });
    });
  }

  void _validateFieldInRealTime(TextEditingController controller) {
    String fieldName = '';
    bool isValid = true;
    String? errorMessage;

    // Identificar el campo
    if (controller == _nameController) {
      fieldName = 'fullName';
      if (controller.text.isEmpty) {
        isValid = false;
        errorMessage = 'El nombre es requerido';
      } else if (controller.text.length < 2) {
        isValid = false;
        errorMessage = 'Mínimo 2 caracteres';
      }
    } else if (controller == _emailController) {
      fieldName = 'email';
      if (controller.text.isEmpty) {
        isValid = false;
        errorMessage = 'El email es requerido';
      } else if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(controller.text)) {
        isValid = false;
        errorMessage = 'Formato de email inválido';
      }
    } else if (controller == _passwordController && !_isEditing) {
      fieldName = 'password';
      if (controller.text.isEmpty) {
        isValid = false;
        errorMessage = 'La contraseña es requerida';
      } else if (controller.text.length < 8) {
        isValid = false;
        errorMessage = 'Mínimo 8 caracteres';
      } else if (!RegExp(r'.*\d.*').hasMatch(controller.text)) {
        isValid = false;
        errorMessage = 'Debe contener al menos un número';
      }
    } else if (controller == _phoneController) {
      fieldName = 'phoneNumber';
      if (controller.text.isNotEmpty && !RegExp(r'^\+?[\d\s\-\(\)]+$').hasMatch(controller.text)) {
        isValid = false;
        errorMessage = 'Formato de teléfono inválido';
      }
    }

    setState(() {
      _fieldValidStates[fieldName] = isValid;
      if (isValid) {
        _fieldErrors.remove(fieldName);
      } else if (errorMessage != null) {
        _fieldErrors[fieldName] = errorMessage;
      }
    });
  }

  void _calculateProgress() {
    int completedFields = 0;
    int totalFields = _isEditing ? 4 : 6; // Editar: nombre, teléfono, departamento, rol. Crear: + email, contraseña

    if (_nameController.text.isNotEmpty) completedFields++;
    if (!_isEditing && _emailController.text.isNotEmpty) completedFields++;
    if (_phoneController.text.isNotEmpty) completedFields++;
    if (_departmentController.text.isNotEmpty) completedFields++;
    if (!_isEditing && _passwordController.text.isNotEmpty) completedFields++;
    if (!_isEditing && _confirmPasswordController.text.isNotEmpty) completedFields++;

    final newProgress = completedFields / totalFields;
    
    if (newProgress != _formCompletionProgress) {
      setState(() {
        _formCompletionProgress = newProgress;
      });
      _progressAnimationController.animateTo(_formCompletionProgress);
    }
  }

  Future<void> _saveDraft() async {
    final draft = UserFormDraft(
      fullName: _nameController.text,
      email: _emailController.text,
      phoneNumber: _phoneController.text,
      department: _departmentController.text,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      role: _selectedRole.toString(),
      status: _selectedStatus.toString(),
      savedAt: DateTime.now(),
    );

    if (!draft.isEmpty) {
      if (_isEditing) {
        await UserFormDraftService.saveEditUserDraft(widget.user!.id, draft);
      } else {
        await UserFormDraftService.saveCreateUserDraft(draft);
      }
      
      setState(() {
        _hasUnsavedChanges = false;
      });
    }
  }

  @override
  void dispose() {
    _autoSaveTimer?.cancel();
    _errorAnimationController.dispose();
    _progressAnimationController.dispose();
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
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          constraints: const BoxConstraints(maxWidth: 500, maxHeight: 750),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              _buildProgressIndicator(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: AnimatedBuilder(
                    animation: _errorShakeAnimation,
                    builder: (context, child) {
                      return Transform.translate(
                        offset: Offset(_errorShakeAnimation.value, 0),
                        child: _buildForm(),
                      );
                    },
                  ),
                ),
              ),
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progreso del formulario',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${(_formCompletionProgress * 100).round()}%',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AnimatedBuilder(
            animation: _progressAnimation,
            builder: (context, child) {
              return LinearProgressIndicator(
                value: _progressAnimation.value,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  _formCompletionProgress < 0.5
                      ? Colors.orange
                      : _formCompletionProgress < 0.8
                          ? Colors.blue
                          : Colors.green,
                ),
              );
            },
          ),
          if (_hasUnsavedChanges && !_isEditing) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.auto_awesome, size: 12, color: Colors.blue[600]),
                const SizedBox(width: 4),
                Text(
                  'Guardado automático activado',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.blue[600],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  void _handleStateChanges(BuildContext context, UserManagementState state) {
    setState(() {
      _isSubmitting = state is UserManagementLoading;
    });

    if (state is UserManagementValidationError) {
      // Activar animación de error
      _errorAnimationController.forward().then((_) {
        _errorAnimationController.reverse();
      });

      setState(() {
        _fieldErrors = state.fieldErrors;
        _generalError = state.message;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.warning_amber, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(state.message)),
            ],
          ),
          backgroundColor: Colors.orange[600],
          duration: const Duration(seconds: 4),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else if (state is UserManagementRecoverableError) {
      setState(() {
        _fieldErrors = {};
        _generalError = state.message;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 8),
              Expanded(child: Text(state.message)),
              TextButton(
                onPressed: () {
                  context.read<UserManagementCubit>().retryFromRecoverableError();
                },
                child: const Text(
                  'REINTENTAR',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.red[600],
          duration: const Duration(seconds: 6),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else if (state is UserOperationSuccess) {
      // Limpiar borrador después del éxito
      if (_isEditing) {
        UserFormDraftService.clearEditUserDraft(widget.user!.id);
      } else {
        UserFormDraftService.clearCreateUserDraft();
      }

      setState(() {
        _fieldErrors = {};
        _generalError = null;
        _hasUnsavedChanges = false;
      });

      Navigator.of(context).pop();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_outline, color: Colors.white),
              const SizedBox(width: 8),
              Text(state.message),
            ],
          ),
          backgroundColor: Colors.green[600],
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );

      widget.onSuccess?.call();
    } else if (state is UserManagementError) {
      _errorAnimationController.forward().then((_) {
        _errorAnimationController.reverse();
      });

      setState(() {
        _fieldErrors = {};
        _generalError = state.message;
      });

      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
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
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              _isEditing ? Icons.edit : Icons.person_add,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isEditing ? 'Editar Usuario' : 'Crear Nuevo Usuario',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _isEditing ? 'Modifica los datos del usuario' : 'Completa todos los campos requeridos',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () async {
              if (_hasUnsavedChanges && !_isEditing) {
                final shouldSave = await _showUnsavedChangesDialog();
                if (shouldSave == true) {
                  await _saveDraft();
                }
              }
              if (mounted) {
                Navigator.of(context).pop();
              }
            },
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
          // Mostrar error general con animación
          if (_generalError != null) ...[
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red[50],
                border: Border.all(color: Colors.red[200]!),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline, color: Colors.red[600], size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _generalError!,
                      style: TextStyle(color: Colors.red[700], fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
          ],

          _buildEnhancedTextField(
            controller: _nameController,
            label: 'Nombre Completo',
            icon: Icons.person,
            fieldKey: 'fullName',
            isRequired: true,
          ),
          const SizedBox(height: 20),

          _buildEnhancedTextField(
            controller: _emailController,
            label: 'Email',
            icon: Icons.email,
            keyboardType: TextInputType.emailAddress,
            enabled: !_isEditing,
            fieldKey: 'email',
            isRequired: true,
          ),
          const SizedBox(height: 20),

          _buildEnhancedTextField(
            controller: _phoneController,
            label: 'Teléfono',
            icon: Icons.phone,
            keyboardType: TextInputType.phone,
            fieldKey: 'phoneNumber',
          ),
          const SizedBox(height: 20),

          _buildEnhancedTextField(
            controller: _departmentController,
            label: 'Departamento',
            icon: Icons.business,
            fieldKey: 'department',
          ),
          const SizedBox(height: 20),

          _buildEnhancedRoleDropdown(),
          const SizedBox(height: 20),

          if (_isEditing) ...[
            _buildEnhancedStatusDropdown(),
            const SizedBox(height: 20),
          ],

          if (!_isEditing) ...[
            _buildEnhancedPasswordField(),
            const SizedBox(height: 20),
            _buildEnhancedConfirmPasswordField(),
          ],
        ],
      ),
    );
  }

  Widget _buildEnhancedTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    bool enabled = true,
    required String fieldKey,
    bool isRequired = false,
  }) {
    final hasError = _fieldErrors.containsKey(fieldKey);
    final isValid = _fieldValidStates[fieldKey] == true;
    final hasContent = controller.text.isNotEmpty;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        enabled: enabled,
        decoration: InputDecoration(
          labelText: label + (isRequired ? ' *' : ''),
          prefixIcon: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              icon,
              color: hasError 
                ? Colors.red 
                : isValid 
                  ? Colors.green 
                  : Colors.grey[600],
            ),
          ),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (hasContent && _realTimeValidationEnabled)
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Icon(
                    isValid ? Icons.check_circle : Icons.error,
                    color: isValid ? Colors.green : Colors.red,
                    size: 20,
                    key: ValueKey(isValid),
                  ),
                ),
              if (suffixIcon != null) suffixIcon,
              const SizedBox(width: 8),
            ],
          ),
          errorText: _fieldErrors[fieldKey],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: hasError 
                ? Colors.red 
                : isValid && hasContent
                  ? Colors.green 
                  : Colors.grey[300]!,
              width: hasError || (isValid && hasContent) ? 2 : 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(
              color: hasError ? Colors.red : Colors.blue[500]!,
              width: 2,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: Colors.red, width: 2),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          filled: !enabled,
          fillColor: enabled ? null : Colors.grey[50],
          labelStyle: TextStyle(
            color: hasError ? Colors.red : Colors.grey[700],
          ),
        ),
        validator: (value) => _validateField(fieldKey, value),
      ),
    );
  }

  Widget _buildEnhancedPasswordField() {
    final hasContent = _passwordController.text.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildEnhancedTextField(
          controller: _passwordController,
          label: 'Contraseña',
          icon: Icons.lock,
          obscureText: _obscurePassword,
          fieldKey: 'password',
          isRequired: true,
          suffixIcon: IconButton(
            icon: Icon(_obscurePassword ? Icons.visibility : Icons.visibility_off),
            onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
          ),
        ),
        if (hasContent && !_isEditing) ...[
          const SizedBox(height: 8),
          _buildPasswordStrengthIndicator(),
        ],
      ],
    );
  }

  Widget _buildPasswordStrengthIndicator() {
    final password = _passwordController.text;
    int strength = 0;
    List<String> requirements = [];

    if (password.length >= 8) {
      strength++;
    } else {
      requirements.add('8 caracteres mínimo');
    }

    if (RegExp(r'.*\d.*').hasMatch(password)) {
      strength++;
    } else {
      requirements.add('un número');
    }

    Color strengthColor = Colors.red;
    String strengthText = 'Débil';

    if (strength >= 2) {
      strengthColor = Colors.green;
      strengthText = 'Fuerte';
    } else if (strength == 1) {
      strengthColor = Colors.orange;
      strengthText = 'Media';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Fortaleza: ',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
            Text(
              strengthText,
              style: TextStyle(
                fontSize: 12,
                color: strengthColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        LinearProgressIndicator(
          value: strength / 2,
          backgroundColor: Colors.grey[200],
          valueColor: AlwaysStoppedAnimation<Color>(strengthColor),
        ),
        if (requirements.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'Falta: ${requirements.join(', ')}',
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey[600],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildEnhancedConfirmPasswordField() {
    return _buildEnhancedTextField(
      controller: _confirmPasswordController,
      label: 'Confirmar Contraseña',
      icon: Icons.lock_outline,
      obscureText: _obscureConfirmPassword,
      fieldKey: 'confirmPassword',
      isRequired: true,
      suffixIcon: IconButton(
        icon: Icon(_obscureConfirmPassword ? Icons.visibility : Icons.visibility_off),
        onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
      ),
    );
  }

  Widget _buildEnhancedRoleDropdown() {
    return DropdownButtonFormField<UserRole>(
      value: _selectedRole,
      decoration: InputDecoration(
        labelText: 'Rol *',
        prefixIcon: const Icon(Icons.admin_panel_settings),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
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

  Widget _buildEnhancedStatusDropdown() {
    return DropdownButtonFormField<UserStatus>(
      value: _selectedStatus,
      decoration: InputDecoration(
        labelText: 'Estado',
        prefixIcon: const Icon(Icons.toggle_on),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide(color: Colors.blue[500]!),
        ),
      ),
      items: UserStatus.values.map((status) {
        return DropdownMenuItem<UserStatus>(
          value: status,
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: _getStatusColor(status),
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(_getStatusDisplayName(status)),
            ],
          ),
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
          bottomLeft: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Row(
        children: [
          if (_hasUnsavedChanges && !_isEditing)
            Expanded(
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, size: 16, color: Colors.blue[600]),
                  const SizedBox(width: 4),
                  Text(
                    'Guardado automático',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.blue[600],
                    ),
                  ),
                ],
              ),
            )
          else
            const Spacer(),
          TextButton(
            onPressed: _isSubmitting ? null : () async {
              if (_hasUnsavedChanges && !_isEditing) {
                final shouldSave = await _showUnsavedChangesDialog();
                if (shouldSave == true) {
                  await _saveDraft();
                }
              }
              if (mounted) {
                Navigator.of(context).pop();
              }
            },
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
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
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
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_isEditing ? Icons.update : Icons.add),
                      const SizedBox(width: 8),
                      Text(_isEditing ? 'Actualizar' : 'Crear'),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showUnsavedChangesDialog() async {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Row(
          children: [
            Icon(Icons.save, color: Colors.blue),
            SizedBox(width: 8),
            Text('Cambios sin guardar'),
          ],
        ),
        content: const Text(
          '¿Deseas guardar los cambios como borrador antes de salir?'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Descartar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Guardar borrador'),
          ),
        ],
      ),
    );
  }

  String? _validateField(String fieldKey, String? value) {
    switch (fieldKey) {
      case 'fullName':
        if (value?.isEmpty ?? true) return 'El nombre es requerido';
        if (value!.length < 2) return 'Mínimo 2 caracteres';
        break;
      case 'email':
        if (value?.isEmpty ?? true) return 'El email es requerido';
        if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value!)) {
          return 'Email inválido';
        }
        break;
      case 'password':
        if (!_isEditing) {
          if (value?.isEmpty ?? true) return 'La contraseña es requerida';
          if (value!.length < 8) return 'Mínimo 8 caracteres';
          if (!RegExp(r'.*\d.*').hasMatch(value)) return 'Debe contener un número';
        }
        break;
      case 'confirmPassword':
        if (!_isEditing) {
          if (value?.isEmpty ?? true) return 'Confirme la contraseña';
          if (value != _passwordController.text) return 'Las contraseñas no coinciden';
        }
        break;
      case 'phoneNumber':
        if (value != null && value.isNotEmpty) {
          if (!RegExp(r'^\+?[\d\s\-\(\)]+$').hasMatch(value)) {
            return 'Formato inválido';
          }
        }
        break;
    }
    return null;
  }

  void _submitForm() async {
    // Limpiar errores previos
    setState(() {
      _fieldErrors = {};
      _generalError = null;
    });

    // Validar formulario localmente
    if (_formKey.currentState?.validate() ?? false) {
      final cubit = context.read<UserManagementCubit>();
      
      if (_isEditing) {
        cubit.updateExistingUser(
          id: widget.user!.id,
          fullName: _nameController.text.trim(),
          role: _selectedRole,
          status: _selectedStatus,
          department: _departmentController.text.trim().isEmpty ? null : _departmentController.text.trim(),
          phoneNumber: _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        );
      } else {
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

  // Métodos auxiliares
  String _getRoleDisplayName(UserRole role) {
    switch (role) {
      case UserRole.admin: return 'Administrador';
      case UserRole.manager: return 'Gerente';
      case UserRole.employee: return 'Empleado';
      case UserRole.viewer: return 'Visor';
      case UserRole.itManager: return 'Gerente IT';
      case UserRole.itTechnician: return 'Técnico IT';
    }
  }

  String _getStatusDisplayName(UserStatus status) {
    switch (status) {
      case UserStatus.active: return 'Activo';
      case UserStatus.inactive: return 'Inactivo';
      case UserStatus.suspended: return 'Suspendido';
      case UserStatus.pending: return 'Pendiente';
    }
  }

  Color _getStatusColor(UserStatus status) {
    switch (status) {
      case UserStatus.active: return Colors.green;
      case UserStatus.inactive: return Colors.grey;
      case UserStatus.suspended: return Colors.red;
      case UserStatus.pending: return Colors.orange;
    }
  }

  UserRole _parseRole(String roleString) {
    for (final role in UserRole.values) {
      if (role.toString() == roleString) return role;
    }
    return UserRole.employee;
  }

  UserStatus _parseStatus(String statusString) {
    for (final status in UserStatus.values) {
      if (status.toString() == statusString) return status;
    }
    return UserStatus.active;
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutos';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} horas';
    } else {
      return '${difference.inDays} días';
    }
  }
}
