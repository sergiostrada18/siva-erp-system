import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/helpers.dart';
import '../../../../shared/components/custom_button.dart';
import '../../../../shared/components/custom_text_field.dart';
import '../../../../shared/components/loading_overlay.dart';
import '../../../../shared/themes/app_theme.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

/// Login page
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLogin() {
    if (_formKey.currentState!.validate()) {
      context.read<AuthBloc>().add(AuthLoginRequested(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ));
    }
  }

  void _onForgotPassword() {
    // TODO: Navigate to forgot password page
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Función de recuperar contraseña próximamente'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          setState(() {
            _isLoading = state is AuthLoading;
          });

          if (state is AuthFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.errorColor,
              ),
            );
          }
        },
        builder: (context, state) {
          return LoadingOverlay(
            isLoading: _isLoading,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(UIConstants.spacingL),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Logo/Title
                        const Icon(
                          Icons.business,
                          size: 80,
                          color: AppTheme.primaryColor,
                        ),
                        const SizedBox(height: UIConstants.spacingM),
                        
                        Text(
                          AppConstants.appName,
                          style: AppTextStyles.h2.copyWith(
                            color: AppTheme.primaryColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        const SizedBox(height: UIConstants.spacingS),
                        
                        Text(
                          'Sistema ERP Integral',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: AppTheme.textSecondary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        
                        const SizedBox(height: UIConstants.spacingXXL),
                        
                        // Email field
                        CustomTextField(
                          controller: _emailController,
                          label: 'Email',
                          hint: 'Ingresa tu email',
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          prefixIcon: Icons.email_outlined,
                          validator: ValidationUtils.validateEmail,
                        ),
                        
                        const SizedBox(height: UIConstants.spacingM),
                        
                        // Password field
                        CustomTextField(
                          controller: _passwordController,
                          label: 'Contraseña',
                          hint: 'Ingresa tu contraseña',
                          obscureText: _obscurePassword,
                          textInputAction: TextInputAction.done,
                          prefixIcon: Icons.lock_outlined,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          validator: ValidationUtils.validatePassword,
                          onSubmitted: (_) => _onLogin(),
                        ),
                        
                        const SizedBox(height: UIConstants.spacingM),
                        
                        // Forgot password link
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _onForgotPassword,
                            child: const Text('¿Olvidaste tu contraseña?'),
                          ),
                        ),
                        
                        const SizedBox(height: UIConstants.spacingL),
                        
                        // Login button
                        CustomButton(
                          text: 'Iniciar Sesión',
                          onPressed: _isLoading ? null : _onLogin,
                          isLoading: _isLoading,
                        ),
                        
                        const SizedBox(height: UIConstants.spacingXL),
                        
                        // Footer
                        Text(
                          'SIVA ERP ${AppConstants.appVersion}',
                          style: AppTextStyles.caption,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}