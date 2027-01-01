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

/// The stored session could not be verified because the server was
/// unreachable or timed out. Tokens are kept so a retry can restore the
/// session without signing in again.
class AuthConnectionFailure extends AuthState {
  /// An [AuthErrorKeys] value explaining the failure.
  final String messageKey;

  const AuthConnectionFailure({required this.messageKey});

  @override
  List<Object?> get props => [messageKey];
}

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

/// The account signed in with a temporary password that an administrator
/// issued. No session exists yet: the user must choose a new password, which
/// is sent with [token] to `POST /api/Auth/password/complete`.
abstract class AuthPasswordChangeState extends AuthState {
  final String token;
  final String? email;

  const AuthPasswordChangeState({required this.token, this.email});

  @override
  List<Object?> get props => [token, email];
}

class AuthPasswordChangeRequired extends AuthPasswordChangeState {
  const AuthPasswordChangeRequired({required super.token, super.email});
}

class AuthPasswordChangeSubmitting extends AuthPasswordChangeState {
  const AuthPasswordChangeSubmitting({required super.token, super.email});
}

/// The server refused the new password. [serverMessage] is the plain-text
/// reason the API returned (for example a password policy violation); when it
/// is absent, [messageKey] is an [AuthErrorKeys] value.
class AuthPasswordChangeError extends AuthPasswordChangeState {
  final String? serverMessage;
  final String messageKey;

  const AuthPasswordChangeError({
    required super.token,
    required this.messageKey,
    this.serverMessage,
    super.email,
  });

  @override
  List<Object?> get props => [...super.props, serverMessage, messageKey];
}

class AuthError extends AuthState {
  final String message;

  /// The plain-text reason returned by the API for a rejected request (for
  /// example a password policy violation or closed registration). When it is
  /// present, the UI shows it instead of the generic [message] key.
  final String? serverMessage;

  const AuthError({required this.message, this.serverMessage});

  @override
  List<Object?> get props => [message, serverMessage];
}
