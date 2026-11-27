import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthUserCreated extends AuthState {
  static const message = 'User registered successfully!';
  const AuthUserCreated();
  @override
  List<Object?> get props => [message];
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

class AuthError extends AuthState {
  final String message;
  const AuthError({required this.message});
  @override
  List<Object?> get props => [message];
}
