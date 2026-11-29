import 'package:package_info_plus/package_info_plus.dart';

/// Reads the running build's version for display in settings.
///
/// The value comes from the platform bundle, so it follows the version and
/// build number the release pipeline injects with `--build-name` and
/// `--build-number` instead of the `pubspec.yaml` baseline.
class AppVersion {
  AppVersion._();

  /// Returns e.g. `1.0.0 (42)`, or `1.0.0` when no build number is set.
  /// Returns null when the platform cannot report a version.
  static Future<String?> load() async {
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
}
