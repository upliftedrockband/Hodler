import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/core/widgets/support_options_dialog.dart';
import 'package:hodler/core/widgets/support_service_button.dart';
import 'package:hodler/features/landing/presentation/landing_hero_3d.dart';
import 'package:hodler/features/landing/presentation/landing_page.dart';
import 'package:hodler/features/landing/presentation/landing_reveal.dart';
import 'package:hodler/features/landing/presentation/landing_sections.dart';
import 'package:hodler/features/landing/presentation/privacy_policy_page.dart';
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
    if (reduceMotion) {
      await tester.pumpAndSettle();
    } else {
      // The hero is a continuously ticking 3D scene; settle only the first
      // layout, then let the caller drive its own frames.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  testWidgets('the hero uses the generated glass-coin stage', (tester) async {
    await pumpLanding(tester);

    expect(find.byType(Hero3DScene), findsWidgets);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName.contains('hero-3d'),
      ),
      findsWidgets,
    );
    // Chapters below the fold are wrapped in the fade-in reveal.
    expect(find.byType(LandingReveal), findsWidgets);
  });

  testWidgets('the RTL hero keeps its glass-coin stage in view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(2000, 1200);
    tester.view.devicePixelRatio = 1;
    try {
      await pumpLanding(tester, locale: const Locale('ar'));
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName.contains('hero-3d'),
        ),
        findsOneWidget,
      );
      expect(find.text('منذ بداية العام'), findsNothing);
      expect(find.text('متوسط التكلفة'), findsNothing);
      expect(find.text('معفى من الضرائب'), findsNothing);
    } finally {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }
  });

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
    final portfolioCard = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/images/screenshots/Hodler_PortfolioValueChart_Mobile.png',
    );
    expect(portfolioCard, findsOneWidget);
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
    expect(portfolioCard, findsNothing);
    expect(desktopCapture, findsNothing);
    expect(
      find.descendant(
        of: desktopPreview,
        matching: find.byIcon(Icons.lock_outline),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the portfolio card sits in the product chapter, not the hero', (
    tester,
  ) async {
    await pumpLanding(tester);

    final chart = find.byWidgetPredicate(
      (widget) =>
          widget is Image &&
          widget.image is AssetImage &&
          (widget.image as AssetImage).assetName ==
              'assets/images/screenshots/Hodler_PortfolioValueChart_Mobile.png',
    );

    // The hero sells the offer; the capture belongs to the chapter that
    // explains its figures.
    expect(
      find.descendant(of: find.byType(LandingHero), matching: chart),
      findsNothing,
    );
    expect(
      find.descendant(of: find.byType(FeaturesSection), matching: chart),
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

  testWidgets('opens every voluntary support route from one trigger', (
    tester,
  ) async {
    await pumpLanding(tester);

    await tester.ensureVisible(find.text('Support the project'));
    await tester.pumpAndSettle();

    // The source band carries the only ask, and it stays a footnote: a single
    // trigger replaces the row of provider buttons, so no extra primary call
    // to action or inline brand wall appears.
    expect(find.text('Support the project'), findsOneWidget);
    expect(find.text('Ways to support'), findsOneWidget);
    expect(find.byType(SupportServiceButton), findsNothing);
    expect(find.text('Buy me a coffee'), findsNothing);
    expect(find.text('Pay by card'), findsNothing);
    expect(find.textContaining('git clone'), findsNothing);

    await tester.ensureVisible(find.text('Ways to support'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ways to support'));
    await tester.pumpAndSettle();

    expect(find.byType(SupportOptionsDialog), findsOneWidget);
    expect(find.text('Buy me a coffee'), findsOneWidget);
    expect(find.text('Support me on Ko-fi'), findsOneWidget);
    expect(find.text('Support me on Patreon'), findsOneWidget);
    expect(find.text('Support me on Liberapay'), findsOneWidget);
    expect(find.text('Donate'), findsOneWidget);
    expect(find.textContaining('liberapay.com'), findsOneWidget);

    // Every support button leads with its bundled mark: the panel names the
    // services, so a bare open-in-new glyph left them unidentifiable. The
    // Bitcoin mark follows its label and carries the word "bitcoin" itself.
    for (final mark in const [
      'assets/images/support/buymeacoffee.png',
      'assets/images/support/kofi.png',
      'assets/images/support/patreon.png',
      'assets/images/support/liberapay.png',
      'assets/images/support/bitcoin.png',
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

  testWidgets('the footer closes with the lockup and four quiet links', (
    tester,
  ) async {
    await pumpLanding(tester);

    final footer = find.byType(FooterSection);
    await tester.ensureVisible(footer);
    await tester.pumpAndSettle();

    // The lockup still opens the row; the closing links end it.
    expect(
      find.descendant(
        of: footer,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Image &&
              widget.image is AssetImage &&
              (widget.image as AssetImage).assetName ==
                  'assets/logo/hodler_logo.png',
        ),
      ),
      findsOneWidget,
    );
    for (final label in const [
      'Privacy',
      'Impressum',
      'Terms of Use',
      'Source',
    ]) {
      expect(
        find.descendant(of: footer, matching: find.text(label)),
        findsOneWidget,
        reason: '$label is one of the footer links',
      );
    }
    // Nothing repeats the chapters above: the tagline, the project/support
    // groups and the legal stamp are gone, so the row holds only its links.
    expect(
      find.descendant(of: footer, matching: find.byType(TextButton)),
      findsNWidgets(4),
    );
    expect(
      find.descendant(of: footer, matching: find.textContaining('no bullshit')),
      findsNothing,
    );
    expect(
      find.descendant(of: footer, matching: find.text('Bitcoin only.')),
      findsNothing,
    );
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
      find.text('Operator information for this Hodler instance.'),
      findsOneWidget,
    );
    expect(find.text('Operator'), findsOneWidget);
    expect(find.text('Hodler — Assem Hussein'), findsOneWidget);
    expect(find.text('Address'), findsOneWidget);
    expect(
      find.text(
        'c/o Online-Impressum 13788\n'
        'Europaring 90\n'
        '53757 Sankt Augustin',
      ),
      findsOneWidget,
    );
    expect(find.text('Contact'), findsOneWidget);
    expect(find.text('uplifted-rockband@proton.me'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.textContaining('Your Bitcoin.'), findsOneWidget);
  });

  testWidgets('the footer opens the terms of use and returns to the landing', (
    tester,
  ) async {
    await pumpLanding(tester);

    final termsLink = find.descendant(
      of: find.byType(FooterSection),
      matching: find.text('Terms of Use'),
    );
    await tester.ensureVisible(termsLink);
    await tester.pumpAndSettle();
    await tester.tap(termsLink);
    await tester.pumpAndSettle();

    expect(find.text('Terms of Use and Disclaimer'), findsOneWidget);
    expect(find.text('Last updated: December 2026'), findsOneWidget);
    expect(find.textContaining('operated by Assem Hussein'), findsOneWidget);
    expect(find.text('Scope and provider'), findsWidgets);
    expect(find.text('Limitation of liability'), findsWidgets);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(find.textContaining('Your Bitcoin.'), findsOneWidget);
  });

  testWidgets('the terms of use jump to a section and read in German', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    try {
      await pumpLanding(tester, locale: const Locale('de'));
      final termsLink = find.descendant(
        of: find.byType(FooterSection),
        matching: find.text('Haftungsausschluss'),
      );
      await tester.ensureVisible(termsLink);
      await tester.pumpAndSettle();
      await tester.tap(termsLink);
      await tester.pumpAndSettle();

      expect(
        find.text('Nutzungsbedingungen und Haftungsausschluss'),
        findsOneWidget,
      );
      expect(
        find.text('Anwendbares Recht und Salvatorische Klausel'),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);

      final contentsEntry = find
          .text('Anwendbares Recht und Salvatorische Klausel')
          .first;
      await tester.ensureVisible(contentsEntry);
      await tester.tap(contentsEntry);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }
  });

  testWidgets(
    'the footer opens the privacy policy and returns to the landing',
    (tester) async {
      await pumpLanding(tester);

      final privacyLink = find.descendant(
        of: find.byType(FooterSection),
        matching: find.text('Privacy'),
      );
      await tester.ensureVisible(privacyLink);
      await tester.pumpAndSettle();
      await tester.tap(privacyLink);
      await tester.pumpAndSettle();

      expect(find.text('Privacy Policy'), findsOneWidget);
      expect(find.text('Last updated: December 2026'), findsOneWidget);
      expect(find.text('Hodler — Assem Hussein'), findsOneWidget);
      expect(find.text('uplifted-rockband@proton.me'), findsOneWidget);
      expect(find.text('Who is responsible'), findsWidgets);
      expect(find.text('Your rights'), findsWidgets);

      await tester.tap(find.byIcon(Icons.arrow_back));
      await tester.pumpAndSettle();

      expect(find.textContaining('Your Bitcoin.'), findsOneWidget);
    },
  );

  testWidgets('the privacy policy jumps to a section and reads in German', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    try {
      await pumpLanding(tester, locale: const Locale('de'));
      final privacyLink = find.descendant(
        of: find.byType(FooterSection),
        matching: find.text('Datenschutz'),
      );
      await tester.ensureVisible(privacyLink);
      await tester.pumpAndSettle();
      await tester.tap(privacyLink);
      await tester.pumpAndSettle();

      expect(find.text('Datenschutzerklärung'), findsOneWidget);
      expect(find.text('Ihre Rechte'), findsWidgets);
      expect(tester.takeException(), isNull);

      // The contents rail is a real navigation aid, not decoration: tapping an
      // entry scrolls its heading into the viewport.
      final contentsEntry = find.text('Speicherdauer').first;
      await tester.tap(contentsEntry);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }
  });

  testWidgets('the privacy policy reads on a phone without a contents wall', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    try {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppThemes.darkTheme,
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const LandingPrivacyPolicyPage(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Datenschutzerklärung'), findsOneWidget);
      // Compact layouts skip the 15-row contents list and start with the
      // document itself; the section is still in the tree below the fold.
      expect(find.text('Inhalt'), findsNothing);
      expect(find.text('Wer verantwortlich ist'), findsOneWidget);
      expect(tester.takeException(), isNull);
    } finally {
      await tester.pumpWidget(const SizedBox.shrink());
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    }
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
