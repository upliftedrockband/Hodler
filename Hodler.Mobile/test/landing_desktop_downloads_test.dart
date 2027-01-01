import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/desktop/desktop_core.dart';
import 'package:hodler/core/desktop/desktop_paths.dart';
import 'package:hodler/core/desktop/desktop_release_info.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/landing/presentation/landing_desktop_downloads.dart';
import 'package:hodler/l10n/app_localizations.dart';

void main() {
  test('landing asset names match the desktop updater', () {
    for (final edition in DesktopDownloadEdition.values) {
      final variant = edition == DesktopDownloadEdition.allInOne
          ? DesktopBuildVariant.allInOne
          : DesktopBuildVariant.client;
      for (final os in DesktopDownloadOs.values) {
        final desktopOs = switch (os) {
          DesktopDownloadOs.windows => DesktopOs.windows,
          DesktopDownloadOs.macos => DesktopOs.macos,
          DesktopDownloadOs.linux => DesktopOs.linux,
        };
        for (final arch in desktopArchesFor(os)) {
          for (final linuxPackage
              in os == DesktopDownloadOs.linux
                  ? DesktopLinuxPackage.values
                  : [DesktopLinuxPackage.deb]) {
            final target = DesktopUpdateTarget(
              os: desktopOs,
              arch: arch.name,
              linuxFlavor: linuxPackage == DesktopLinuxPackage.appImage
                  ? DesktopLinuxFlavor.appImage
                  : DesktopLinuxFlavor.deb,
            );
            expect(
              desktopDownloadAssetName(
                edition: edition,
                os: os,
                arch: arch,
                linuxPackage: linuxPackage,
              ),
              desktopReleaseAssetName(variant: variant, target: target),
              reason: '$edition $os ${arch.name} $linuxPackage',
            );
          }
        }
      }
    }
  });

  test('links target the injected release tag with a latest fallback', () {
    expect(
      desktopDownloadUrl(
        asset: 'hodler-aio-windows-x64-setup.exe',
        releaseTag: 'v1.2.5',
      ),
      'https://github.com/upliftedrockband/Hodler/releases/download/v1.2.5/'
      'hodler-aio-windows-x64-setup.exe',
    );
    expect(
      desktopDownloadUrl(asset: 'SHA256SUMS.txt', releaseTag: ''),
      'https://github.com/upliftedrockband/Hodler/releases/latest/download/'
      'SHA256SUMS.txt',
    );
    expect(
      desktopReleaseUrl('v1.2.5'),
      'https://github.com/upliftedrockband/Hodler/releases/tag/v1.2.5',
    );
    expect(
      desktopReleaseUrl(''),
      'https://github.com/upliftedrockband/Hodler/releases/latest',
    );
    expect(desktopReleaseVersionLabel('1.2.5'), 'v1.2.5');
    expect(desktopReleaseVersionLabel('v1.2.5'), 'v1.2.5');
  });

  test('detects desktop operating systems and sensible architectures', () {
    expect(
      detectDesktopDownloadOs(TargetPlatform.macOS),
      DesktopDownloadOs.macos,
    );
    expect(
      detectDesktopDownloadOs(TargetPlatform.linux),
      DesktopDownloadOs.linux,
    );
    expect(
      detectDesktopDownloadOs(TargetPlatform.windows),
      DesktopDownloadOs.windows,
    );
    expect(
      detectDesktopDownloadOs(TargetPlatform.android),
      DesktopDownloadOs.windows,
    );
    expect(
      defaultDesktopDownloadArch(DesktopDownloadOs.macos),
      DesktopDownloadArch.arm64,
    );
    expect(
      defaultDesktopDownloadArch(DesktopDownloadOs.windows),
      DesktopDownloadArch.x64,
    );
    expect(desktopArchesFor(DesktopDownloadOs.linux), [
      DesktopDownloadArch.x64,
    ]);
  });

  Future<void> pumpSection(
    WidgetTester tester, {
    String releaseTag = 'v1.2.5',
    DesktopDownloadOs? initialOs,
    ValueChanged<String>? onOpenLink,
  }) async {
    tester.view.physicalSize = const Size(1280, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.darkTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          backgroundColor: const Color(0xFF0A0A0C),
          body: SingleChildScrollView(
            child: DesktopDownloadsSection(
              releaseTag: releaseTag,
              initialOs: initialOs,
              onOpenLink: onOpenLink,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the latest version and both editions for the platform', (
    tester,
  ) async {
    final opened = <String>[];
    await pumpSection(
      tester,
      initialOs: DesktopDownloadOs.windows,
      onOpenLink: opened.add,
    );

    expect(find.text('Latest release v1.2.5'), findsOneWidget);
    expect(find.text('All-in-One'), findsOneWidget);
    expect(find.text('Desktop Client'), findsOneWidget);
    expect(find.text('Download .exe'), findsNWidgets(2));
    expect(find.text('hodler-aio-windows-x64-setup.exe'), findsOneWidget);
    expect(find.text('hodler-client-windows-x64-setup.exe'), findsOneWidget);

    await tester.tap(find.byKey(const Key('desktop-download-aio-primary')));
    await tester.tap(find.byKey(const Key('desktop-download-client-primary')));
    expect(opened, [
      'https://github.com/upliftedrockband/Hodler/releases/download/v1.2.5/'
          'hodler-aio-windows-x64-setup.exe',
      'https://github.com/upliftedrockband/Hodler/releases/download/v1.2.5/'
          'hodler-client-windows-x64-setup.exe',
    ]);

    await tester.tap(find.byKey(const Key('desktop-arch-arm64')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('desktop-download-aio-primary')));
    expect(opened.last, contains('hodler-aio-windows-arm64-setup.exe'));
  });

  testWidgets('switching to Linux offers both deb and AppImage per edition', (
    tester,
  ) async {
    final opened = <String>[];
    await pumpSection(
      tester,
      initialOs: DesktopDownloadOs.windows,
      onOpenLink: opened.add,
    );

    await tester.tap(find.byKey(const Key('desktop-os-linux')));
    await tester.pumpAndSettle();

    expect(find.text('Download .deb'), findsNWidgets(2));
    expect(find.text('Download AppImage'), findsNWidgets(2));
    expect(find.byKey(const Key('desktop-arch-arm64')), findsNothing);
    expect(find.textContaining('hodler-aio-linux-x64.deb'), findsOneWidget);
    expect(
      find.textContaining('hodler-client-linux-x64.AppImage'),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('desktop-download-aio-appImage')));
    await tester.tap(find.byKey(const Key('desktop-download-client-deb')));
    expect(opened, [
      'https://github.com/upliftedrockband/Hodler/releases/download/v1.2.5/'
          'hodler-aio-linux-x64.AppImage',
      'https://github.com/upliftedrockband/Hodler/releases/download/v1.2.5/'
          'hodler-client-linux-x64.deb',
    ]);
  });

  testWidgets('detects the running system and defaults macOS to ARM64', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    try {
      await pumpSection(tester, onOpenLink: (_) {});

      expect(find.text('hodler-aio-macos-arm64.dmg'), findsOneWidget);
      expect(find.text('Download .dmg'), findsNWidgets(2));
      expect(find.byKey(const Key('desktop-arch-arm64')), findsOneWidget);
    } finally {
      debugDefaultTargetPlatformOverride = null;
    }
  });

  testWidgets('falls back to releases/latest when no tag was injected', (
    tester,
  ) async {
    final opened = <String>[];
    await pumpSection(
      tester,
      releaseTag: '',
      initialOs: DesktopDownloadOs.windows,
      onOpenLink: opened.add,
    );

    expect(find.text('Latest release on GitHub'), findsOneWidget);
    expect(find.text('SHA256 checksums'), findsOneWidget);
    expect(find.text('All releases'), findsOneWidget);

    await tester.tap(find.byKey(const Key('desktop-download-aio-primary')));
    await tester.tap(find.text('SHA256 checksums'));
    await tester.tap(find.text('All releases'));
    expect(opened, [
      'https://github.com/upliftedrockband/Hodler/releases/latest/download/'
          'hodler-aio-windows-x64-setup.exe',
      'https://github.com/upliftedrockband/Hodler/releases/latest/download/'
          'SHA256SUMS.txt',
      'https://github.com/upliftedrockband/Hodler/releases/latest',
    ]);
  });
}
