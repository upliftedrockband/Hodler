import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/desktop/desktop_paths.dart';
import 'package:hodler/core/desktop/desktop_release_info.dart';
import 'package:hodler/core/desktop/desktop_update_service.dart';

class _FakeClient implements DesktopReleaseClient {
  _FakeClient({
    required this.release,
    this.bytes = const [],
    this.failFetch = false,
  });

  final DesktopReleaseInfo release;
  final List<int> bytes;
  final bool failFetch;
  int downloads = 0;

  @override
  Future<DesktopReleaseInfo> fetchLatest() async {
    if (failFetch) throw Exception('offline');
    return release;
  }

  @override
  Future<void> download(
    String url,
    File destination, {
    void Function(int received, int? total)? onProgress,
  }) async {
    downloads++;
    await destination.parent.create(recursive: true);
    await destination.writeAsBytes(bytes);
    onProgress?.call(bytes.length, bytes.length);
  }
}

class _FakeInstaller implements DesktopUpdateInstaller {
  _FakeInstaller(this.assetName);

  @override
  final String assetName;
  int applied = 0;
  DesktopReleaseInfo? release;
  File? file;

  @override
  Future<void> apply({
    required DesktopReleaseInfo release,
    required DesktopReleaseAsset asset,
    required File downloadedFile,
    required String expectedSha256,
  }) async {
    applied++;
    this.release = release;
    file = downloadedFile;
  }
}

DesktopPaths _tempPaths() {
  final root = Directory.systemTemp.createTempSync('hodler-update-test-');
  addTearDown(() {
    if (root.existsSync()) root.deleteSync(recursive: true);
  });
  return DesktopPaths(
    os: DesktopOs.linux,
    dataDir: root.path,
    resourcesDir: root.path,
  );
}

DesktopReleaseInfo _release({
  String version = '1.3.0',
  String assetName = 'hodler-aio-linux-x64.deb',
  String? checksum,
  List<int> bytes = const [1, 2, 3],
}) {
  final sha = checksum ?? sha256.convert(bytes).toString();
  return DesktopReleaseInfo(
    version: version,
    tagName: 'v$version',
    releaseUrl: 'https://example.test/release',
    assets: {
      assetName: DesktopReleaseAsset(
        name: assetName,
        url: 'https://example.test/$assetName',
        size: bytes.length,
      ),
    },
    checksums: {assetName: sha},
  );
}

void main() {
  test('an automatic check is silent about offline failures', () async {
    final paths = _tempPaths();
    final installer = _FakeInstaller('hodler-aio-linux-x64.deb');
    final service = DesktopUpdateService(
      paths: paths,
      currentVersion: '1.2.2',
      installer: installer,
      client: _FakeClient(release: _release(), failFetch: true),
    );

    await service.checkForUpdates();
    expect(service.status, DesktopUpdateStatus.idle);
    expect(service.error, isNull);

    await service.checkForUpdates(manual: true);
    expect(service.status, DesktopUpdateStatus.error);
    expect(service.error, contains('offline'));
  });

  test('shows an available update when the release is newer', () async {
    final paths = _tempPaths();
    final installer = _FakeInstaller('hodler-aio-linux-x64.deb');
    final service = DesktopUpdateService(
      paths: paths,
      currentVersion: '1.2.2',
      installer: installer,
      client: _FakeClient(release: _release(version: '1.3.0')),
    );

    await service.checkForUpdates();
    expect(service.status, DesktopUpdateStatus.available);
    expect(service.release?.version, '1.3.0');
    expect(service.showBanner, isTrue);
    service.dismissBanner();
    expect(service.showBanner, isFalse);
  });

  test('reports up to date when the current build is already latest', () async {
    final paths = _tempPaths();
    final installer = _FakeInstaller('hodler-aio-linux-x64.deb');
    final service = DesktopUpdateService(
      paths: paths,
      currentVersion: '1.2.2',
      installer: installer,
      client: _FakeClient(release: _release(version: '1.2.2')),
    );

    await service.checkForUpdates();
    expect(service.status, DesktopUpdateStatus.upToDate);
    expect(service.showBanner, isFalse);
  });

  test('downloads, verifies and applies an update, then quits', () async {
    final paths = _tempPaths();
    final bytes = utf8.encode('new installer');
    final client = _FakeClient(
      release: _release(bytes: bytes),
      bytes: bytes,
    );
    final installer = _FakeInstaller('hodler-aio-linux-x64.deb');
    var stopped = 0;
    var quit = 0;
    final service = DesktopUpdateService(
      paths: paths,
      currentVersion: '1.2.2',
      installer: installer,
      client: client,
      stopLocalServices: () async => stopped++,
      quitApp: () => quit++,
    );

    await service.checkForUpdates();
    await service.installUpdate();

    expect(client.downloads, 1);
    expect(installer.applied, 1);
    expect(installer.file?.existsSync(), isTrue);
    expect(await installer.file!.readAsBytes(), bytes);
    expect(stopped, 1);
    expect(quit, 1);
    expect(service.error, isNull);
  });

  test('rejects an update whose checksum does not match', () async {
    final paths = _tempPaths();
    final bytes = utf8.encode('tampered');
    final client = _FakeClient(
      release: _release(bytes: utf8.encode('original')),
      bytes: bytes,
    );
    final installer = _FakeInstaller('hodler-aio-linux-x64.deb');
    var quit = 0;
    final service = DesktopUpdateService(
      paths: paths,
      currentVersion: '1.2.2',
      installer: installer,
      client: client,
      quitApp: () => quit++,
    );

    await service.checkForUpdates();
    await service.installUpdate();

    expect(installer.applied, 0);
    expect(quit, 0);
    expect(service.status, DesktopUpdateStatus.error);
    expect(service.error, contains('checksum'));
  });

  test('reports a missing asset for this platform', () async {
    final paths = _tempPaths();
    final installer = _FakeInstaller('hodler-client-linux-x64.AppImage');
    final service = DesktopUpdateService(
      paths: paths,
      currentVersion: '1.2.2',
      installer: installer,
      client: _FakeClient(release: _release()),
    );

    await service.checkForUpdates();
    await service.installUpdate();

    expect(service.status, DesktopUpdateStatus.error);
    expect(service.error, contains('does not include'));
  });
}
