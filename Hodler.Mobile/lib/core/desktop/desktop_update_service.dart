import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:hodler/core/desktop/desktop_paths.dart';
import 'package:hodler/core/desktop/desktop_release_info.dart';

/// Fetches release metadata and downloads the chosen asset. Behind an
/// interface so updater state and checksum tests stay offline.
abstract class DesktopReleaseClient {
  Future<DesktopReleaseInfo> fetchLatest();

  Future<void> download(
    String url,
    File destination, {
    void Function(int received, int? total)? onProgress,
  });
}

class HttpDesktopReleaseClient implements DesktopReleaseClient {
  HttpDesktopReleaseClient({
    Uri? latestReleaseUri,
    this.userAgent = 'Hodler-Desktop',
  }) : latestReleaseUri =
           latestReleaseUri ??
           Uri.parse(
             'https://api.github.com/repos/upliftedrockband/Hodler/releases/latest',
           );

  final Uri latestReleaseUri;
  final String userAgent;

  @override
  Future<DesktopReleaseInfo> fetchLatest() async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final json = await _getJson(client, latestReleaseUri);
      Map<String, String> checksums = const {};
      if (json['assets'] is List) {
        final sumAsset = (json['assets'] as List).whereType<Map>().where(
          (asset) => asset['name'] == desktopChecksumsAssetName,
        );
        if (sumAsset.isNotEmpty) {
          final url = sumAsset.first['browser_download_url'];
          if (url is String && url.isNotEmpty) {
            try {
              final text = await _getText(client, Uri.parse(url));
              checksums = parseSha256Sums(text);
            } catch (_) {
              // Missing checksums are reported when the user taps Upgrade.
            }
          }
        }
      }
      return parseDesktopRelease(json, checksums: checksums);
    } finally {
      client.close(force: true);
    }
  }

  @override
  Future<void> download(
    String url,
    File destination, {
    void Function(int received, int? total)? onProgress,
  }) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);
    try {
      final request = await client.getUrl(Uri.parse(url));
      request.headers.set(HttpHeaders.userAgentHeader, userAgent);
      request.headers.set(HttpHeaders.acceptHeader, 'application/octet-stream');
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        throw Exception('Download failed with HTTP ${response.statusCode}.');
      }
      final total = response.contentLength > 0 ? response.contentLength : null;
      await destination.parent.create(recursive: true);
      final sink = destination.openWrite();
      var received = 0;
      try {
        await for (final chunk in response) {
          sink.add(chunk);
          received += chunk.length;
          onProgress?.call(received, total);
        }
        await sink.flush();
      } finally {
        await sink.close();
      }
      onProgress?.call(received, total ?? received);
    } finally {
      client.close(force: true);
    }
  }

  Future<Map<String, dynamic>> _getJson(HttpClient client, Uri uri) async {
    final text = await _getText(client, uri);
    final decoded = jsonDecode(text);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Unexpected GitHub release response.');
    }
    return decoded;
  }

  Future<String> _getText(HttpClient client, Uri uri) async {
    final request = await client.getUrl(uri);
    request.headers.set(HttpHeaders.userAgentHeader, userAgent);
    request.headers.set(
      HttpHeaders.acceptHeader,
      'application/vnd.github+json',
    );
    final response = await request.close();
    final body = await response.transform(const Utf8Decoder()).join();
    if (response.statusCode != HttpStatus.ok) {
      throw Exception('Request failed with HTTP ${response.statusCode}.');
    }
    return body;
  }
}

/// Applies the downloaded update on the current OS and returns once the
/// detached helper process has been launched. The service shuts down local
/// services and lets the app exit afterwards; the helper waits for that exit
/// before replacing or installing files.
abstract class DesktopUpdateInstaller {
  String get assetName;

  Future<void> apply({
    required DesktopReleaseInfo release,
    required DesktopReleaseAsset asset,
    required File downloadedFile,
    required String expectedSha256,
  });
}

enum DesktopUpdateStatus {
  idle,
  checking,
  upToDate,
  available,
  downloading,
  installing,
  error,
}

class DesktopUpdateService extends ChangeNotifier {
  DesktopUpdateService({
    required this.paths,
    required this.currentVersion,
    required this.installer,
    required DesktopReleaseClient client,
    Future<void> Function()? stopLocalServices,
    void Function()? quitApp,
  }) : _client = client,
       _stopLocalServices = stopLocalServices,
       _quitApp = quitApp;

  final DesktopPaths paths;
  final String currentVersion;
  final DesktopUpdateInstaller installer;
  final DesktopReleaseClient _client;
  final Future<void> Function()? _stopLocalServices;
  final void Function()? _quitApp;

  DesktopUpdateStatus _status = DesktopUpdateStatus.idle;
  DesktopReleaseInfo? _release;
  String? _error;
  double? _downloadProgress;
  bool _bannerDismissed = false;
  bool _checking = false;

  DesktopUpdateStatus get status => _status;
  DesktopReleaseInfo? get release => _release;
  String? get error => _error;
  double? get downloadProgress => _downloadProgress;
  bool get bannerDismissed => _bannerDismissed;

  bool get showBanner {
    if (_bannerDismissed) return false;
    if (_status == DesktopUpdateStatus.available ||
        _status == DesktopUpdateStatus.downloading ||
        _status == DesktopUpdateStatus.installing) {
      return true;
    }
    return _status == DesktopUpdateStatus.error && _release != null;
  }

  void dismissBanner() {
    _bannerDismissed = true;
    notifyListeners();
  }

  Future<void> checkForUpdates({bool manual = false}) async {
    if (_checking ||
        _status == DesktopUpdateStatus.downloading ||
        _status == DesktopUpdateStatus.installing) {
      return;
    }
    _checking = true;
    _status = DesktopUpdateStatus.checking;
    _error = null;
    notifyListeners();
    try {
      final release = await _client.fetchLatest();
      _release = release;
      if (compareDesktopVersions(release.version, currentVersion) > 0) {
        _status = DesktopUpdateStatus.available;
        _bannerDismissed = false;
      } else {
        _status = DesktopUpdateStatus.upToDate;
      }
    } catch (error) {
      // A background check must not nag an offline user; a manual check shows
      // the reason.
      if (manual) {
        _status = DesktopUpdateStatus.error;
        _error = '$error';
      } else {
        _status = DesktopUpdateStatus.idle;
      }
    } finally {
      _checking = false;
      notifyListeners();
    }
  }

  Future<void> installUpdate() async {
    final release = _release;
    if (release == null ||
        _status == DesktopUpdateStatus.downloading ||
        _status == DesktopUpdateStatus.installing) {
      return;
    }
    final assetName = installer.assetName;
    final asset = release.assets[assetName];
    final expectedSha = release.checksums[assetName];
    if (asset == null) {
      _fail('This release does not include the $assetName package.');
      return;
    }
    if (expectedSha == null || expectedSha.isEmpty) {
      _fail('The release checksum for $assetName is missing.');
      return;
    }

    _status = DesktopUpdateStatus.downloading;
    _error = null;
    _downloadProgress = 0;
    notifyListeners();

    File? destination;
    try {
      await paths.ensureDirectories();
      destination = File(joinPath([paths.updateTempDir, assetName]));
      if (await destination.exists()) {
        await destination.delete();
      }
      await _client.download(
        asset.url,
        destination,
        onProgress: (received, total) {
          if (total != null && total > 0) {
            _downloadProgress = received / total;
            notifyListeners();
          }
        },
      );
      final actual = await sha256File(destination);
      if (actual.toLowerCase() != expectedSha.toLowerCase()) {
        await destination.delete().catchError((_) => destination!);
        _fail('The downloaded update failed checksum verification.');
        return;
      }

      _status = DesktopUpdateStatus.installing;
      notifyListeners();
      await installer.apply(
        release: release,
        asset: asset,
        downloadedFile: destination,
        expectedSha256: expectedSha,
      );
      await _stopLocalServices?.call();
      _quitApp?.call();
    } catch (error) {
      _fail('The update could not be installed: $error');
    }
  }

  void _fail(String message) {
    _status = DesktopUpdateStatus.error;
    _error = message;
    _downloadProgress = null;
    notifyListeners();
  }

  static Future<String> sha256File(File file) async {
    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }
}
