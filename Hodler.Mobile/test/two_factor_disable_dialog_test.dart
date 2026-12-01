import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/auth/data/two_factor_service.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';
import 'package:hodler/features/settings/application/two_factor_bloc.dart';
import 'package:hodler/features/settings/presentation/pages/two_factor_auth_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

const _enabledStatus = TwoFactorStatus(
  totpEnabled: true,
  recoveryCodesRemaining: 4,
  methods: [TwoFactorMethod.totp, TwoFactorMethod.recoveryCode],
);

class _RecordingTwoFactorService extends TwoFactorService {
  _RecordingTwoFactorService() : super(Dio());

  final disabled = <(String, String)>[];

  @override
  Future<Either<TwoFactorStatus, String>> getStatus() async =>
      const Left(_enabledStatus);

  @override
  Future<Either<bool, String>> disable({
    required String password,
    required String code,
  }) async {
    disabled.add((password, code));
    return const Left(true);
  }
}

Widget _app(Widget child) => MaterialApp(
  theme: AppThemes.darkTheme,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: child,
);

Future<_RecordingTwoFactorService> _openDisableDialog(
  WidgetTester tester,
) async {
  final service = _RecordingTwoFactorService();
  if (getIt.isRegistered<TwoFactorBloc>()) {
    await getIt.unregister<TwoFactorBloc>();
  }
  getIt.registerFactory<TwoFactorBloc>(() => TwoFactorBloc(service));
  getIt.registerSingleton<NotificationService>(NotificationService());
  addTearDown(() async {
    await getIt.unregister<TwoFactorBloc>();
    await getIt.unregister<NotificationService>();
  });

  await tester.binding.setSurfaceSize(const Size(420, 760));
  addTearDown(() => tester.binding.setSurfaceSize(null));

  await tester.pumpWidget(_app(const TwoFactorAuthPage()));
  await tester.pumpAndSettle();

  await tester.tap(
    find.widgetWithText(OutlinedButton, 'Disable two-factor authentication'),
  );
  await tester.pumpAndSettle();
  return service;
}

void main() {
  testWidgets('password field offers password autofill', (tester) async {
    await _openDisableDialog(tester);

    final passwordField = tester.widget<TextField>(
      find.byType(TextField).first,
    );
    expect(passwordField.autofillHints, const [AutofillHints.password]);
    expect(passwordField.obscureText, isTrue);
  });

  testWidgets('code mode toggle spans the dialog like the action buttons', (
    tester,
  ) async {
    await _openDisableDialog(tester);

    final toggle = tester.getSize(
      find.widgetWithText(TextButton, 'Use a recovery code'),
    );
    final cancel = tester.getSize(find.widgetWithText(TextButton, 'Cancel'));
    expect(toggle.width, cancel.width);
  });

  testWidgets('authenticator mode only accepts digits', (tester) async {
    await _openDisableDialog(tester);

    expect(find.text('Authentication code'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'ab12cd34');
    await tester.pump();

    final codeField = tester.widget<TextField>(find.byType(TextField).last);
    expect(codeField.controller!.text, '1234');
  });

  testWidgets('recovery codes can be entered and are submitted as typed', (
    tester,
  ) async {
    final service = await _openDisableDialog(tester);

    await tester.enterText(find.byType(TextField).first, 'correct horse');
    await tester.tap(find.text('Use a recovery code'));
    await tester.pumpAndSettle();

    expect(find.text('Recovery code'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'abcd1234efgh5678');
    await tester.pump();
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller!.text,
      'abcd1234efgh5678',
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Disable'));
    await tester.pumpAndSettle();

    expect(service.disabled, [('correct horse', 'abcd1234efgh5678')]);
  });

  testWidgets('dialog keeps the entered authenticator code on submit', (
    tester,
  ) async {
    final service = await _openDisableDialog(tester);

    await tester.enterText(find.byType(TextField).first, 'letmein');
    await tester.enterText(find.byType(TextField).last, '123456');
    await tester.pump();

    await tester.tap(find.widgetWithText(FilledButton, 'Disable'));
    await tester.pumpAndSettle();

    expect(service.disabled, [('letmein', '123456')]);
  });
}
