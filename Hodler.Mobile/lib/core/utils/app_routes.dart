/// Named routes used by the web build.
///
/// Most navigation stays imperative (`Navigator.push`). These routes exist
/// because they are also browser addresses: the app lives at `/`, the public
/// landing page at `/home`, and the explicit-app entry at `/?app=1` (the PWA
/// start URL).
abstract final class AppRoutes {
  static const root = '/';
  static const landing = '/home';
  static const entry = '/?app=1';

  /// True for `/home`, `/home/` and the same path below a deployment prefix.
  static bool matchesLandingPath(String path) {
    var normalized = path;
    while (normalized.length > 1 && normalized.endsWith('/')) {
      normalized = normalized.substring(0, normalized.length - 1);
    }
    return normalized == landing || normalized.endsWith(landing);
  }
}
