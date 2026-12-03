import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/insights/domain/bitcoin_news.dart';
import 'package:hodler/features/insights/presentation/widgets/bitcoin_news_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

final _articles = [
  BitcoinNewsArticle(
    title: 'Bitcoin breaks a record',
    url: 'https://cointelegraph.example/story',
    source: 'Cointelegraph',
    publishedAt: DateTime(2026, 12, 2, 10),
    summary: 'The price moved after a quiet week.',
  ),
  BitcoinNewsArticle(
    title: 'A quieter week for miners',
    url: 'https://bitcoinmagazine.example/story',
    source: 'Bitcoin Magazine',
    publishedAt: DateTime(2026, 12, 1, 9),
  ),
];

Widget _app({
  List<BitcoinNewsArticle> articles = const [],
  bool loading = false,
  ThemeData? theme,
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
              child: BitcoinNewsCard(articles: articles, loading: loading),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('lists the headlines with their sources', (tester) async {
    await tester.pumpWidget(_app(articles: _articles));
    await tester.pumpAndSettle();

    expect(find.text('Bitcoin news'), findsOneWidget);
    expect(find.text('Bitcoin breaks a record'), findsOneWidget);
    expect(find.text('COINTELEGRAPH'), findsOneWidget);
    expect(find.text('BITCOIN MAGAZINE'), findsOneWidget);
    expect(find.text('The price moved after a quiet week.'), findsOneWidget);
  });

  testWidgets('caps a long list so the card stays scannable', (tester) async {
    final many = [
      for (var index = 0; index < BitcoinNewsCard.maxVisible + 4; index++)
        BitcoinNewsArticle(
          title: 'Headline $index',
          url: 'https://example.com/$index',
          source: 'Cointelegraph',
        ),
    ];

    await tester.pumpWidget(_app(articles: many));
    await tester.pumpAndSettle();

    expect(
      find.text('Headline ${BitcoinNewsCard.maxVisible - 1}'),
      findsOneWidget,
    );
    expect(
      find.text('Headline ${BitcoinNewsCard.maxVisible}'),
      findsNothing,
    );
  });

  testWidgets('splits the headlines into two columns on a wide card', (
    tester,
  ) async {
    final many = [
      for (var index = 0; index < BitcoinNewsCard.maxVisible; index++)
        BitcoinNewsArticle(
          title: 'Headline $index',
          url: 'https://example.com/$index',
          source: 'Cointelegraph',
          summary: 'A short summary of headline $index.',
        ),
    ];

    await tester.pumpWidget(_app(articles: many, width: 1000));
    await tester.pumpAndSettle();
    final wide = tester.getSize(find.byType(BitcoinNewsCard)).height;

    await tester.pumpWidget(_app(articles: many, width: 640));
    await tester.pumpAndSettle();
    final narrow = tester.getSize(find.byType(BitcoinNewsCard)).height;

    expect(wide, lessThan(narrow));
    expect(find.text('Headline ${BitcoinNewsCard.maxVisible - 1}'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('explains an empty feed instead of an empty card', (
    tester,
  ) async {
    await tester.pumpWidget(_app());
    await tester.pumpAndSettle();

    expect(find.text('Bitcoin news'), findsOneWidget);
    expect(
      find.text(
        'No headlines right now. This card fills in as soon as a feed can be reached.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows a skeleton while the feeds load', (tester) async {
    await tester.pumpWidget(_app(loading: true));
    await tester.pump();

    expect(find.byType(ShimmerLoading), findsWidgets);
    expect(find.text('Bitcoin breaks a record'), findsNothing);
  });

  testWidgets('renders in a right-to-left layout without overflowing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(articles: _articles, direction: TextDirection.rtl, width: 400),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Bitcoin breaks a record'), findsOneWidget);
  });

  testWidgets('renders in the light theme', (tester) async {
    await tester.pumpWidget(
      _app(articles: _articles, theme: AppThemes.lightTheme),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Bitcoin breaks a record'), findsOneWidget);
  });
}
