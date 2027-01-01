import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/auth/application/auth_bloc.dart';
import 'package:hodler/features/auth/data/registration_status_service.dart';
import 'package:hodler/features/auth/presentation/login.dart';
import 'package:hodler/l10n/app_localizations.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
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

RegistrationStatusService _serviceWith(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return RegistrationStatusService(dio);
}

Widget _form(Future<bool?> Function() loader) => BlocProvider<AuthBloc>(
  create: (_) => AuthBloc(Dio(), null),
  child: MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: LoginForm(registrationOpenLoader: loader)),
  ),
);

void main() {
  group('RegistrationStatusService', () {
    test('reads the open flag from the status route', () async {
      final adapter = _Adapter(
        (_) => _json({'mode': 'FirstUserOnly', 'open': false}),
      );

      final open = await _serviceWith(adapter).isRegistrationOpen();

      expect(open, isFalse);
      expect(
        adapter.requests.single.path,
        RegistrationStatusService.statusPath,
      );
    });

    test('returns null when the instance has no status route', () async {
      final adapter = _Adapter((_) => _json('not found', status: 404));

      expect(await _serviceWith(adapter).isRegistrationOpen(), isNull);
    });

    test('returns null for an unexpected payload', () async {
      final adapter = _Adapter((_) => _json({'open': 'yes'}));

      expect(await _serviceWith(adapter).isRegistrationOpen(), isNull);
    });
  });

  group('LoginForm', () {
    testWidgets('offers sign-up while the instance is open', (tester) async {
      await tester.pumpWidget(_form(() async => true));
      await tester.pumpAndSettle();

      expect(find.text('Create New Account'), findsOneWidget);
      expect(find.byKey(const Key('registrationClosedHint')), findsNothing);
    });

    testWidgets('replaces sign-up with a hint once registration is closed', (
      tester,
    ) async {
      await tester.pumpWidget(_form(() async => false));
      await tester.pumpAndSettle();

      expect(find.text('Create New Account'), findsNothing);
      expect(find.byKey(const Key('registrationClosedHint')), findsOneWidget);
    });

    testWidgets('keeps sign-up when the status is unknown', (tester) async {
      await tester.pumpWidget(_form(() async => null));
      await tester.pumpAndSettle();

      expect(find.text('Create New Account'), findsOneWidget);
    });

    testWidgets('explains the server password policy on sign-up', (
      tester,
    ) async {
      await tester.pumpWidget(_form(() async => true));
      await tester.pumpAndSettle();

      const policy =
          'Use at least 8 characters, including an uppercase letter, '
          'a lowercase letter, a digit and a symbol.';
      expect(
        find.byKey(const Key('registrationPasswordPolicy')),
        findsOneWidget,
      );
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'new@example.com');
      await tester.enterText(fields.at(1), 'weakpass');
      await tester.pump();

      final registerFinder = find.widgetWithText(
        OutlinedButton,
        'Create New Account',
      );
      OutlinedButton registerButton() =>
          tester.widget<OutlinedButton>(registerFinder);
      expect(registerButton().onPressed, isNotNull);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Login'))
            .onPressed,
        isNotNull,
      );

      await tester.tap(registerFinder);
      await tester.pumpAndSettle();

      // The persistent hint plus the validation error under the field.
      expect(find.text(policy), findsNWidgets(2));

      await tester.enterText(fields.at(1), 'Str0ng!Pass');
      await tester.pumpAndSettle();

      expect(find.text(policy), findsOneWidget);
      expect(registerButton().onPressed, isNotNull);
    });
  });
}
