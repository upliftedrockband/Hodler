import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/landing/presentation/landing_page.dart';
import 'package:hodler/features/landing/presentation/landing_sections.dart';
import 'package:hodler/l10n/app_localizations.dart';

void main() {
  Future<void> pumpLanding(
    WidgetTester tester, {
    Locale locale = const Locale('en'),
    bool reduceMotion = true,
    VoidCallback? onOpenApp,
    ValueChanged<String>? onLocaleSelected,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.darkTheme,
        locale: locale,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(disableAnimations: reduceMotion),
          child: child!,
        ),
        home: LandingPage(
          onOpenApp: onOpenApp ?? () {},
          onLocaleSelected: onLocaleSelected ?? (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the offer and opens the app', (tester) async {
    var opened = 0;
    await pumpLanding(tester, onOpenApp: () => opened++);

    expect(find.textContaining('Your Bitcoin.'), findsOneWidget);
    expect(find.textContaining('In perspective.'), findsOneWidget);
    expect(find.text('Open Hodler'), findsWidgets);

    await tester.tap(find.text('Open Hodler').first);
    expect(opened, 1);
  });

  testWidgets('the tax preview toggles privacy mode', (tester) async {
    await pumpLanding(tester);

    expect(find.text('€ 12,840.20'), findsOneWidget);
    final desktopPreview = find.byKey(const Key('everywhere-desktop-screen'));
    final desktopCapture = find.descendant(
      of: desktopPreview,
      matching: find.byType(Image),
    );
    expect(desktopCapture, findsOneWidget);
    final toggle = find.widgetWithIcon(IconButton, Icons.visibility_outlined);
    await tester.ensureVisible(toggle);
    await tester.tap(toggle);
    await tester.pumpAndSettle();

    expect(find.text('€ 12,840.20'), findsNothing);
    expect(find.text(privacyMask), findsWidgets);
    expect(
      find.widgetWithIcon(IconButton, Icons.visibility_off_outlined),
      findsOneWidget,
    );
    // Privacy mode reaches the real screen captures too, not only the card
    // that carries the toggle: the screenshots are replaced by the lock stand-in.
    expect(desktopCapture, findsNothing);
    expect(
      find.descendant(
        of: desktopPreview,
        matching: find.byIcon(Icons.lock_outline),
      ),
      findsOneWidget,
    );
  });

  testWidgets('shows the same portfolio on every screen', (tester) async {
    final semantics = tester.ensureSemantics();
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    try {
      await pumpLanding(tester);

      await tester.ensureVisible(
        find.textContaining('One portfolio.', findRichText: true),
      );
      expect(
        find.textContaining('One portfolio.', findRichText: true),
        findsOneWidget,
      );
      expect(
        find.textContaining('Every screen.', findRichText: true),
        findsOneWidget,
      );
      expect(find.text('Web app (PWA)'), findsOneWidget);
      expect(find.text('Android (APK)'), findsOneWidget);
      expect(
        find.byKey(const Key('everywhere-desktop-screen')),
        findsOneWidget,
      );
      expect(find.byKey(const Key('everywhere-tablet-screen')), findsOneWidget);
      expect(find.byKey(const Key('everywhere-phone-screen')), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'The same portfolio shown on a desktop, a tablet and a phone.',
        ),
        findsOneWidget,
      );
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      semantics.dispose();
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }
  });

  testWidgets('language chips report the chosen locale', (tester) async {
    String? selected;
    await pumpLanding(tester, onLocaleSelected: (code) => selected = code);

    await tester.ensureVisible(find.text('Deutsch'));
    await tester.tap(find.text('Deutsch'));
    await tester.pumpAndSettle();

    expect(selected, 'de');
  });

  testWidgets('lists every voluntary support route', (tester) async {
    await pumpLanding(tester);

    await tester.ensureVisible(find.text('Support the project'));
    await tester.pumpAndSettle();

    // The source band and the footer both offer the two providers, and the
    // ask stays a footnote: no extra primary call to action appears. The card
    // route is gone, and so is the clone-command widget it used to sit beside.
    expect(find.text('Support the project'), findsOneWidget);
    expect(find.text('Buy me a coffee'), findsNWidgets(2));
    expect(find.text('Support me on Ko-fi'), findsOneWidget);
    expect(find.text('Ko-fi'), findsOneWidget);
    expect(find.text('Pay by card'), findsNothing);
    expect(find.textContaining('git clone'), findsNothing);

    // Both tip buttons lead with the provider's bundled mark: the panel names
    // the services, so a bare open-in-new glyph left them unidentifiable.
    for (final mark in const [
      'assets/images/support/buymeacoffee.png',
      'assets/images/support/kofi.png',
    ]) {
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName == mark,
        ),
        findsOneWidget,
        reason: '$mark is rendered by its support button',
      );
    }
  });

  testWidgets('renders in German', (tester) async {
    await pumpLanding(tester, locale: const Locale('de'));

    expect(find.textContaining('Dein Bitcoin.'), findsOneWidget);
    expect(find.textContaining('Im Überblick.'), findsOneWidget);
    expect(find.text('Hodler öffnen'), findsWidgets);
    expect(
      find.textContaining('Ein Portfolio.', findRichText: true),
      findsOneWidget,
    );
    expect(
      find.textContaining('Jeder Bildschirm.', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('Web-App (PWA)'), findsOneWidget);
  });

  testWidgets('fits phone viewports in English and Arabic', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    try {
      await pumpLanding(tester);
      expect(find.textContaining('Your Bitcoin.'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(const SizedBox.shrink());
      await pumpLanding(tester, locale: const Locale('ar'));
      expect(find.textContaining('بيتكوينك.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }
  });

  testWidgets(
    'the integration rail drifts endlessly and rests under the pointer',
    (tester) async {
      await pumpLanding(tester, reduceMotion: false);

      await tester.ensureVisible(find.byType(IntegrationsSection));
      // Let the visibility check start the loop, then let one tick land.
      await tester.pump();
      await tester.pump();

      final rail = find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable &&
            (widget.axisDirection == AxisDirection.right ||
                widget.axisDirection == AxisDirection.left),
      );
      expect(rail, findsOneWidget);
      final position = tester.state<ScrollableState>(rail).position;
      final start = position.pixels;

      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(position.pixels, greaterThan(start));

      // There is no pause control to stop the loop for good.
      expect(find.widgetWithIcon(IconButton, Icons.pause), findsNothing);

      // Hovering the rail is the one manual stop.
      final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await pointer.addPointer(location: Offset.zero);
      addTearDown(pointer.removePointer);
      await pointer.moveTo(tester.getCenter(rail));
      await tester.pump();
      final hoveredAt = position.pixels;

      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(position.pixels, hoveredAt);

      // Leaving the rail resumes the drift on its own.
      await pointer.moveTo(Offset.zero);
      await tester.pump();
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(position.pixels, greaterThan(hoveredAt));

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('reduced motion keeps the rail static and paged', (tester) async {
    await pumpLanding(tester);

    // One lap only: no duplicates to wrap through.
    expect(find.text('BitBox02'), findsOneWidget);
    expect(find.widgetWithIcon(IconButton, Icons.pause), findsNothing);

    await tester.ensureVisible(find.byType(IntegrationsSection));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithIcon(IconButton, Icons.chevron_right),
      findsOneWidget,
    );
    expect(find.widgetWithIcon(IconButton, Icons.chevron_left), findsOneWidget);
  });

  testWidgets('the footer opens the impressum and returns to the landing', (
    tester,
  ) async {
    await pumpLanding(tester);

    final impressumLink = find.text('Impressum');
    await tester.ensureVisible(impressumLink);
    await tester.pumpAndSettle();
    await tester.tap(impressumLink);
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Operator information has not yet been provided. '
        'This legal notice is incomplete.',
      ),
      findsOneWidget,
    );
    expect(find.text('Operator'), findsOneWidget);
    expect(find.text('[Legal name required]'), findsOneWidget);
    expect(find.text('Address'), findsOneWidget);
    expect(find.text('[Postal address required]'), findsOneWidget);
    expect(find.text('Contact'), findsOneWidget);
    expect(find.text('[Contact email required]'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.textContaining('Your Bitcoin.'), findsOneWidget);
  });

  testWidgets('the connections link opens the FAQ answer in place', (
    tester,
  ) async {
    await pumpLanding(tester);

    // The answer starts collapsed: the FAQ opens on the server question.
    expect(find.text('How do connections work?'), findsOneWidget);
    expect(find.textContaining('Nothing that can spend a coin'), findsNothing);

    await tester.ensureVisible(find.text('How connections work'));
    await tester.tap(find.text('How connections work'));
    await tester.pumpAndSettle();

    expect(
      find.textContaining('Nothing that can spend a coin'),
      findsOneWidget,
    );

    // Closing the answer and following the link again reopens it.
    await tester.ensureVisible(find.text('How do connections work?'));
    await tester.tap(find.text('How do connections work?'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nothing that can spend a coin'), findsNothing);

    await tester.ensureVisible(find.text('How connections work'));
    await tester.tap(find.text('How connections work'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Nothing that can spend a coin'),
      findsOneWidget,
    );
  });
}
