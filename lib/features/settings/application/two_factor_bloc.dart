import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/features/auth/data/two_factor_service.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';

import 'two_factor_event.dart';
import 'two_factor_state.dart';

class TwoFactorBloc extends Bloc<TwoFactorEvent, TwoFactorState> {
  TwoFactorBloc(this._service) : super(const TwoFactorInitial()) {
    on<LoadTwoFactorStatus>(_onLoadStatus);
    on<StartTotpSetup>(_onStartSetup);
    on<ConfirmTotpSetup>(_onConfirmSetup);
    on<DisableTwoFactor>(_onDisable);
    on<RegenerateRecoveryCodes>(_onRegenerate);
    on<ResetTwoFactorState>(_onReset);
  }

  final TwoFactorService _service;

  Future<void> _onLoadStatus(
    LoadTwoFactorStatus event,
    Emitter<TwoFactorState> emit,
  ) async {
    emit(const TwoFactorStatusLoading());
    final result = await _service.getStatus();
    result.fold(
      (status) => emit(TwoFactorStatusLoaded(status)),
      (error) => emit(TwoFactorError(error)),
    );
  }

  Future<void> _onStartSetup(
    StartTotpSetup event,
    Emitter<TwoFactorState> emit,
  ) async {
    emit(const TwoFactorSetupLoading());
    final result = await _service.startTotpSetup();
    result.fold(
      (setup) => emit(TwoFactorSetupReady(setup)),
      (error) => emit(TwoFactorError(error)),
    );
  }

  Future<void> _onConfirmSetup(
    ConfirmTotpSetup event,
    Emitter<TwoFactorState> emit,
  ) async {
    emit(const TwoFactorEnabling());
    final result = await _service.enableTotp(event.code);
    result.fold(
      (codes) => emit(TwoFactorRecoveryCodesReady(codes: codes, isSetup: true)),
      (error) => emit(TwoFactorError(error)),
    );
  }

  Future<void> _onDisable(
    DisableTwoFactor event,
    Emitter<TwoFactorState> emit,
  ) async {
    emit(const TwoFactorDisabling());
    final result = await _service.disable(
      password: event.password,
      code: event.code,
    );
    result.fold(
      (_) => emit(
        const TwoFactorStatusLoaded(
          TwoFactorStatus(
            totpEnabled: false,
            recoveryCodesRemaining: 0,
            methods: [],
          ),
        ),
      ),
      (error) => emit(TwoFactorError(error)),
    );
  }

  Future<void> _onRegenerate(
    RegenerateRecoveryCodes event,
    Emitter<TwoFactorState> emit,
  ) async {
    final result = await _service.regenerateRecoveryCodes(event.code);
    result.fold(
      (codes) =>
          emit(TwoFactorRecoveryCodesReady(codes: codes, isSetup: false)),
      (error) => emit(TwoFactorError(error)),
    );
  }

  void _onReset(ResetTwoFactorState event, Emitter<TwoFactorState> emit) {
    emit(const TwoFactorInitial());
  }
}
