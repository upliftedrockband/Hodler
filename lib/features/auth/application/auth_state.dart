import 'package:equatable/equatable.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

/// An interactive login or registration request is in flight. The login form
/// stays mounted so its fields are not lost if the request fails.
class AuthSubmitting extends AuthState {}

class AuthUserCreated extends AuthState {
  const AuthUserCreated();
}

class AuthAuthenticated extends AuthState {
  /// Normalized identity of the signed-in account, used to bind local
  /// biometric enrolment to its owner.
  final String? accountKey;

  /// True when the session came from stored tokens (app start) rather than an
  /// interactive password login.
  final bool restored;

  const AuthAuthenticated({this.accountKey, this.restored = false});

  @override
  List<Object?> get props => [accountKey, restored];
}

class AuthUnauthenticated extends AuthState {}

abstract class AuthTwoFactorState extends AuthState {
  final String token;
  final String? email;
  final List<TwoFactorMethod> methods;

  const AuthTwoFactorState({
    required this.token,
    required this.methods,
    this.email,
  });

  @override
  List<Object?> get props => [token, email, methods];
}

class AuthTwoFactorRequired extends AuthTwoFactorState {
  const AuthTwoFactorRequired({
    required super.token,
    required super.methods,
    super.email,
  });
}

class AuthTwoFactorVerifying extends AuthTwoFactorState {
  const AuthTwoFactorVerifying({
    required super.token,
    required super.methods,
    super.email,
  });
}

class AuthTwoFactorError extends AuthTwoFactorState {
  final String messageKey;

  const AuthTwoFactorError({
    required super.token,
    required super.methods,
    required this.messageKey,
    super.email,
  });

  @override
  List<Object?> get props => [...super.props, messageKey];
}

class AuthError extends AuthState {
  final String message;
  const AuthError({required this.message});
  @override
  List<Object?> get props => [message];
}
