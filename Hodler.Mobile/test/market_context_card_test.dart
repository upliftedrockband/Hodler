import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/insights/domain/bitcoin_price_point.dart';
import 'package:hodler/features/insights/domain/market_context.dart';
import 'package:hodler/features/insights/presentation/widgets/market_context_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

const _market = MarketContext(sevenDays: -0.1, thirtyDays: -19.8, oneYear: -30);

List<BitcoinPricePoint> _history() => [
  for (var day = 0; day < 30; day++)
    BitcoinPricePoint(
      date: DateTime(2026, 11, 2).add(Duration(days: day)),
      price: 52000 + day * 100,
    ),
];

Future<void> _loadFonts() async {
  final inter = FontLoader('Inter');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold', 'ExtraBold']) {
    inter.addFont(rootBundle.load('assets/fonts/Inter-$weight.ttf'));
  }
  await inter.load();

  final mono = FontLoader('JetBrainsMono');
  mono.addFont(rootBundle.load('assets/fonts/JetBrainsMono-Regular.ttf'));
  mono.addFont(rootBundle.load('assets/fonts/JetBrainsMono-Medium.ttf'));
  await mono.load();
}

Widget _card({
  List<BitcoinPricePoint>? history,
  bool loading = false,
  TextDirection direction = TextDirection.ltr,
  ThemeData? theme,
}) {
  return MaterialApp(
    theme: theme ?? AppThemes.darkTheme,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Directionality(
      textDirection: direction,
      child: Scaffold(
        backgroundColor: AppThemes.bgDark,
        body: Center(
          child: SizedBox(
            width: 520,
            child: MarketContextCard(
              currentPrice: 54771.50,
              currency: FiatCurrency.euro,
              market: _market,
              history: history,
              loading: loading,
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('draws the price history below the three moves', (tester) async {
    await tester.pumpWidget(_card(history: _history()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(LineChart), findsOneWidget);
    expect(find.text('LAST 12 MONTHS'), findsOneWidget);
    expect(find.text('7 DAYS'), findsOneWidget);
    expect(find.text('30 DAYS'), findsOneWidget);
    expect(find.text('1 YEAR'), findsOneWidget);
  });

  testWidgets('says the history is unavailable instead of drawing a line', (
    tester,
  ) async {
    await tester.pumpWidget(_card(history: const []));
    await tester.pumpAndSettle();

    expect(find.byType(LineChart), findsNothing);
    expect(find.text('Price history unavailable'), findsOneWidget);
  });

  testWidgets('does not show the old provenance footnote', (tester) async {
    await tester.pumpWidget(_card(history: _history()));
    await tester.pumpAndSettle();

    expect(find.textContaining('Daily closes'), findsNothing);
  });

  testWidgets('keeps the chart left-to-right in Arabic', (tester) async {
    await tester.pumpWidget(
      _card(history: _history(), direction: TextDirection.rtl),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(LineChart), findsOneWidget);
    expect(
      tester
          .widget<Directionality>(
            find
                .ancestor(
                  of: find.byType(LineChart),
                  matching: find.byType(Directionality),
                )
                .first,
          )
          .textDirection,
      TextDirection.ltr,
    );
  });

  testWidgets('shows a skeleton while the closes load', (tester) async {
    await tester.pumpWidget(_card(loading: true));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(LineChart), findsNothing);
    expect(find.text('Price history unavailable'), findsNothing);
  });
}
