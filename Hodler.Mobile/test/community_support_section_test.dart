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

  Future<void> pumpGroup(
    WidgetTester tester, {
    required double width,
    required bool stacked,
  }) async {
    tester.view.physicalSize = const Size(1000, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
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
                patreon: const SupportServiceButton.patreon(
                  label: 'Support me on Patreon',
                ),
                bitcoin: const SupportServiceButton.bitcoin(label: 'Donate'),
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('the support group fills its container in two even columns', (
    tester,
  ) async {
    await pumpGroup(tester, width: 900, stacked: false);

    for (var i = 0; i < 4; i++) {
      final button = tester.getSize(find.byType(SupportServiceButton).at(i));
      expect(tester.takeException(), isNull);
      expect(button.width, 444, reason: 'button $i');
    }
    expect(
      tester.getTopLeft(find.byType(SupportServiceButton).at(0)).dy,
      tester.getTopLeft(find.byType(SupportServiceButton).at(1)).dy,
    );
    expect(
      tester.getTopLeft(find.byType(SupportServiceButton).at(2)).dy,
      tester.getTopLeft(find.byType(SupportServiceButton).at(3)).dy,
    );
    expect(
      tester.getTopLeft(find.byType(SupportServiceButton).at(2)).dy,
      greaterThan(
        tester.getTopLeft(find.byType(SupportServiceButton).at(0)).dy,
      ),
    );
  });

  testWidgets('the support group stacks at full width when it is narrow', (
    tester,
  ) async {
    await pumpGroup(tester, width: 400, stacked: true);

    expect(tester.takeException(), isNull);
    for (var i = 0; i < 4; i++) {
      final button = tester.getSize(find.byType(SupportServiceButton).at(i));
      expect(button.width, 400, reason: 'button $i');
      if (i > 0) {
        expect(
          tester.getTopLeft(find.byType(SupportServiceButton).at(i)).dy,
          greaterThan(
            tester
                .getTopLeft(find.byType(SupportServiceButton).at(i - 1))
                .dy,
          ),
        );
      }
    }
  });

  testWidgets('the settings card stretches the support group to its measure', (
    tester,
  ) async {
    // Wide enough for the two-column community layout (GitHub beside support),
    // so the support card is only half the section and the group stacks.
    await pumpSection(tester, width: 1080);

    final cardWidth = tester.getSize(find.byType(SupportServiceButton).at(0));

    expect(tester.takeException(), isNull);
    for (var i = 1; i < 4; i++) {
      expect(
        tester.getTopLeft(find.byType(SupportServiceButton).at(i)).dy,
        greaterThan(
          tester.getTopLeft(find.byType(SupportServiceButton).at(i - 1)).dy,
        ),
      );
      expect(
        tester.getSize(find.byType(SupportServiceButton).at(i)).width,
        cardWidth.width,
      );
    }
    // Fills the support card's content column, not the buttons' own measure.
    expect(cardWidth.width, greaterThan(400));
  });

  test('the support group breaks exactly at its stated width', () {
    // The settings support card is far narrower than this, so in practice the
    // group stacks there; the breakpoint matters for the wide landing layout.
    expect(SupportServiceButtons.stacksAt(659), isTrue);
    expect(SupportServiceButtons.stacksAt(660), isFalse);
  });
}
