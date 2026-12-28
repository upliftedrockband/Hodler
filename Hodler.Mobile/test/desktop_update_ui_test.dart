import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/desktop/desktop_paths.dart';
import 'package:hodler/core/desktop/desktop_release_info.dart';
import 'package:hodler/core/desktop/desktop_update_service.dart';
import 'package:hodler/core/desktop/desktop_update_ui.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

class _NoDownloadClient implements DesktopReleaseClient {
  _NoDownloadClient(this.release);

  final DesktopReleaseInfo release;

  @override
  Future<DesktopReleaseInfo> fetchLatest() async => release;

  @override
  Future<void> download(
    String url,
    File destination, {
    void Function(int received, int? total)? onProgress,
  }) async {}
}

class _NoopInstaller implements DesktopUpdateInstaller {
  _NoopInstaller(this.assetName);

  @override
  final String assetName;

  @override
  Future<void> apply({
    required DesktopReleaseInfo release,
    required DesktopReleaseAsset asset,
    required File downloadedFile,
    required String expectedSha256,
  }) async {}
}

void main() {
  testWidgets('shows the update banner and opens settings card', (
    tester,
  ) async {
    final root = Directory.systemTemp.createTempSync('hodler-update-ui-');
    addTearDown(() {
      if (root.existsSync()) root.deleteSync(recursive: true);
    });
    final paths = DesktopPaths(
      os: DesktopOs.linux,
      dataDir: root.path,
      resourcesDir: root.path,
    );
    final service = DesktopUpdateService(
      paths: paths,
      currentVersion: '1.2.2',
      installer: _NoopInstaller('hodler-aio-linux-x64.deb'),
      client: _NoDownloadClient(
        const DesktopReleaseInfo(
          version: '1.3.0',
          tagName: 'v1.3.0',
          releaseUrl: 'https://example.test',
          assets: {},
          checksums: {},
        ),
      ),
    );
    await service.checkForUpdates();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.darkTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => DesktopUpdateBannerHost(
          service: service,
          child: child ?? const SizedBox.shrink(),
        ),
        home: const Scaffold(body: Text('page body')),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Update available'), findsOneWidget);
    expect(find.text('Hodler 1.3.0 is available.'), findsOneWidget);
    expect(find.text('Upgrade'), findsOneWidget);
    expect(find.text('page body'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.darkTheme,
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: SingleChildScrollView(child: DesktopUpdateSection(service: service)),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('UPDATES'), findsOneWidget);
    expect(find.text('App Version 1.2.2'), findsOneWidget);
    expect(find.text('Hodler 1.3.0 is available.'), findsOneWidget);
    expect(find.text('Upgrade'), findsOneWidget);
  });
}
