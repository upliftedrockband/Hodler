import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/services/token_storage_service.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/auth/application/auth_bloc.dart';
import 'package:hodler/features/auth/application/auth_event.dart';
import 'package:hodler/features/auth/application/auth_state.dart';
import 'package:hodler/features/auth/domain/auth_error_keys.dart';
import 'package:hodler/features/auth/presentation/auth_offline_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

String _jwt(String sub, {DateTime? expiresAt}) {
  String encode(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  final exp =
      expiresAt?.millisecondsSinceEpoch ??
      DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch;
  return '${encode({'alg': 'none', 'typ': 'JWT'})}.${encode({'sub': sub, 'exp': exp ~/ 1000})}.sig';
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

class _StartupAdapter implements HttpClientAdapter {
  _StartupAdapter({this.networkDown = true});

  int refreshStatus = 200;
  bool networkDown;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (options.path == '/api/UserSettings/accountSettings') {
      if (networkDown) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'server unreachable',
        );
      }
      return _json({'email': 'alice@example.com'});
    }
    if (options.path == '/api/Auth/refresh') {
      if (networkDown) {
        throw DioException(
          requestOptions: options,
          type: DioExceptionType.connectionError,
          message: 'server unreachable',
        );
      }
      if (refreshStatus != 200) {
        return _json({'message': 'expired'}, status: refreshStatus);
      }
      return _json({
        'accessToken': _jwt('alice@example.com'),
        'refreshToken': 'refresh-2',
      });
    }
    if (options.path == '/api/Auth/logout') {
      return _json({});
    }
    return _json({});
  }

  @override
  void close({bool force = false}) {}
}

Future<(AuthBloc, _StartupAdapter, _FakeTokenStorage)> _startupBloc({
  String? accessToken,
  String? refreshToken,
  _StartupAdapter? adapter,
}) async {
  final storage = _FakeTokenStorage()
    ..accessToken = accessToken
    ..refreshToken = refreshToken;
  adapter ??= _StartupAdapter();
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..httpClientAdapter = adapter;
  return (AuthBloc(dio, storage), adapter, storage);
}

void main() {
  test(
    'offline startup shows a connection failure and keeps the tokens',
    () async {
      final token = _jwt('alice@example.com');
      final (bloc, _, storage) = await _startupBloc(
        accessToken: token,
        refreshToken: 'refresh-1',
      );

      bloc.add(const CheckAuthEvent());
      final failure =
          await bloc.stream.firstWhere(
                (state) => state is AuthConnectionFailure,
              )
              as AuthConnectionFailure;

      expect(failure.messageKey, AuthErrorKeys.connection);
      expect(storage.accessToken, token);
      expect(storage.refreshToken, 'refresh-1');
      expect(bloc.state, isA<AuthConnectionFailure>());
      await bloc.close();
    },
  );

  test(
    'an unreachable refresh keeps the session instead of logging out',
    () async {
      final expired = _jwt(
        'alice@example.com',
        expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
      );
      final (bloc, _, storage) = await _startupBloc(
        accessToken: expired,
        refreshToken: 'refresh-1',
      );

      bloc.add(const CheckAuthEvent());
      final failure =
          await bloc.stream.firstWhere(
                (state) => state is AuthConnectionFailure,
              )
              as AuthConnectionFailure;

      expect(failure.messageKey, AuthErrorKeys.connection);
      expect(storage.accessToken, expired);
      expect(storage.refreshToken, 'refresh-1');
      await bloc.close();
    },
  );

  test('a rejected refresh clears the tokens and returns to login', () async {
    final expired = _jwt(
      'alice@example.com',
      expiresAt: DateTime.now().subtract(const Duration(minutes: 5)),
    );
    final (bloc, adapter, storage) = await _startupBloc(
      accessToken: expired,
      refreshToken: 'refresh-1',
      adapter: _StartupAdapter(networkDown: false),
    );
    adapter.refreshStatus = 401;

    bloc.add(const CheckAuthEvent());
    await bloc.stream.firstWhere((state) => state is AuthUnauthenticated);

    expect(storage.accessToken, isNull);
    expect(storage.refreshToken, isNull);
    await bloc.close();
  });

  test('retrying after the server returns restores the session', () async {
    final token = _jwt('alice@example.com');
    final (bloc, adapter, storage) = await _startupBloc(
      accessToken: token,
      refreshToken: 'refresh-1',
    );
    bloc.add(const CheckAuthEvent());
    await bloc.stream.firstWhere((state) => state is AuthConnectionFailure);

    adapter.networkDown = false;
    bloc.add(const CheckAuthEvent());
    final authenticated =
        await bloc.stream.firstWhere((state) => state is AuthAuthenticated)
            as AuthAuthenticated;

    expect(authenticated.restored, isTrue);
    expect(storage.accessToken, token);
    await bloc.close();
  });

  testWidgets('the offline page explains the failure and retries', (
    tester,
  ) async {
    var retried = 0;
    final storage = _FakeTokenStorage();
    final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
    final bloc = AuthBloc(dio, storage);
    addTearDown(bloc.close);
    final subscription = bloc.stream.listen((state) {
      if (state is AuthLoading) retried++;
    });
    addTearDown(subscription.cancel);

    await tester.pumpWidget(
      BlocProvider<AuthBloc>.value(
        value: bloc,
        child: MaterialApp(
          theme: AppThemes.darkTheme,
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const AuthOfflinePage(messageKey: AuthErrorKeys.connection),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Offline'), findsOneWidget);
    expect(
      find.text(
        'Cannot reach the server. Check your internet connection or the server address and try again.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('authOfflineRetry')));
    await tester.pump();
    expect(retried, 1);
  });
}
