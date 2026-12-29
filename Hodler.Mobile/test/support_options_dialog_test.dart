import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/donate_bitcoin_dialog.dart';
import 'package:hodler/core/widgets/support_options_dialog.dart';
import 'package:hodler/core/widgets/support_service_button.dart';
import 'package:hodler/l10n/app_localizations.dart';

Future<void> _openDialog(
  WidgetTester tester, {
  Size size = const Size(1200, 1400),
  ThemeData? theme,
  Locale locale = const Locale('en'),
  FiatCurrency currency = FiatCurrency.usDollar,
  double? bitcoinPrice,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    MaterialApp(
      theme: theme ?? AppThemes.darkTheme,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showSupportOptionsDialog(
              context,
              currency: currency,
              bitcoinPrice: bitcoinPrice,
            ),
            child: const Text('open'),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  test('the Liberapay destination points at the project page', () {
    expect(AppLinks.liberapay, 'https://liberapay.com/uplifted-rockband');
  });

  testWidgets('a wide window lists every support route in a dialog', (
    tester,
  ) async {
    await _openDialog(tester);

    expect(find.byType(Dialog), findsOneWidget);
    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(SupportOptionsDialog), findsOneWidget);
    expect(find.text('Support Hodler'), findsOneWidget);
    expect(find.byType(SupportServiceButton), findsNWidgets(5));
    expect(find.text('Buy me a coffee'), findsOneWidget);
    expect(find.text('Support me on Ko-fi'), findsOneWidget);
    expect(find.text('Support me on Patreon'), findsOneWidget);
    expect(find.text('Support me on Liberapay'), findsOneWidget);
    expect(find.text('Donate'), findsOneWidget);
    expect(find.textContaining('liberapay.com'), findsOneWidget);

    for (final mark in const [
      'assets/images/support/buymeacoffee.png',
      'assets/images/support/kofi.png',
      'assets/images/support/patreon.png',
      'assets/images/support/liberapay.png',
      'assets/images/support/bitcoin.png',
    ]) {
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName == mark,
        ),
        findsOneWidget,
        reason: '$mark is rendered by its support button',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('a phone opens the chooser as a bottom sheet', (tester) async {
    await _openDialog(tester, size: const Size(390, 844));

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.byType(Dialog), findsNothing);
    expect(find.byType(SupportOptionsDialog), findsOneWidget);
    expect(find.text('Support me on Liberapay'), findsOneWidget);
    expect(find.byType(SupportServiceButton), findsNWidgets(5));

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsNothing);
    expect(find.byType(SupportOptionsDialog), findsNothing);
  });

  testWidgets('the Bitcoin route hands off to the donation form', (
    tester,
  ) async {
    await _openDialog(tester, bitcoinPrice: 100000);

    await tester.ensureVisible(find.text('Donate'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Donate'));
    await tester.pumpAndSettle();

    expect(find.byType(SupportOptionsDialog), findsNothing);
    expect(find.byType(DonateBitcoinDialog), findsOneWidget);
    expect(find.text(r'$25'), findsOneWidget);
  });

  testWidgets('the Bitcoin route hands off on a phone too', (tester) async {
    await _openDialog(tester, size: const Size(390, 844));

    await tester.ensureVisible(find.text('Donate'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Donate'));
    await tester.pumpAndSettle();

    expect(find.byType(SupportOptionsDialog), findsNothing);
    expect(find.byType(DonateBitcoinDialog), findsOneWidget);
  });

  testWidgets('lays out right to left in Arabic on a phone', (tester) async {
    await _openDialog(
      tester,
      size: const Size(390, 844),
      locale: const Locale('ar'),
    );

    expect(tester.takeException(), isNull);
    expect(find.byType(SupportOptionsDialog), findsOneWidget);
    expect(find.text('ادعمني على Liberapay'), findsOneWidget);
  });

  for (final entry in {
    'dark': AppThemes.darkTheme,
    'light': AppThemes.lightTheme,
  }.entries) {
    for (final size in const [Size(320, 640), Size(390, 844)]) {
      testWidgets('fits a ${size.width.toInt()}px phone (${entry.key})', (
        tester,
      ) async {
        await _openDialog(tester, size: size, theme: entry.value);

        expect(tester.takeException(), isNull);
        expect(find.byType(SupportOptionsDialog), findsOneWidget);
        expect(find.text('Support me on Liberapay'), findsOneWidget);
      });
    }
  }
}
