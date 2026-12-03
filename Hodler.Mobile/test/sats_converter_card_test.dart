import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/insights/presentation/widgets/sats_converter_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

Widget _card({
  double? price = 69537,
  FiatCurrency currency = FiatCurrency.euro,
  TextDirection direction = TextDirection.ltr,
}) {
  return MaterialApp(
    theme: AppThemes.darkTheme,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Directionality(
      textDirection: direction,
      child: Scaffold(
        backgroundColor: AppThemes.bgDark,
        body: SingleChildScrollView(
          child: Center(
            // The converter shares a row on desktop, so give it that width.
            child: SizedBox(
              width: 552,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: SatsConverterCard(
                  currentPrice: price,
                  currency: currency,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders the converter with the default amount', (tester) async {
    await tester.pumpWidget(_card());
    await tester.pumpAndSettle();

    expect(find.text('BTC ↔ Sats Converter'), findsOneWidget);
    expect(
      find.text(
        '1 BTC = 100,000,000 sats. Think of sats as the cents of Bitcoin.',
      ),
      findsOneWidget,
    );
    expect(find.text('BITCOIN'), findsOneWidget);
    expect(find.text('SATOSHIS'), findsOneWidget);
    expect(find.text('EUR VALUE'), findsOneWidget);
    expect(find.text('1,000,000'), findsOneWidget);
    expect(find.text('€695.37'), findsOneWidget);
  });

  testWidgets('rewrites the sats and fiat figures as the amount changes',
      (tester) async {
    await tester.pumpWidget(_card());
    await tester.enterText(find.byType(TextField), '0.5');
    await tester.pump();

    expect(find.text('50,000,000'), findsOneWidget);
    expect(find.text('€34,768.50'), findsOneWidget);
  });

  testWidgets('a quick amount fills the field', (tester) async {
    await tester.pumpWidget(_card());
    await tester.tap(find.text('\u20BF0.001'));
    await tester.pump();

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      '0.001',
    );
    expect(find.text('100,000'), findsOneWidget);
  });

  testWidgets('an unknown price leaves the fiat figure blank', (tester) async {
    await tester.pumpWidget(_card(price: null));
    await tester.pumpAndSettle();

    expect(find.text('1,000,000'), findsOneWidget);
    expect(find.text('\u2014'), findsOneWidget);
  });

  testWidgets('falls back to a plain value label without a currency',
      (tester) async {
    await tester.pumpWidget(_card(price: null, currency: FiatCurrency.none));
    await tester.pumpAndSettle();

    expect(find.text('VALUE'), findsOneWidget);
  });

  testWidgets('lays out right to left without overflowing', (tester) async {
    tester.view.physicalSize = const Size(600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_card(direction: TextDirection.rtl));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
