import 'package:web/web.dart' as web;

/// `?app=1` is the app entry used by the PWA manifest: an installed Hodler
/// should open the setup flow, not the public landing page.
bool shouldOpenAppFromUrl() => Uri.base.queryParameters['app'] == '1';

/// Keeps a reload on the setup flow after the visitor chose to open the app.
void markAppEntryInUrl() {
  web.window.history.replaceState(null, '', '?app=1');
}

/// Returns the address bar to the public landing page.
void markLandingEntryInUrl() {
  web.window.history.replaceState(null, '', './');
}
