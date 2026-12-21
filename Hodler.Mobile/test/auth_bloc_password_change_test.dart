import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/features/auth/application/auth_bloc.dart';
import 'package:hodler/features/auth/application/auth_event.dart';
import 'package:hodler/features/auth/application/auth_state.dart';
import 'package:hodler/features/auth/domain/auth_error_keys.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';

String _jwt(String sub) {
  String encode(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${encode({'alg': 'none', 'typ': 'JWT'})}.${encode({'sub': sub})}.sig';
}

class _FakeTokenStorage implements TokenStorageService {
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

/// Answers the login with a password change and the completion with
/// whatever the test configured.
class _Adapter implements HttpClientAdapter {
  _Adapter({required this.complete});

  ResponseBody Function() complete;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (options.path == AuthBloc.passwordCompletePath) {
      return complete();
    }
    return _json({
      'status': 'passwordChangeRequired',
      'passwordChangeToken': 'change-token',
    });
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object data, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(data),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

ResponseBody _text(String body, int status) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: ['text/plain; charset=utf-8'],
  },
);

Future<(AuthBloc, _Adapter, _FakeTokenStorage)> _signedInWithTemporary(
  ResponseBody Function() complete,
) async {
  final storage = _FakeTokenStorage()
    ..accessToken = 'stale-token'
    ..refreshToken = 'stale-refresh';
  final adapter = _Adapter(complete: complete);
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..httpClientAdapter = adapter;
  final bloc = AuthBloc(dio, storage);

  bloc.add(const LoginEvent(email: 'bob@example.com', password: 'Temp#1234'));
  await bloc.stream.firstWhere((state) => state is AuthPasswordChangeRequired);
  return (bloc, adapter, storage);
}

void main() {
  test(
    'passwordChangeRequired emits the change state and keeps no tokens',
    () async {
      final (bloc, _, storage) = await _signedInWithTemporary(() => _json({}));

      final state = bloc.state as AuthPasswordChangeRequired;
      expect(state.token, 'change-token');
      expect(state.email, 'bob@example.com');
      expect(storage.accessToken, isNull);
      await bloc.close();
    },
  );

  test('a missing change token is a readable login error', () async {
    final storage = _FakeTokenStorage();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
      ..httpClientAdapter = _StaticAdapter(
        _json({'status': 'passwordChangeRequired'}),
      );
    final bloc = AuthBloc(dio, storage);

    bloc.add(const LoginEvent(email: 'bob@example.com', password: 'x'));
    final error =
        await bloc.stream.firstWhere((state) => state is AuthError)
            as AuthError;

    expect(error.message, AuthErrorKeys.passwordChangeStartFailed);
    await bloc.close();
  });

  test('completing the change saves tokens and authenticates', () async {
    final token = _jwt('bob@example.com');
    final (bloc, adapter, storage) = await _signedInWithTemporary(
      () => _json({
        'status': 'authenticated',
        'accessToken': token,
        'refreshToken': 'refresh',
      }),
    );

    final states = expectLater(
      bloc.stream,
      emitsInOrder([
        isA<AuthPasswordChangeSubmitting>(),
        isA<AuthAuthenticated>().having(
          (state) => state.accountKey,
          'accountKey',
          'bob@example.com',
        ),
      ]),
    );
    bloc.add(const CompletePasswordChange(newPassword: 'Better#Pass1'));
    await states;

    final request = adapter.requests.last;
    expect(request.method, 'POST');
    expect(request.path, '/api/Auth/password/complete');
    expect(request.data, {
      'passwordChangeToken': 'change-token',
      'newPassword': 'Better#Pass1',
    });
    expect(storage.accessToken, token);
    expect(storage.refreshToken, 'refresh');
    await bloc.close();
  });

  test(
    'completing the change can continue with a two-factor challenge',
    () async {
      final (bloc, _, storage) = await _signedInWithTemporary(
        () => _json({
          'status': 'twoFactorRequired',
          'twoFactorToken': 'challenge-token',
          'twoFactorMethods': ['totp', 'recoveryCode'],
        }),
      );

      final challenge = bloc.stream.firstWhere(
        (state) => state is AuthTwoFactorRequired,
      );
      bloc.add(const CompletePasswordChange(newPassword: 'Better#Pass1'));
      final state = await challenge as AuthTwoFactorRequired;

      expect(state.token, 'challenge-token');
      expect(state.email, 'bob@example.com');
      expect(state.methods, [
        TwoFactorMethod.totp,
        TwoFactorMethod.recoveryCode,
      ]);
      expect(storage.accessToken, isNull);
      await bloc.close();
    },
  );

  test('a rejected password keeps the change and shows the reason', () async {
    final (bloc, _, _) = await _signedInWithTemporary(
      () => _text('Passwords must have at least one digit.', 400),
    );

    final error = bloc.stream.firstWhere(
      (state) => state is AuthPasswordChangeError,
    );
    bloc.add(const CompletePasswordChange(newPassword: 'NoDigits#'));
    final state = await error as AuthPasswordChangeError;

    expect(state.token, 'change-token');
    expect(state.email, 'bob@example.com');
    expect(state.serverMessage, 'Passwords must have at least one digit.');
    expect(state.messageKey, AuthErrorKeys.passwordChangeFailed);
    await bloc.close();
  });

  test('an expired change token returns to login with an error', () async {
    final (bloc, _, storage) = await _signedInWithTemporary(
      () => _text('', 401),
    );

    final error = bloc.stream.firstWhere((state) => state is AuthError);
    bloc.add(const CompletePasswordChange(newPassword: 'Better#Pass1'));
    final state = await error as AuthError;

    expect(state.message, AuthErrorKeys.passwordChangeExpired);
    expect(storage.accessToken, isNull);
    await bloc.close();
  });

  test('cancelling the change returns to the login form', () async {
    final (bloc, _, _) = await _signedInWithTemporary(() => _json({}));

    final unauthenticated = bloc.stream.firstWhere(
      (state) => state is AuthUnauthenticated,
    );
    bloc.add(const CancelPasswordChange());

    expect(await unauthenticated, isA<AuthUnauthenticated>());
    await bloc.close();
  });
}

class _StaticAdapter implements HttpClientAdapter {
  _StaticAdapter(this.body);

  final ResponseBody body;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => body;

  @override
  void close({bool force = false}) {}
}
