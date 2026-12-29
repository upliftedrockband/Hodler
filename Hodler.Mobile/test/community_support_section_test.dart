import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/support_options_dialog.dart';
import 'package:hodler/core/widgets/support_service_button.dart';
import 'package:hodler/features/settings/presentation/widgets/community_support_section.dart';
import 'package:hodler/l10n/app_localizations.dart';

void main() {
  Future<void> pumpSection(
    WidgetTester tester, {
    double width = 1080,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(1440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.darkTheme,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: width,
              child: const CommunitySupportSection(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('keeps provider buttons behind a single support trigger', (
    tester,
  ) async {
    await pumpSection(tester, width: 1080);

    expect(find.text('Support Hodler'), findsOneWidget);
    expect(find.text('Ways to support'), findsOneWidget);
    expect(find.byType(SupportServiceButton), findsNothing);
    expect(find.textContaining('Voluntary support only.'), findsOneWidget);

    await tester.tap(find.text('Ways to support'));
    await tester.pumpAndSettle();

    expect(find.byType(SupportOptionsDialog), findsOneWidget);
    expect(find.byType(SupportServiceButton), findsNWidgets(5));
    expect(find.text('Support me on Patreon'), findsOneWidget);
    expect(find.text('Support me on Liberapay'), findsOneWidget);
    expect(find.textContaining('liberapay.com'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the support trigger stays full width in the narrow layout', (
    tester,
  ) async {
    await pumpSection(tester, width: 390);

    final trigger = find.widgetWithText(OutlinedButton, 'Ways to support');
    expect(trigger, findsOneWidget);
    final buttonSize = tester.getSize(trigger);
    expect(buttonSize.width, greaterThan(300));
    expect(tester.takeException(), isNull);
  });
}
