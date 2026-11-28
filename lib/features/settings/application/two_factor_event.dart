import 'package:equatable/equatable.dart';

abstract class TwoFactorEvent extends Equatable {
  const TwoFactorEvent();

  @override
  List<Object?> get props => [];
}

class LoadTwoFactorStatus extends TwoFactorEvent {
  const LoadTwoFactorStatus();
}

class StartTotpSetup extends TwoFactorEvent {
  const StartTotpSetup();
}

class ConfirmTotpSetup extends TwoFactorEvent {
  final String code;

  const ConfirmTotpSetup(this.code);

  @override
  List<Object?> get props => [code];
}

class DisableTwoFactor extends TwoFactorEvent {
  final String password;
  final String code;

  const DisableTwoFactor({required this.password, required this.code});

  @override
  List<Object?> get props => [password, code];
}

class RegenerateRecoveryCodes extends TwoFactorEvent {
  final String code;

  const RegenerateRecoveryCodes(this.code);

  @override
  List<Object?> get props => [code];
}

class ResetTwoFactorState extends TwoFactorEvent {
  const ResetTwoFactorState();
}
