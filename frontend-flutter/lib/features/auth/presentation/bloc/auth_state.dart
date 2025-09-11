import 'package:equatable/equatable.dart';
import '../../domain/entities/user.dart';

/// Authentication state
abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

/// Initial state
class AuthInitial extends AuthState {
  const AuthInitial();
}

/// Loading state
class AuthLoading extends AuthState {
  const AuthLoading();
}

/// Authenticated state
class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);

  final User user;

  @override
  List<Object> get props => [user];
}

/// Unauthenticated state
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

/// Authentication failure state
class AuthFailure extends AuthState {
  const AuthFailure(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}

/// Password reset email sent
class AuthPasswordResetSent extends AuthState {
  const AuthPasswordResetSent();
}

/// Password changed successfully
class AuthPasswordChanged extends AuthState {
  const AuthPasswordChanged();
}

/// Profile updated successfully
class AuthProfileUpdated extends AuthState {
  const AuthProfileUpdated(this.user);

  final User user;

  @override
  List<Object> get props => [user];
}