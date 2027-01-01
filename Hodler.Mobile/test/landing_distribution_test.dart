import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/landing/presentation/landing_distribution.dart';
import 'package:hodler/features/landing/presentation/landing_page.dart';
import 'package:hodler/features/landing/presentation/landing_site_app.dart';
import 'package:hodler/l10n/app_localizations.dart';

void main() {
  Future<void> pumpLanding(
    WidgetTester tester, {
    VoidCallback? onOpenApp,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.darkTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: LandingPage(onOpenApp: onOpenApp, onLocaleSelected: (_) {}),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder badgeFor(String name) => find.byWidgetPredicate(
    (widget) => widget is DistributionBadge && widget.channel.name == name,
  );

  group('catalogue', () {
    test('every available channel has a destination', () {
      for (final channel in [
        ...DistributionCatalog.mobile,
        ...DistributionCatalog.oneClick,
        ...DistributionCatalog.appStores,
      ]) {
        if (channel.isAvailable) {
          expect(channel.url, isNotNull, reason: channel.name);
          expect(Uri.parse(channel.url!).scheme, 'https', reason: channel.name);
        } else {
          expect(channel.url, isNull, reason: channel.name);
        }
      }
    });

    test('lists what is live and what is planned', () {
      List<String> names(
        List<DistributionChannel> channels,
        DistributionStatus status,
      ) => [
        for (final channel in channels)
          if (channel.status == status) channel.name,
      ];

      expect(
        names(DistributionCatalog.mobile, DistributionStatus.available),
        ['GitHub', 'Obtainium'],
      );
      expect(
        names(DistributionCatalog.mobile, DistributionStatus.planned),
        ['F-Droid', 'Zapstore'],
      );
      expect(
        names(DistributionCatalog.oneClick, DistributionStatus.available),
        ['Zenith', 'PikaPods'],
      );
      expect(
        names(DistributionCatalog.oneClick, DistributionStatus.planned),
        ['TryDirect'],
      );
      expect(
        names(DistributionCatalog.appStores, DistributionStatus.available),
        ['Umbrel', 'Start9'],
      );
    });

    test('links the live listings and the PikaPods vote', () {
      final start9 = DistributionCatalog.appStores.firstWhere(
        (channel) => channel.name == 'Start9',
      );
      final pikaPods = DistributionCatalog.oneClick.firstWhere(
        (channel) => channel.name == 'PikaPods',
      );

      expect(AppLinks.start9Community, 'https://community-registry.start9.com/');
      expect(start9.url, AppLinks.start9Community);
      expect(pikaPods.isAvailable, isTrue);
      expect(pikaPods.action, DistributionAction.vote);
      expect(pikaPods.url, AppLinks.pikaPodsVote);
      expect(AppLinks.pikaPodsVote, contains('feedback.pikapods.com/posts/1326'));
    });
  });

  test('badge rows avoid a lone orphan', () {
    expect(badgeColumnsFor(4, 3), 2);
    expect(badgeColumnsFor(5, 3), 3);
    expect(badgeColumnsFor(3, 3), 3);
    expect(badgeColumnsFor(2, 3), 2);
    expect(badgeColumnsFor(4, 2), 2);
    expect(badgeColumnsFor(5, 1), 1);
  });

  testWidgets('the in-app landing shows the distribution section and still '
      'opens the app', (tester) async {
    var opened = 0;
    await pumpLanding(tester, onOpenApp: () => opened++);

    expect(find.text('Run it your way.'), findsOneWidget);
    expect(find.text('Get the mobile app'), findsOneWidget);
    expect(find.text('Deploy with one click'), findsOneWidget);
    expect(find.text('Available on'), findsOneWidget);
    for (final name in ['GitHub', 'Obtainium', 'Zenith', 'Umbrel', 'Start9']) {
      expect(badgeFor(name), findsOneWidget, reason: name);
    }

    expect(find.text('Open Hodler'), findsWidgets);
    await tester.tap(find.text('Open Hodler').first);
    expect(opened, 1);
  });

  testWidgets('without an app the page leads to the distribution section', (
    tester,
  ) async {
    await pumpLanding(tester);

    expect(find.text('Open Hodler'), findsNothing);
    expect(find.text('Open app'), findsNothing);
    expect(find.text('Get Hodler'), findsWidgets);
    expect(
      find.text(
        'Install the app, start your own server, and get your numbers back.',
      ),
      findsOneWidget,
    );

    final heading = find.text('Run it your way.');
    final scrollable = find.byType(Scrollable).first;
    final before = tester.state<ScrollableState>(scrollable).position.pixels;
    await tester.tap(find.text('Get Hodler').first);
    await tester.pumpAndSettle();
    final after = tester.state<ScrollableState>(scrollable).position.pixels;
    expect(after, greaterThan(before));
    expect(tester.getRect(heading).top, lessThan(400));
  });

  testWidgets('planned channels are labelled and not tappable', (
    tester,
  ) async {
    await pumpLanding(tester);

    expect(find.text('COMING SOON'), findsNWidgets(5));
    for (final name in ['F-Droid', 'Zapstore', 'TryDirect']) {
      expect(
        find.descendant(of: badgeFor(name), matching: find.byType(InkWell)),
        findsNothing,
        reason: name,
      );
    }
    for (final name in ['Zenith', 'PikaPods']) {
      expect(
        find.descendant(of: badgeFor(name), matching: find.byType(InkWell)),
        findsOneWidget,
        reason: name,
      );
    }
    expect(find.text('VOTE FOR'), findsOneWidget);
    expect(AppLinks.pikaPodsVote, contains('feedback.pikapods.com/posts/1326'));
  });

  group('static site locale', () {
    test('a lang parameter wins over the browser', () {
      expect(
        LandingSiteApp.resolveInitialLocale(
          address: Uri.parse('https://www.hodlerapp.eu/?lang=DE'),
          preferred: const [Locale('es')],
        ),
        const Locale('de'),
      );
    });

    test('falls back to the first supported browser language', () {
      expect(
        LandingSiteApp.resolveInitialLocale(
          address: Uri.parse('https://www.hodlerapp.eu/?lang=xx'),
          preferred: const [Locale('fr'), Locale('fa', 'IR'), Locale('de')],
        ),
        const Locale('fa'),
      );
    });

    test('defaults to English', () {
      expect(
        LandingSiteApp.resolveInitialLocale(
          address: Uri.parse('https://www.hodlerapp.eu/'),
          preferred: const [Locale('fr')],
        ),
        const Locale('en'),
      );
    });
  });

  testWidgets('the site app renders the landing without an app action', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      const MediaQuery(
        data: MediaQueryData(disableAnimations: true, size: Size(1280, 900)),
        child: LandingSiteApp(initialLocale: Locale('de')),
      ),
    );
    await tester.pumpAndSettle();

    final page = tester.widget<LandingPage>(find.byType(LandingPage));
    expect(page.onOpenApp, isNull);
    expect(find.text('Hodler holen'), findsWidgets);
    expect(find.text('Hodler öffnen'), findsNothing);
  });
}
