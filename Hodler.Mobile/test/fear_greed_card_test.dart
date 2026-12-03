import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/insights/domain/market_sentiment.dart';
import 'package:hodler/features/insights/presentation/widgets/fear_greed_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

final _measured = MarketSentiment(
  value: 72,
  band: MarketSentimentBand.greed,
  updatedAt: DateTime(2026, 12, 2, 14, 30),
);

Widget _app({
  MarketSentiment? sentiment,
  ThemeData? theme,
  bool loading = false,
  double width = 900,
  TextDirection direction = TextDirection.ltr,
}) {
  return MaterialApp(
    theme: theme ?? AppThemes.darkTheme,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Directionality(
      textDirection: direction,
      child: Scaffold(
        body: SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: width,
              child: FearGreedCard(
                sentiment: sentiment ?? _measured,
                loading: loading,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('shows the score, its band and when it was measured', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Fear & Greed'), findsOneWidget);
    expect(find.text('72'), findsOneWidget);
    expect(find.text('/100'), findsOneWidget);
    expect(find.text('Greed'), findsOneWidget);
    expect(find.textContaining('Updated'), findsOneWidget);
  });

  testWidgets('says what the reading means in plain language', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Investors are confident and buying. Greed runs highest when prices are climbing.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('names the index as the source', (tester) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.textContaining('alternative.me'), findsOneWidget);
    expect(
      find.textContaining('not a signal to trade on'),
      findsOneWidget,
    );
  });

  testWidgets('keeps the band chip neutral for a neutral reading', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        sentiment: MarketSentiment(
          value: 50,
          band: MarketSentimentBand.neutral,
          updatedAt: DateTime(2026, 12, 2, 14, 30),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Neutral'), findsOneWidget);
    expect(find.byIcon(Icons.remove_rounded), findsOneWidget);
    expect(
      find.text('Investors are unsure, so the mood pulls neither way.'),
      findsOneWidget,
    );
  });

  testWidgets('explains an unavailable index instead of drawing a zero', (
    tester,
  ) async {
    await tester.pumpWidget(_app(sentiment: const MarketSentiment.empty()));
    await tester.pumpAndSettle();

    expect(find.text('Fear & Greed'), findsOneWidget);
    expect(
      find.text(
        'No reading right now. It comes back with the next daily update.',
      ),
      findsOneWidget,
    );
    expect(find.text('\u2014'), findsOneWidget);
    expect(find.text('/100'), findsNothing);
    expect(find.byIcon(Icons.local_fire_department_rounded), findsNothing);
    expect(find.byIcon(Icons.ac_unit_rounded), findsNothing);
  });

  testWidgets('shows a skeleton while the reading loads', (tester) async {
    await tester.pumpWidget(
      _app(sentiment: const MarketSentiment.empty(), loading: true),
    );
    await tester.pump();

    expect(find.byType(ShimmerLoading), findsWidgets);
    expect(find.text('72'), findsNothing);
  });

  testWidgets('stacks without overflowing on a narrow phone', (tester) async {
    await tester.pumpWidget(_app(width: 360));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('72'), findsOneWidget);
  });

  testWidgets('mirrors in a right-to-left layout without overflowing', (
    tester,
  ) async {
    await tester.pumpWidget(_app(direction: TextDirection.rtl, width: 400));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('72'), findsOneWidget);
  });

  testWidgets('renders in the light theme', (tester) async {
    await tester.pumpWidget(_app(theme: AppThemes.lightTheme));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Greed'), findsOneWidget);
  });
}
