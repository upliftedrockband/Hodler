import 'package:equatable/equatable.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class LoginEvent extends AuthEvent {
  final String email;
  final String password;
  const LoginEvent({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class RegisterEvent extends AuthEvent {
  final String email;
  final String password;
  const RegisterEvent({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class CheckAuthEvent extends AuthEvent {
  const CheckAuthEvent();
}

class RefreshTokenEvent extends AuthEvent {}

class LogoutEvent extends AuthEvent {}

class VerifyTwoFactorCode extends AuthEvent {
  final String code;
  final TwoFactorMethod method;

  const VerifyTwoFactorCode({required this.code, required this.method});

  @override
  List<Object?> get props => [code, method];
}

class CancelTwoFactor extends AuthEvent {
  const CancelTwoFactor();
}

/// Sends the password the user chose to replace an administrator-issued
/// temporary password.
class CompletePasswordChange extends AuthEvent {
  final String newPassword;

  const CompletePasswordChange({required this.newPassword});

  @override
  List<Object?> get props => [newPassword];
}

/// Leaves the required password change and returns to the login form.
class CancelPasswordChange extends AuthEvent {
  const CancelPasswordChange();
}
