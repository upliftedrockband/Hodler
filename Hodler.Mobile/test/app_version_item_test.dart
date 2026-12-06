import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/supported_locale.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/settings/presentation/widgets/app_version_item.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:package_info_plus/package_info_plus.dart';

Widget _wrap(Widget child, {bool dark = true}) {
  return MaterialApp(
    theme: dark ? AppThemes.darkTheme : AppThemes.lightTheme,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: SupportedLocale.supportedLocales,
    home: Scaffold(
      body: Center(
        child: SizedBox(width: 400, child: child),
      ),
    ),
  );
}

void main() {
  testWidgets('shows the version and build number reported by the platform', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'Hodler',
      packageName: 'app.upliftedrockband.hodler',
      version: '1.0.0',
      buildNumber: '42',
      buildSignature: '',
    );

    await tester.pumpWidget(_wrap(const AppVersionItem()));
    await tester.pumpAndSettle();

    expect(find.text('App Version'), findsOneWidget);
    expect(find.text('1.0.0 (42)'), findsOneWidget);
  });

  testWidgets('falls back to a dash when no version is available', (
    tester,
  ) async {
    PackageInfo.setMockInitialValues(
      appName: 'Hodler',
      packageName: 'app.upliftedrockband.hodler',
      version: '',
      buildNumber: '',
      buildSignature: '',
    );

    await tester.pumpWidget(_wrap(const AppVersionItem(), dark: false));
    await tester.pumpAndSettle();

    expect(find.text('—'), findsOneWidget);
  });
}
