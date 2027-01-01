import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/interceptors/auth_interceptor.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/features/auth/application/auth_bloc.dart';
import 'package:hodler/features/auth/application/auth_event.dart';
import 'package:hodler/features/auth/application/auth_state.dart';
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

ResponseBody _json(Object data, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(data),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

class _RefreshAdapter implements HttpClientAdapter {
  _RefreshAdapter({
    required this.oldToken,
    required this.newToken,
    this.refreshSucceeds = true,
    this.acceptNewToken = true,
    this.refreshGate,
  });

  final String oldToken;
  final String newToken;
  final bool refreshSucceeds;
  final bool acceptNewToken;
  final Completer<void>? refreshGate;
  final List<String?> protectedAuthHeaders = [];
  int refreshCalls = 0;
  int logoutCalls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    switch (options.path) {
      case '/api/Auth/login':
        return _json({'accessToken': oldToken, 'refreshToken': 'refresh-1'});
      case '/api/Auth/refresh':
        refreshCalls++;
        if (refreshGate != null) await refreshGate!.future;
        if (!refreshSucceeds) return _json({'message': 'expired'}, status: 401);
        return _json({'accessToken': newToken, 'refreshToken': 'refresh-2'});
      case '/api/Auth/logout':
        logoutCalls++;
        return _json({});
      case '/api/Portfolio/summary':
        final auth = options.headers['Authorization'] as String?;
        protectedAuthHeaders.add(auth);
        if (acceptNewToken && auth == 'Bearer $newToken') {
          return _json({'ok': true});
        }
        return _json({'message': 'expired'}, status: 401);
      default:
        return _json({});
    }
  }

  @override
  void close({bool force = false}) {}
}

Future<(Dio, AuthBloc, _FakeTokenStorage)> _signedIn(
  _RefreshAdapter adapter,
) async {
  final storage = _FakeTokenStorage();
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..httpClientAdapter = adapter;
  final interceptor = AuthInterceptor(tokenStorage: storage, dio: dio);
  dio.interceptors.add(interceptor);
  final bloc = AuthBloc(dio, storage);
  interceptor.setAuthBloc(bloc);
  bloc.add(const LoginEvent(email: 'alice@example.com', password: 'pw'));
  await bloc.stream.firstWhere((state) => state is AuthAuthenticated);
  return (dio, bloc, storage);
}

void main() {
  test('a 401 with credentials on a protected route ends the session', () {
    expect(
      shouldLogoutOnUnauthorized(
        path: '/api/Portfolio/summary',
        state: const AuthAuthenticated(accountKey: 'alice@example.com'),
        hadCredentials: true,
      ),
      isTrue,
    );
  });

  test('a background 401 during a 2FA challenge does not end the session', () {
    expect(
      shouldLogoutOnUnauthorized(
        path: '/api/Portfolio/summary',
        state: const AuthTwoFactorRequired(
          token: 'challenge',
          methods: [TwoFactorMethod.totp],
        ),
        hadCredentials: false,
      ),
      isFalse,
    );
  });

  test('a 401 without credentials does not end the session', () {
    expect(
      shouldLogoutOnUnauthorized(
        path: '/api/Portfolio/summary',
        state: const AuthAuthenticated(accountKey: 'alice@example.com'),
        hadCredentials: false,
      ),
      isFalse,
    );
  });

  test('auth and 2FA routes never trigger a logout', () {
    for (final path in [
      '/api/Auth/login',
      '/api/Auth/logout',
      '/api/Auth/register',
      '/api/Auth/2fa/verify',
    ]) {
      expect(
        shouldLogoutOnUnauthorized(
          path: path,
          state: const AuthAuthenticated(accountKey: 'alice@example.com'),
          hadCredentials: true,
        ),
        isFalse,
        reason: path,
      );
    }
  });

  test('an already signed-out state ignores 401s', () {
    for (final state in <AuthState>[AuthInitial(), AuthUnauthenticated()]) {
      expect(
        shouldLogoutOnUnauthorized(
          path: '/api/Portfolio/summary',
          state: state,
          hadCredentials: true,
        ),
        isFalse,
      );
    }
  });

  test('a 401 refreshes the token and retries the request', () async {
    final oldToken = _jwt('alice@example.com');
    const newToken = 'new-access-token';
    final adapter = _RefreshAdapter(oldToken: oldToken, newToken: newToken);
    final (dio, bloc, storage) = await _signedIn(adapter);

    final response = await dio.get('/api/Portfolio/summary');

    expect(response.statusCode, 200);
    expect(response.data, {'ok': true});
    expect(adapter.refreshCalls, 1);
    expect(adapter.protectedAuthHeaders, [
      'Bearer $oldToken',
      'Bearer $newToken',
    ]);
    expect(storage.accessToken, newToken);
    expect(storage.refreshToken, 'refresh-2');
    expect(bloc.state, isA<AuthAuthenticated>());
    await bloc.close();
  });

  test('concurrent 401s share a single refresh', () async {
    final oldToken = _jwt('alice@example.com');
    const newToken = 'new-access-token';
    final gate = Completer<void>();
    final adapter = _RefreshAdapter(
      oldToken: oldToken,
      newToken: newToken,
      refreshGate: gate,
    );
    final (dio, bloc, _) = await _signedIn(adapter);

    final requests = [
      dio.get('/api/Portfolio/summary'),
      dio.get('/api/Portfolio/summary'),
    ];
    await Future<void>.delayed(const Duration(milliseconds: 20));
    gate.complete();
    final responses = await Future.wait(requests);

    expect(responses.map((r) => r.statusCode), [200, 200]);
    expect(adapter.refreshCalls, 1);
    expect(adapter.protectedAuthHeaders.length, 4);
    await bloc.close();
  });

  test('a failed refresh logs out and clears stored tokens', () async {
    final oldToken = _jwt('alice@example.com');
    final adapter = _RefreshAdapter(
      oldToken: oldToken,
      newToken: 'unused',
      refreshSucceeds: false,
    );
    final (dio, bloc, storage) = await _signedIn(adapter);
    final loggedOut = bloc.stream.firstWhere(
      (state) => state is AuthUnauthenticated,
    );

    await expectLater(
      dio.get('/api/Portfolio/summary'),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
    await loggedOut;

    expect(adapter.refreshCalls, 1);
    expect(adapter.logoutCalls, 1);
    expect(storage.accessToken, isNull);
    expect(storage.refreshToken, isNull);
    await bloc.close();
  });

  test('a retried request that is still unauthorized logs out', () async {
    final oldToken = _jwt('alice@example.com');
    final adapter = _RefreshAdapter(
      oldToken: oldToken,
      newToken: 'still-wrong',
      acceptNewToken: false,
    );
    final (dio, bloc, storage) = await _signedIn(adapter);
    final loggedOut = bloc.stream.firstWhere(
      (state) => state is AuthUnauthenticated,
    );

    await expectLater(
      dio.get('/api/Portfolio/summary'),
      throwsA(
        isA<DioException>().having(
          (error) => error.response?.statusCode,
          'statusCode',
          401,
        ),
      ),
    );
    await loggedOut;

    expect(adapter.refreshCalls, 1);
    expect(adapter.logoutCalls, 1);
    expect(storage.accessToken, isNull);
    await bloc.close();
  });
}
