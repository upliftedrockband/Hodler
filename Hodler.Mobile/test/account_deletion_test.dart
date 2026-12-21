import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/interceptors/auth_interceptor.dart';
import 'package:hodler/features/auth/application/auth_state.dart';
import 'package:hodler/features/settings/data/account_deletion_service.dart';
import 'package:hodler/features/settings/presentation/widgets/delete_account_dialog.dart';
import 'package:hodler/l10n/app_localizations.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.response);

  final ResponseBody Function() response;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return response();
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _text(String body, int status) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: ['text/plain; charset=utf-8'],
  },
);

AccountDeletionService _serviceWith(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return AccountDeletionService(dio);
}

class _FakeDeletionService extends AccountDeletionService {
  _FakeDeletionService(this.result) : super(Dio());

  final Either<bool, String> result;
  final List<(String, String?)> calls = [];

  @override
  Future<Either<bool, String>> deleteAccount({
    required String password,
    String? twoFactorCode,
  }) async {
    calls.add((password, twoFactorCode));
    return result;
  }
}

Widget _dialogHost(
  AccountDeletionService service,
  Future<bool?> Function() loader,
  void Function(bool) onResult,
) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Builder(
    builder: (context) => Scaffold(
      body: TextButton(
        onPressed: () async => onResult(
          await showDeleteAccountDialog(
            context,
            service: service,
            twoFactorEnabledLoader: loader,
          ),
        ),
        child: const Text('open'),
      ),
    ),
  ),
);

void main() {
  group('AccountDeletionService', () {
    test('sends DELETE with the password and two-factor code', () async {
      final adapter = _Adapter(() => ResponseBody.fromString('', 204));

      final result = await _serviceWith(
        adapter,
      ).deleteAccount(password: 'secret', twoFactorCode: ' 123456 ');

      final request = adapter.requests.single;
      expect(request.method, 'DELETE');
      expect(request.path, '/api/UserSettings/account');
      expect(request.data, {'password': 'secret', 'twoFactorCode': '123456'});
      expect(result, const Left<bool, String>(true));
    });

    test('omits an empty two-factor code', () async {
      final adapter = _Adapter(() => ResponseBody.fromString('', 204));

      await _serviceWith(
        adapter,
      ).deleteAccount(password: 'secret', twoFactorCode: '  ');

      expect(adapter.requests.single.data, {'password': 'secret'});
    });

    test('a 401 is reported as wrong credentials', () async {
      final adapter = _Adapter(() => _text('', 401));

      final result = await _serviceWith(
        adapter,
      ).deleteAccount(password: 'wrong');

      expect(
        result,
        const Right<bool, String>(AccountDeletionErrorKeys.invalidCredentials),
      );
    });

    test('a 400 returns the server explanation', () async {
      const message =
          'You are the last administrator. Make another user an administrator first.';
      final adapter = _Adapter(() => _text(message, 400));

      final result = await _serviceWith(
        adapter,
      ).deleteAccount(password: 'secret');

      expect(result, const Right<bool, String>(message));
    });

    test('other failures use the generic key', () async {
      final adapter = _Adapter(() => _text('', 500));

      final result = await _serviceWith(
        adapter,
      ).deleteAccount(password: 'secret');

      expect(
        result,
        const Right<bool, String>(AccountDeletionErrorKeys.failed),
      );
    });
  });

  group('AuthInterceptor', () {
    const signedIn = AuthAuthenticated(accountKey: 'alice@example.com');

    test('a rejected account deletion does not end the session', () {
      expect(
        shouldLogoutOnUnauthorized(
          path: '/api/UserSettings/account',
          state: signedIn,
          hadCredentials: true,
        ),
        isFalse,
      );
    });

    test('account settings still end the session on 401', () {
      expect(
        shouldLogoutOnUnauthorized(
          path: '/api/UserSettings/accountSettings',
          state: signedIn,
          hadCredentials: true,
        ),
        isTrue,
      );
    });

    test('the password change neither logs out nor is logged out', () {
      expect(
        shouldLogoutOnUnauthorized(
          path: '/api/Auth/password/complete',
          state: signedIn,
          hadCredentials: true,
        ),
        isFalse,
      );
      expect(
        shouldLogoutOnUnauthorized(
          path: '/api/Portfolio/summary',
          state: const AuthPasswordChangeRequired(token: 'change'),
          hadCredentials: true,
        ),
        isFalse,
      );
    });
  });

  group('DeleteAccountDialog', () {
    testWidgets('asks for the code when two-factor is on', (tester) async {
      final service = _FakeDeletionService(const Left(true));
      bool? deleted;
      await tester.pumpWidget(
        _dialogHost(service, () async => true, (value) => deleted = value),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final codeField = find.byKey(const Key('deleteAccountCodeField'));
      expect(codeField, findsOneWidget);
      expect(find.text('Authenticator or recovery code'), findsOneWidget);

      await tester.enterText(find.byType(TextField).first, 'secret');
      await tester.pump();
      // The code is required while two-factor is on.
      await tester.tap(find.text('Delete permanently'));
      await tester.pump();
      expect(service.calls, isEmpty);

      await tester.enterText(codeField, '123456');
      await tester.pump();
      await tester.tap(find.text('Delete permanently'));
      await tester.pumpAndSettle();

      expect(service.calls, [('secret', '123456')]);
      expect(deleted, isTrue);
    });

    testWidgets('hides the code without two-factor and shows errors', (
      tester,
    ) async {
      final service = _FakeDeletionService(
        const Right(AccountDeletionErrorKeys.invalidCredentials),
      );
      bool? deleted;
      await tester.pumpWidget(
        _dialogHost(service, () async => false, (value) => deleted = value),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('deleteAccountCodeField')), findsNothing);

      await tester.enterText(find.byType(TextField).first, 'wrong');
      await tester.pump();
      await tester.tap(find.text('Delete permanently'));
      await tester.pumpAndSettle();

      expect(service.calls, [('wrong', null)]);
      expect(
        find.text('The password or two-factor code is incorrect.'),
        findsOneWidget,
      );
      expect(deleted, isNull);
    });
  });
}
