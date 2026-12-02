import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/insights/domain/market_context.dart';
import 'package:hodler/features/insights/domain/market_sentiment.dart';
import 'package:hodler/features/insights/presentation/widgets/fear_greed_card.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_card.dart';
import 'package:hodler/features/insights/presentation/widgets/market_context_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

const _market = MarketContext(sevenDays: -0.1, thirtyDays: -19.8, oneYear: -30);

final _sentiment = MarketSentiment(
  value: 12,
  band: MarketSentimentBand.extremeFear,
  updatedAt: DateTime(2026, 12, 2, 1),
);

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

Widget _pair({
  double width = 1120,
  ThemeData? theme,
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
        backgroundColor: AppThemes.bgDark,
        body: SingleChildScrollView(
          child: Center(
            child: SizedBox(
              width: width,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: InsightsCardRow(
                  children: [
                    const MarketContextCard(
                      currentPrice: 55004.50,
                      currency: FiatCurrency.euro,
                      market: _market,
                    ),
                    FearGreedCard(sentiment: _sentiment),
                  ],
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
  setUpAll(_loadFonts);

  // The default 800 px test surface would stack the pair; give the page the
  // room a desktop browser actually has.
  void desktop(WidgetTester tester) {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('sits the two cards in one row on a wide page', (tester) async {
    desktop(tester);
    await tester.pumpWidget(_pair());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final market = tester.getRect(find.byType(MarketContextCard));
    final fear = tester.getRect(find.byType(FearGreedCard));

    expect(fear.left, greaterThan(market.right));
    expect(fear.top, moreOrLessEquals(market.top));
    expect(fear.bottom, moreOrLessEquals(market.bottom));
    expect(fear.width, moreOrLessEquals(market.width));
  });

  testWidgets('stacks the cards below the row breakpoint', (tester) async {
    desktop(tester);
    await tester.pumpWidget(_pair(width: 800));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final market = tester.getRect(find.byType(MarketContextCard));
    final fear = tester.getRect(find.byType(FearGreedCard));

    expect(fear.top, greaterThan(market.bottom));
    expect(fear.width, moreOrLessEquals(market.width));
  });

  testWidgets('keeps the pair side by side in Arabic', (tester) async {
    desktop(tester);
    await tester.pumpWidget(_pair(width: 1120, direction: TextDirection.rtl));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final market = tester.getRect(find.byType(MarketContextCard));
    final fear = tester.getRect(find.byType(FearGreedCard));

    expect(fear.right, lessThan(market.left));
    expect(fear.top, moreOrLessEquals(market.top));
    expect(fear.bottom, moreOrLessEquals(market.bottom));
  });

  testWidgets('renders the pair in the light theme', (tester) async {
    desktop(tester);
    await tester.pumpWidget(_pair(theme: AppThemes.lightTheme));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Fear & Greed'), findsOneWidget);
    expect(find.text('Bitcoin price now'), findsOneWidget);
  });
}
