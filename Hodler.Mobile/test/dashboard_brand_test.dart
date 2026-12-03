import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/supported_locale.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/presentation/dashboard_brand.dart';
import 'package:hodler/l10n/app_localizations.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppThemes.darkTheme,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: SupportedLocale.supportedLocales,
    home: Scaffold(
      appBar: AppBar(title: child),
    ),
  );
}

void main() {
  testWidgets('opens the landing page when the lockup is tapped', (
    tester,
  ) async {
    var opened = 0;

    await tester.pumpWidget(_wrap(DashboardBrand(onOpenLanding: () => opened++)));

    await tester.tap(find.text('Hodler'));
    await tester.pumpAndSettle();

    expect(opened, 1);
  });

  testWidgets('names the action for hover and screen readers', (tester) async {
    await tester.pumpWidget(_wrap(DashboardBrand(onOpenLanding: () {})));

    expect(find.byTooltip('Open landing page'), findsOneWidget);
  });

  testWidgets('stays inert where there is no landing page', (tester) async {
    await tester.pumpWidget(_wrap(const DashboardBrand()));

    expect(find.byType(InkWell), findsNothing);
    await tester.tap(find.text('Hodler'));
    await tester.pumpAndSettle();
  });
}
