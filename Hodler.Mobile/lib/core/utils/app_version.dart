import 'package:dio/dio.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// Reads the version shown in settings.
///
/// On the web UI the number comes from the Hodler API the app is talking to:
/// the self-hosted image ships the client and the API together, so the
/// instance's version is the one the user is actually running. A browser
/// bundle's own `version.json` only carries the `pubspec.yaml` baseline and
/// would drift from the deployed API. Android keeps the installed build's
/// version, because the APK and the API can be updated independently there.
class AppVersion {
  AppVersion._();

  /// The endpoint that reports the version of the running Hodler instance.
  static const String apiVersionPath = '/api/version';

  /// Returns e.g. `1.0.0 (42)`, or `1.0.0` when no build number is set.
  ///
  /// Pass [apiClient] to prefer the version of the instance it points at; the
  /// build's own version is used when that instance cannot report one. Returns
  /// null when no version can be found at all.
  static Future<String?> load({Dio? apiClient}) async {
    if (apiClient != null) {
      final apiVersion = await _fromApi(apiClient);
      if (apiVersion != null) return apiVersion;
    }

    try {
      return format(await PackageInfo.fromPlatform());
    } catch (_) {
      // A missing `version.json` on web or an unsupported platform should
      // leave the row quiet, not break the settings page.
      return null;
    }
  }

  static String? format(PackageInfo info) {
    final version = info.version.trim();
    if (version.isEmpty) return null;

    final buildNumber = info.buildNumber.trim();
    if (buildNumber.isEmpty || buildNumber == '0') return version;

    return '$version ($buildNumber)';
  }

  /// Reads `{ "version": "1.2.3" }` from the API.
  ///
  /// An instance that predates the endpoint, a network failure or a malformed
  /// body all return null: the footer is metadata, never an error state. The
  /// lookup is capped at a few seconds so an unreachable instance cannot leave
  /// the caption blank for the whole connect timeout.
  static Future<String?> _fromApi(Dio dio) async {
    try {
      final response = await dio
          .get(apiVersionPath)
          .timeout(const Duration(seconds: 4));
      final data = response.data;
      if (data is! Map) return null;

      final version = data['version'];
      if (version is! String) return null;

      final trimmed = version.trim();
      return trimmed.isEmpty ? null : trimmed;
    } catch (_) {
      return null;
    }
  }
}
