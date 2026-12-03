import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/promo_card.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_promo_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

Widget _band({
  TextDirection direction = TextDirection.ltr,
  VoidCallback? onTap,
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
        body: Center(
          child: SizedBox(
            width: 900,
            child: InsightsPromoCard(onTap: onTap ?? () {}),
          ),
        ),
      ),
    ),
  );
}

/// The card the dashboard asks for when it shares the yearly chart's column.
Widget _tile() {
  return MaterialApp(
    theme: AppThemes.darkTheme,
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      backgroundColor: AppThemes.bgDark,
      body: Center(
        child: SizedBox(
          width: 464,
          child: InsightsPromoCard(
            onTap: () {},
            layout: PromoCardLayout.plated,
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('renders the Learn & Insights band with an uppercase action',
      (tester) async {
    await tester.pumpWidget(_band());
    await tester.pumpAndSettle();

    expect(find.text('Learn & Insights'), findsOneWidget);
    expect(
      find.text(
        'Understand Bitcoin with clear guides, market context, and answers to '
        'your questions.',
      ),
      findsOneWidget,
    );
    expect(find.text('EXPLORE INSIGHTS'), findsOneWidget);
    expect(find.byIcon(Icons.school_outlined), findsOneWidget);
  });

  testWidgets('opens the insights page when tapped', (tester) async {
    var taps = 0;
    await tester.pumpWidget(_band(onTap: () => taps++));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Learn & Insights'));
    await tester.pump();

    expect(taps, 1);
  });

  testWidgets('mirrors its chevron in RTL', (tester) async {
    await tester.pumpWidget(_band(direction: TextDirection.rtl));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.chevron_left), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNothing);
  });

  testWidgets('falls back to the plated glass tile in the chart column',
      (tester) async {
    await tester.pumpWidget(_tile());
    await tester.pumpAndSettle();

    final card = tester.widget<PromoCard>(find.byType(PromoCard));
    expect(card.layout, PromoCardLayout.plated);
    expect(card.tone, PromoCardTone.glass);
    expect(find.text('Explore insights'), findsOneWidget);
    expect(find.text('EXPLORE INSIGHTS'), findsNothing);
  });
}
