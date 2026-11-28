import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/auth/data/two_factor_service.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';
import 'package:hodler/features/settings/application/two_factor_bloc.dart';
import 'package:hodler/features/settings/application/two_factor_event.dart';
import 'package:hodler/features/settings/application/two_factor_state.dart';

class FakeTwoFactorService extends TwoFactorService {
  FakeTwoFactorService() : super(Dio());

  Either<TwoFactorStatus, String>? statusResult;
  Either<TwoFactorSetup, String>? setupResult;
  Either<List<String>, String>? enableResult;
  Either<bool, String>? disableResult;
  Either<List<String>, String>? regenerateResult;

  @override
  Future<Either<TwoFactorStatus, String>> getStatus() async =>
      statusResult ?? const Right(TwoFactorErrorKeys.generic);

  @override
  Future<Either<TwoFactorSetup, String>> startTotpSetup() async =>
      setupResult ?? const Right(TwoFactorErrorKeys.setupFailed);

  @override
  Future<Either<List<String>, String>> enableTotp(String code) async =>
      enableResult ?? const Right(TwoFactorErrorKeys.enableFailed);

  @override
  Future<Either<bool, String>> disable({
    required String password,
    required String code,
  }) async => disableResult ?? const Right(TwoFactorErrorKeys.disableFailed);

  @override
  Future<Either<List<String>, String>> regenerateRecoveryCodes(
    String code,
  ) async =>
      regenerateResult ?? const Right(TwoFactorErrorKeys.recoveryCodesFailed);
}

void main() {
  const enabledStatus = TwoFactorStatus(
    totpEnabled: true,
    recoveryCodesRemaining: 7,
    methods: [TwoFactorMethod.totp, TwoFactorMethod.recoveryCode],
  );

  test('LoadTwoFactorStatus emits the enabled state', () async {
    final service = FakeTwoFactorService()
      ..statusResult = const Left(enabledStatus);
    final bloc = TwoFactorBloc(service);

    final loaded = bloc.stream.firstWhere(
      (state) => state is TwoFactorStatusLoaded,
    );
    bloc.add(const LoadTwoFactorStatus());

    final state = await loaded as TwoFactorStatusLoaded;
    expect(state.status.totpEnabled, isTrue);
    expect(state.status.recoveryCodesRemaining, 7);
    await bloc.close();
  });

  test('StartTotpSetup emits setup data', () async {
    final service = FakeTwoFactorService()
      ..setupResult = const Left(
        TwoFactorSetup(
          sharedKey: 'ABCDEF',
          authenticatorUri: 'otpauth://totp/Hodler:user?secret=ABCDEF',
        ),
      );
    final bloc = TwoFactorBloc(service);

    final ready = bloc.stream.firstWhere(
      (state) => state is TwoFactorSetupReady,
    );
    bloc.add(const StartTotpSetup());

    final state = await ready as TwoFactorSetupReady;
    expect(state.setup.sharedKey, 'ABCDEF');
    await bloc.close();
  });

  test('ConfirmTotpSetup emits recovery codes', () async {
    final service = FakeTwoFactorService()
      ..enableResult = const Left(['one', 'two']);
    final bloc = TwoFactorBloc(service);

    final ready = bloc.stream.firstWhere(
      (state) => state is TwoFactorRecoveryCodesReady,
    );
    bloc.add(const ConfirmTotpSetup('123456'));

    final state = await ready as TwoFactorRecoveryCodesReady;
    expect(state.codes, ['one', 'two']);
    expect(state.isSetup, isTrue);
    await bloc.close();
  });

  test('DisableTwoFactor emits the disabled state', () async {
    final service = FakeTwoFactorService()..disableResult = const Left(true);
    final bloc = TwoFactorBloc(service);

    final loaded = bloc.stream.firstWhere(
      (state) => state is TwoFactorStatusLoaded,
    );
    bloc.add(const DisableTwoFactor(password: 'password', code: '123456'));

    final state = await loaded as TwoFactorStatusLoaded;
    expect(state.status.totpEnabled, isFalse);
    await bloc.close();
  });

  test('RegenerateRecoveryCodes emits new codes', () async {
    final service = FakeTwoFactorService()
      ..regenerateResult = const Left(['new-one', 'new-two']);
    final bloc = TwoFactorBloc(service);

    final ready = bloc.stream.firstWhere(
      (state) => state is TwoFactorRecoveryCodesReady,
    );
    bloc.add(const RegenerateRecoveryCodes('123456'));

    final state = await ready as TwoFactorRecoveryCodesReady;
    expect(state.codes, ['new-one', 'new-two']);
    expect(state.isSetup, isFalse);
    await bloc.close();
  });

  test('a failed status load emits an error key', () async {
    final service = FakeTwoFactorService()
      ..statusResult = const Right(TwoFactorErrorKeys.generic);
    final bloc = TwoFactorBloc(service);

    final error = bloc.stream.firstWhere((state) => state is TwoFactorError);
    bloc.add(const LoadTwoFactorStatus());

    final state = await error as TwoFactorError;
    expect(state.messageKey, TwoFactorErrorKeys.generic);
    await bloc.close();
  });
}
