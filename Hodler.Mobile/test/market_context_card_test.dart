import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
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

/// Two years of daily closes ending today, so every window has points to draw.
List<BitcoinPricePoint> _longHistory() {
  final today = DateTime.now();
  final first = DateTime(
    today.year,
    today.month,
    today.day,
  ).subtract(const Duration(days: 730));
  return [
    for (var day = 0; day < 730; day++)
      BitcoinPricePoint(
        date: first.add(Duration(days: day)),
        price: 30000 + day * 20,
      ),
  ];
}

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
  Future<List<BitcoinPricePoint>> Function(DateTime, DateTime)? loadHistory,
  bool loading = false,
  double? price = 54771.50,
  double width = 520,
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
            width: width,
            child: MarketContextCard(
              currentPrice: price,
              currency: FiatCurrency.euro,
              market: _market,
              history: history,
              loadHistory: loadHistory,
              loading: loading,
            ),
          ),
        ),
      ),
    ),
  );
}

/// The move under the price for the selected window, or null while it loads.
String? _windowChange(WidgetTester tester) {
  final finder = find.byKey(const ValueKey('insightsPriceWindowChange'));
  if (finder.evaluate().isEmpty) return null;
  return tester.widget<Text>(finder).textSpan!.toPlainText();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('draws the price history below the three moves', (tester) async {
    await tester.pumpWidget(_card(history: _history()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(LineChart), findsOneWidget);
    expect(find.text('7 DAYS'), findsOneWidget);
    expect(find.text('30 DAYS'), findsOneWidget);
    expect(find.text('1 YEAR'), findsOneWidget);
  });

  testWidgets('shows the selected window move under the price', (tester) async {
    await tester.pumpWidget(_card(history: _longHistory()));
    await tester.pumpAndSettle();

    double moveOf(String text) =>
        double.parse(text.split('%').first.replaceAll('+', ''));

    final year = _windowChange(tester)!;
    expect(year, endsWith('1Y'));
    expect(moveOf(year), closeTo(46.8, 0.2));

    await tester.tap(find.text('1W'));
    await tester.pumpAndSettle();

    final week = _windowChange(tester)!;
    expect(week, endsWith('1W'));
    expect(moveOf(week), closeTo(23.2, 0.2));
    expect(week, isNot(year));
  });

  testWidgets('picks the chart window with the period pills', (tester) async {
    await tester.pumpWidget(_card(history: _longHistory()));
    await tester.pumpAndSettle();

    int spots() => tester
        .widget<LineChart>(find.byType(LineChart))
        .data
        .lineBarsData
        .first
        .spots
        .length;

    for (final label in ['1W', '1M', '3M', '6M', '1Y', '2Y', '3Y', 'Max']) {
      expect(find.text(label), findsOneWidget);
    }

    final year = spots();
    await tester.tap(find.text('1W'));
    await tester.pumpAndSettle();
    final week = spots();

    expect(week, lessThan(year));
    // One week of daily closes plus the live price on the end.
    expect(week, inInclusiveRange(7, 9));
  });

  testWidgets('reads a wider window when a longer period is picked', (
    tester,
  ) async {
    final requested = <DateTime>[];
    List<BitcoinPricePoint> series(DateTime from) => [
      for (var day = 0; day <= 1100; day++)
        BitcoinPricePoint(
          date: from.add(Duration(days: day)),
          price: 30000 + day * 20,
        ),
    ];

    await tester.pumpWidget(
      _card(
        history: _longHistory(),
        loadHistory: (from, to) {
          requested.add(from);
          return Future.value(series(from));
        },
      ),
    );
    await tester.pumpAndSettle();

    int spots() => tester
        .widget<LineChart>(find.byType(LineChart))
        .data
        .lineBarsData
        .first
        .spots
        .length;

    await tester.tap(find.text('3Y'));
    await tester.pumpAndSettle();

    expect(requested, hasLength(1));
    // Three years of closes drawn on a compact chart are sampled down, but the
    // line still covers the whole window.
    expect(spots(), greaterThan(500));

    // Returning to a window already read does not fetch it again.
    await tester.tap(find.text('1Y'));
    await tester.pumpAndSettle();
    expect(requested, hasLength(1));
  });

  testWidgets('shows a skeleton while a newly picked window loads', (
    tester,
  ) async {
    final load = Completer<List<BitcoinPricePoint>>();
    await tester.pumpWidget(
      _card(history: _longHistory(), loadHistory: (_, _) => load.future),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('2Y'));
    await tester.pump();

    expect(find.byType(LineChart), findsNothing);
    expect(_windowChange(tester), isNull);

    load.complete(_longHistory());
    await tester.pumpAndSettle();

    expect(find.byType(LineChart), findsOneWidget);
    expect(_windowChange(tester), isNotNull);
  });

  testWidgets('fits every period pill on a phone without overflowing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_card(history: _history(), width: 360));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    for (final label in ['1W', '1Y', '2Y', '3Y', 'Max']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('opens on the one-year window', (tester) async {
    await tester.pumpWidget(_card(history: _longHistory()));
    await tester.pumpAndSettle();

    final spots = tester
        .widget<LineChart>(find.byType(LineChart))
        .data
        .lineBarsData
        .first
        .spots
        .length;

    expect(spots, greaterThan(360));
  });

  testWidgets('says the history is unavailable instead of drawing a line', (
    tester,
  ) async {
    await tester.pumpWidget(_card(history: const []));
    await tester.pumpAndSettle();

    expect(find.byType(LineChart), findsNothing);
    expect(find.text('Price history unavailable'), findsOneWidget);
    expect(_windowChange(tester), startsWith('\u2014'));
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

  testWidgets('keeps a skeleton where the price goes until it is known', (
    tester,
  ) async {
    await tester.pumpWidget(_card(price: null, loading: true));
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('\u2014'), findsNothing);
    expect(find.byType(ShimmerLoading), findsWidgets);
  });

  testWidgets('says the price is unknown once loading ends empty', (
    tester,
  ) async {
    await tester.pumpWidget(_card(price: null));
    await tester.pumpAndSettle();

    expect(find.text('\u2014'), findsOneWidget);
  });
}
