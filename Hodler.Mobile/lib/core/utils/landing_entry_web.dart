import 'package:hodler/core/utils/app_routes.dart';
import 'package:web/web.dart' as web;

/// `?app=1` is the app entry used by the PWA manifest: an installed Hodler
/// should open the setup flow, not the public landing page.
bool shouldOpenAppFromUrl() => Uri.base.queryParameters['app'] == '1';

/// True when the address bar points at the public landing route (`/home`,
/// also under a sub-path deployment).
bool isLandingRoute() => AppRoutes.matchesLandingPath(Uri.base.path);

/// Keeps a reload on the setup flow after the visitor chose to open the app.
void markAppEntryInUrl() {
  web.window.history.replaceState(null, '', './?app=1');
}

/// Points the address bar at the public landing route.
void markLandingEntryInUrl() {
  web.window.history.replaceState(null, '', './home');
}
