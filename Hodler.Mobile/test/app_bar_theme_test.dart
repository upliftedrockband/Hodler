import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_app_bar.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The app bar is transparent so the glass page shows through it. Material 3
/// would otherwise paint `surfaceTint` (the orange primary) over it as soon as
/// the page scrolls under the bar, turning the whole header brown-orange.
void main() {
  for (final entry in {
    'dark': AppThemes.darkTheme,
    'light': AppThemes.lightTheme,
  }.entries) {
    testWidgets('${entry.key}: a scrolled app bar keeps its glass background', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: entry.value,
          home: Scaffold(
            appBar: AppBar(title: const Text('Insights')),
            body: ListView(
              children: List.generate(
                40,
                (index) => SizedBox(height: 60, child: Text('Row $index')),
              ),
            ),
          ),
        ),
      );

      Material appBarMaterial() => tester.widget<Material>(
        find
            .descendant(
              of: find.byType(AppBar),
              matching: find.byType(Material),
            )
            .first,
      );

      expect(appBarMaterial().color, Colors.transparent);

      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();

      final material = appBarMaterial();
      expect(material.color, Colors.transparent);
      expect(material.elevation, 0);
      expect(material.surfaceTintColor, Colors.transparent);
    });

    test(
      '${entry.key}: status bar icons contrast with the theme background',
      () {
        final overlay = entry.value.appBarTheme.systemOverlayStyle;
        final expected = entry.key == 'light'
            ? Brightness.dark
            : Brightness.light;

        expect(overlay, isNotNull);
        expect(overlay!.statusBarIconBrightness, expected);
        expect(
          overlay.statusBarBrightness,
          entry.key == 'light' ? Brightness.light : Brightness.dark,
        );
      },
    );
  }

  testWidgets('the shared bar frosts what passes behind it', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.darkTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(
          extendBodyBehindAppBar: true,
          appBar: HodlerAppBar(title: 'Insights'),
          body: SizedBox.expand(),
        ),
      ),
    );

    // A blur of the page behind the bar is what makes it read as glass rather
    // than as a tinted black strip.
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byType(BackdropFilter),
      ),
      findsOneWidget,
    );

    // The frosted panel has to fill the bar and carry a mostly opaque tint.
    // A childless DecoratedBox under the bar's loose constraints collapses to
    // zero and the bar silently looks fully transparent.
    final surface = find.descendant(
      of: find.byType(BackdropFilter),
      matching: find.byType(DecoratedBox),
    );
    expect(tester.getSize(surface).height, kToolbarHeight);
    expect(tester.getSize(surface).width, greaterThan(0));

    final tint =
        (tester.widget<DecoratedBox>(surface).decoration as BoxDecoration)
            .color!;
    expect(tint.a, greaterThan(0.7));
  });
}
