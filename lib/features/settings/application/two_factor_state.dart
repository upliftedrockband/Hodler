import 'package:equatable/equatable.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';

abstract class TwoFactorState extends Equatable {
  const TwoFactorState();

  @override
  List<Object?> get props => [];
}

class TwoFactorInitial extends TwoFactorState {
  const TwoFactorInitial();
}

class TwoFactorStatusLoading extends TwoFactorState {
  const TwoFactorStatusLoading();
}

class TwoFactorStatusLoaded extends TwoFactorState {
  final TwoFactorStatus status;

  const TwoFactorStatusLoaded(this.status);

  @override
  List<Object?> get props => [status];
}

class TwoFactorSetupLoading extends TwoFactorState {
  const TwoFactorSetupLoading();
}

class TwoFactorSetupReady extends TwoFactorState {
  final TwoFactorSetup setup;

  const TwoFactorSetupReady(this.setup);

  @override
  List<Object?> get props => [setup];
}

class TwoFactorEnabling extends TwoFactorState {
  const TwoFactorEnabling();
}

class TwoFactorRecoveryCodesReady extends TwoFactorState {
  final List<String> codes;
  final bool isSetup;

  const TwoFactorRecoveryCodesReady({
    required this.codes,
    required this.isSetup,
  });

  @override
  List<Object?> get props => [codes, isSetup];
}

class TwoFactorDisabling extends TwoFactorState {
  const TwoFactorDisabling();
}

class TwoFactorError extends TwoFactorState {
  final String messageKey;

  const TwoFactorError(this.messageKey);

  @override
  List<Object?> get props => [messageKey];
}
