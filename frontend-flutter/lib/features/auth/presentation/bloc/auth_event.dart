import 'package:equatable/equatable.dart';

/// Authentication events
abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

/// Check authentication status
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

/// Login event
class AuthLoginRequested extends AuthEvent {
  const AuthLoginRequested({
    required this.email,
    required this.password,
  });

  final String email;
  final String password;

  @override
  List<Object> get props => [email, password];
}

/// Logout event
class AuthLogoutRequested extends AuthEvent {
  const AuthLogoutRequested();
}

/// Refresh token event
class AuthRefreshTokenRequested extends AuthEvent {
  const AuthRefreshTokenRequested();
}

/// Forgot password event
class AuthForgotPasswordRequested extends AuthEvent {
  const AuthForgotPasswordRequested({
    required this.email,
  });

  final String email;

  @override
  List<Object> get props => [email];
}

/// Reset password event
class AuthResetPasswordRequested extends AuthEvent {
  const AuthResetPasswordRequested({
    required this.token,
    required this.newPassword,
  });

  final String token;
  final String newPassword;

  @override
  List<Object> get props => [token, newPassword];
}

/// Change password event
class AuthChangePasswordRequested extends AuthEvent {
  const AuthChangePasswordRequested({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;

  @override
  List<Object> get props => [currentPassword, newPassword];
}

/// Update profile event
class AuthUpdateProfileRequested extends AuthEvent {
  const AuthUpdateProfileRequested({
    required this.userId,
    this.fullName,
    this.email,
  });

  final String userId;
  final String? fullName;
  final String? email;

  @override
  List<Object?> get props => [userId, fullName, email];
}

/// Delete account event
class AuthDeleteAccountRequested extends AuthEvent {
  const AuthDeleteAccountRequested({
    required this.password,
  });

  final String password;

  @override
  List<Object> get props => [password];
}