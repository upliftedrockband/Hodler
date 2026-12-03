import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/support_service_button.dart';
import 'package:hodler/features/settings/presentation/widgets/community_support_section.dart';
import 'package:hodler/l10n/app_localizations.dart';

void main() {
  Future<void> pumpSection(
    WidgetTester tester, {
    double width = 1080,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(1440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.darkTheme,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: width,
              child: const CommunitySupportSection(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpPair(
    WidgetTester tester, {
    required double width,
    required bool stacked,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.darkTheme,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: width,
              child: SupportServiceButtons(
                stacked: stacked,
                coffee: const SupportServiceButton.coffee(
                  label: 'Buy me a coffee',
                ),
                kofi: const SupportServiceButton.kofi(
                  label: 'Support me on Ko-fi',
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('the tip pair fills its container and splits it evenly', (
    tester,
  ) async {
    await pumpPair(tester, width: 600, stacked: false);

    final coffee = tester.getSize(find.byType(SupportServiceButton).at(0));
    final kofi = tester.getSize(find.byType(SupportServiceButton).at(1));

    expect(tester.takeException(), isNull);
    expect(coffee.width, 294);
    expect(kofi.width, 294);
    expect(
      tester.getTopLeft(find.byType(SupportServiceButton).at(0)).dy,
      tester.getTopLeft(find.byType(SupportServiceButton).at(1)).dy,
    );
  });

  testWidgets(
    'the tip pair stacks at full width when the container is narrow',
    (tester) async {
      await pumpPair(tester, width: 400, stacked: true);

      final coffee = tester.getSize(find.byType(SupportServiceButton).at(0));
      final kofi = tester.getSize(find.byType(SupportServiceButton).at(1));

      expect(tester.takeException(), isNull);
      expect(coffee.width, 400);
      expect(kofi.width, 400);
      expect(
        tester.getTopLeft(find.byType(SupportServiceButton).at(1)).dy,
        greaterThan(
          tester.getTopLeft(find.byType(SupportServiceButton).at(0)).dy,
        ),
      );
    },
  );

  testWidgets('the settings card stretches the tip pair to its own measure', (
    tester,
  ) async {
    // Wide enough for the two-column community layout (GitHub beside support),
    // so the support card is only half the section and the pair stacks.
    await pumpSection(tester, width: 1080);

    final coffee = tester.getTopLeft(find.byType(SupportServiceButton).at(0));
    final kofi = tester.getTopLeft(find.byType(SupportServiceButton).at(1));
    final cardWidth = tester.getSize(find.byType(SupportServiceButton).at(0));

    expect(tester.takeException(), isNull);
    expect(kofi.dy, greaterThan(coffee.dy));
    // Fills the support card's content column, not the buttons' own measure.
    expect(cardWidth.width, greaterThan(400));
    expect(
      tester.getSize(find.byType(SupportServiceButton).at(1)).width,
      cardWidth.width,
    );
  });

  testWidgets('the settings card keeps the pair on one line when it fits', (
    tester,
  ) async {
    // Below the two-column threshold the GitHub and support actions stack, so
    // the support card owns the section width and the pair shares one row.
    await pumpSection(tester, width: 608, locale: const Locale('de'));

    final coffee = tester.getTopLeft(find.byType(SupportServiceButton).at(0));
    final kofi = tester.getTopLeft(find.byType(SupportServiceButton).at(1));

    expect(tester.takeException(), isNull);
    expect(kofi.dy, coffee.dy);
  });
}
