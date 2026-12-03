import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/services/biometric/biometric_service_contract.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/features/auth/application/auth_bloc.dart';
import 'package:hodler/features/auth/application/auth_event.dart';
import 'package:hodler/features/auth/application/auth_state.dart';
import 'package:hodler/features/auth/domain/auth_error_keys.dart';
import 'package:hodler/features/auth/data/two_factor_service.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';

String _jwt(String sub) {
  String encode(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${encode({'alg': 'none', 'typ': 'JWT'})}.${encode({'sub': sub})}.sig';
}

class FakeTokenStorage implements TokenStorageService {
  String? accessToken;
  String? refreshToken;

  @override
  Future<String?> getAccessToken() async => accessToken;

  @override
  Future<String?> getRefreshToken() async => refreshToken;

  @override
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    this.accessToken = accessToken;
    this.refreshToken = refreshToken;
  }

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
  }
}

class FakeBiometricService implements BiometricService {
  final Set<String> disabledAccountKeys = {};

  @override
  bool get isAvailableOnPlatform => true;

  @override
  Future<bool> isSupported() async => true;

  @override
  Future<Set<String>> enrolledAccountKeys() async => {};

  @override
  Future<bool> isEnabledFor(String accountKey) async => false;

  @override
  Future<BiometricEnableOutcome> enable({
    required String accountKey,
    required String reason,
  }) async => BiometricEnableOutcome.enabled;

  @override
  Future<bool> disable(String accountKey) async {
    disabledAccountKeys.add(accountKey);
    return true;
  }

  @override
  Future<bool> authenticate({required String reason}) async => true;
}

class FakeTwoFactorService extends TwoFactorService {
  FakeTwoFactorService() : super(Dio());

  Either<IssuedTokens, String>? verifyResult;

  @override
  Future<Either<IssuedTokens, String>> verifyCode({
    required String token,
    required String code,
    required TwoFactorMethod method,
  }) async => verifyResult ?? const Right(TwoFactorErrorKeys.generic);
}

class _AuthAdapter implements HttpClientAdapter {
  _AuthAdapter({required this.loginBody});

  final Object loginBody;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/api/Auth/logout') {
      return ResponseBody.fromString(
        '',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode(loginBody),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class _ErrorAdapter implements HttpClientAdapter {
  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromString(
    'Invalid email or password.',
    401,
    headers: {
      Headers.contentTypeHeader: ['text/plain'],
    },
  );

  @override
  void close({bool force = false}) {}
}

AuthBloc _blocWith(
  Object loginBody,
  FakeTokenStorage storage,
  FakeBiometricService biometric,
  FakeTwoFactorService twoFactor,
) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = _AuthAdapter(loginBody: loginBody);
  return AuthBloc(dio, storage, biometric, twoFactor);
}

void main() {
  test(
    'login with a challenge emits AuthTwoFactorRequired and saves no tokens',
    () async {
      final storage = FakeTokenStorage();
      final bloc = _blocWith(
        {
          'status': 'twoFactorRequired',
          'twoFactorToken': 'challenge-token',
          'twoFactorMethods': ['totp', 'recoveryCode'],
        },
        storage,
        FakeBiometricService(),
        FakeTwoFactorService(),
      );

      bloc.add(
        const LoginEvent(email: 'alice@example.com', password: 'secret'),
      );
      final state =
          await bloc.stream.firstWhere(
                (state) => state is AuthTwoFactorRequired,
              )
              as AuthTwoFactorRequired;

      expect(state.token, 'challenge-token');
      expect(state.methods, [
        TwoFactorMethod.totp,
        TwoFactorMethod.recoveryCode,
      ]);
      expect(storage.accessToken, isNull);
      await bloc.close();
    },
  );

  test('verifying a code saves tokens and emits AuthAuthenticated', () async {
    final storage = FakeTokenStorage();
    final twoFactor = FakeTwoFactorService();
    final token = _jwt('alice@example.com');
    twoFactor.verifyResult = Left(
      IssuedTokens(accessToken: token, refreshToken: 'refresh'),
    );
    final bloc = _blocWith(
      {
        'status': 'twoFactorRequired',
        'twoFactorToken': 'challenge-token',
        'twoFactorMethods': ['totp'],
      },
      storage,
      FakeBiometricService(),
      twoFactor,
    );

    bloc.add(const LoginEvent(email: 'alice@example.com', password: 'secret'));
    await bloc.stream.firstWhere((state) => state is AuthTwoFactorRequired);

    final authenticated = bloc.stream.firstWhere(
      (state) => state is AuthAuthenticated,
    );
    bloc.add(
      const VerifyTwoFactorCode(code: '123456', method: TwoFactorMethod.totp),
    );

    final state = await authenticated as AuthAuthenticated;
    expect(state.accountKey, 'alice@example.com');
    expect(state.restored, isFalse);
    expect(storage.accessToken, token);
    expect(storage.refreshToken, 'refresh');
    await bloc.close();
  });

  test('a bad code emits AuthTwoFactorError with the same challenge', () async {
    final storage = FakeTokenStorage();
    final twoFactor = FakeTwoFactorService()
      ..verifyResult = const Right(TwoFactorErrorKeys.invalidCode);
    final bloc = _blocWith(
      {
        'status': 'twoFactorRequired',
        'twoFactorToken': 'challenge-token',
        'twoFactorMethods': ['totp'],
      },
      storage,
      FakeBiometricService(),
      twoFactor,
    );

    bloc.add(const LoginEvent(email: 'alice@example.com', password: 'secret'));
    await bloc.stream.firstWhere((state) => state is AuthTwoFactorRequired);

    final error = bloc.stream.firstWhere(
      (state) => state is AuthTwoFactorError,
    );
    bloc.add(
      const VerifyTwoFactorCode(code: '000000', method: TwoFactorMethod.totp),
    );

    final state = await error as AuthTwoFactorError;
    expect(state.messageKey, TwoFactorErrorKeys.invalidCode);
    expect(state.token, 'challenge-token');
    expect(storage.accessToken, isNull);
    await bloc.close();
  });

  test('cancelling the challenge returns to unauthenticated', () async {
    final storage = FakeTokenStorage();
    final bloc = _blocWith(
      {
        'status': 'twoFactorRequired',
        'twoFactorToken': 'challenge-token',
        'twoFactorMethods': ['totp'],
      },
      storage,
      FakeBiometricService(),
      FakeTwoFactorService(),
    );

    bloc.add(const LoginEvent(email: 'alice@example.com', password: 'secret'));
    await bloc.stream.firstWhere((state) => state is AuthTwoFactorRequired);

    final unauthenticated = bloc.stream.firstWhere(
      (state) => state is AuthUnauthenticated,
    );
    bloc.add(const CancelTwoFactor());

    expect(await unauthenticated, isA<AuthUnauthenticated>());
    await bloc.close();
  });

  test('logout clears only the active account biometric enrollment', () async {
    final storage = FakeTokenStorage();
    final biometric = FakeBiometricService();
    final bloc = _blocWith(
      {
        'status': 'authenticated',
        'accessToken': _jwt('alice@example.com'),
        'refreshToken': 'refresh',
      },
      storage,
      biometric,
      FakeTwoFactorService(),
    );

    bloc.add(const LoginEvent(email: 'alice@example.com', password: 'secret'));
    await bloc.stream.firstWhere((state) => state is AuthAuthenticated);

    final unauthenticated = bloc.stream.firstWhere(
      (state) => state is AuthUnauthenticated,
    );
    bloc.add(LogoutEvent());
    await unauthenticated;

    expect(biometric.disabledAccountKeys, {'alice@example.com'});
    expect(storage.accessToken, isNull);
    await bloc.close();
  });

  test(
    'a failed login emits AuthSubmitting then a readable AuthError',
    () async {
      final storage = FakeTokenStorage();
      final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
      dio.httpClientAdapter = _ErrorAdapter();
      final bloc = AuthBloc(
        dio,
        storage,
        FakeBiometricService(),
        FakeTwoFactorService(),
      );

      final states = expectLater(
        bloc.stream,
        emitsInOrder([
          isA<AuthSubmitting>(),
          isA<AuthError>().having(
            (error) => error.message,
            'message',
            AuthErrorKeys.invalidCredentials,
          ),
        ]),
      );

      bloc.add(
        const LoginEvent(email: 'alice@example.com', password: 'secret'),
      );
      await states;
      expect(storage.accessToken, isNull);
      await bloc.close();
    },
  );
}
