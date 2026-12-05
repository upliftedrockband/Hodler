import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/insights/presentation/widgets/bitcoin_whitepaper_section.dart';
import 'package:hodler/features/insights/presentation/widgets/learn_section_header.dart';
import 'package:hodler/features/insights/presentation/widgets/lightning_network_section.dart';
import 'package:hodler/features/insights/presentation/widgets/lightning_routing_diagram.dart';
import 'package:hodler/l10n/app_localizations.dart';

Widget _app(
  Widget section, {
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
            child: SizedBox(width: width, child: section),
          ),
        ),
      ),
    ),
  );
}

Future<void> _expand(WidgetTester tester, String title) async {
  await tester.tap(find.text(title));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('keeps both learning sections folded until their header is tapped', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const BitcoinWhitepaperSection()));
    await tester.pumpAndSettle();

    expect(find.text('The Bitcoin white paper'), findsOneWidget);
    expect(find.text('Bitcoin foundations'), findsOneWidget);
    expect(find.byType(ExplanationTabs), findsNothing);
    expect(
      find.textContaining('Imagine a shared notebook for money'),
      findsNothing,
    );

    await _expand(tester, 'The Bitcoin white paper');
    expect(find.byType(ExplanationTabs), findsOneWidget);
    expect(
      find.textContaining('Imagine a shared notebook for money'),
      findsOneWidget,
    );

    await tester.tap(find.text('The Bitcoin white paper'));
    await tester.pumpAndSettle();
    expect(find.byType(ExplanationTabs), findsNothing);
    expect(
      find.textContaining('Imagine a shared notebook for money'),
      findsNothing,
    );

    await tester.pumpWidget(_app(const LightningNetworkSection()));
    await tester.pumpAndSettle();

    expect(find.text('The Lightning Network'), findsOneWidget);
    expect(find.byType(ExplanationTabs), findsNothing);
    expect(find.byType(LightningRoutingDiagram), findsNothing);

    await _expand(tester, 'The Lightning Network');
    expect(find.byType(ExplanationTabs), findsOneWidget);
    expect(find.byType(LightningRoutingDiagram), findsOneWidget);
  });

  testWidgets('the level switch fills its 48dp tap targets', (tester) async {
    await tester.pumpWidget(_app(const BitcoinWhitepaperSection()));
    await tester.pumpAndSettle();
    await _expand(tester, 'The Bitcoin white paper');

    final tabs = find.byType(ExplanationTabs);
    expect(tester.getSize(tabs).height, 58);

    // The selected plate must fill the recess's inner height, not collapse to
    // the height of its label inside a taller track.
    final plates = find.descendant(
      of: tabs,
      matching: find.byType(AnimatedContainer),
    );
    expect(plates, findsNWidgets(2));
    for (final plate in plates.evaluate()) {
      expect(tester.getSize(find.byWidget(plate.widget)).height, 48);
    }
  });

  testWidgets('switches the white paper between its two levels', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const BitcoinWhitepaperSection()));
    await tester.pumpAndSettle();
    await _expand(tester, 'The Bitcoin white paper');

    expect(
      find.textContaining('Imagine a shared notebook for money'),
      findsOneWidget,
    );

    await tester.tap(find.text('Technical'));
    await tester.pumpAndSettle();

    expect(find.text('The big idea · ELI5'), findsNothing);
    expect(find.textContaining('Bitcoin'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switches the Lightning section between its two levels', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const LightningNetworkSection()));
    await tester.pumpAndSettle();
    await _expand(tester, 'The Lightning Network');

    expect(find.text('Open a shared tab'), findsOneWidget);

    await tester.tap(find.text('Technical'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('renders both sections on a phone without overflowing', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const BitcoinWhitepaperSection(), width: 360));
    await tester.pumpAndSettle();
    await _expand(tester, 'The Bitcoin white paper');
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(_app(const LightningNetworkSection(), width: 360));
    await tester.pumpAndSettle();
    await _expand(tester, 'The Lightning Network');
    expect(tester.takeException(), isNull);
    expect(find.byType(LightningRoutingDiagram), findsOneWidget);
  });

  testWidgets('renders in the light theme and right-to-left', (tester) async {
    await tester.pumpWidget(
      _app(
        const BitcoinWhitepaperSection(),
        theme: AppThemes.lightTheme,
        direction: TextDirection.rtl,
      ),
    );
    await tester.pumpAndSettle();
    await _expand(tester, 'The Bitcoin white paper');
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      _app(
        const LightningNetworkSection(),
        theme: AppThemes.lightTheme,
        direction: TextDirection.rtl,
      ),
    );
    await tester.pumpAndSettle();
    await _expand(tester, 'The Lightning Network');
    expect(tester.takeException(), isNull);
  });
}
