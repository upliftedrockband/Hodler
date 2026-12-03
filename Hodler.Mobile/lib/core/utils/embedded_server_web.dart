import 'package:web/web.dart' as web;

/// Optional compile-time API URL, passed with
/// `--dart-define=HODLER_API_URL=...`.
///
/// The Aspire AppHost sets this when it launches the Flutter web dev server, and
/// it can also bake an API URL into a standalone web build. When it is empty the
/// app falls back to the `hodler-embedded` meta tag (or asks for a server).
const String _apiUrlOverride = String.fromEnvironment('HODLER_API_URL');

/// The Hodler API marks the `index.html` it serves with this meta tag.
const String _embeddedMetaName = 'hodler-embedded';

/// Returns the API origin this web app should talk to, when it is known.
///
/// A `HODLER_API_URL` dart-define wins. Otherwise the API image copies the
/// Flutter build into `wwwroot` and adds the [_embeddedMetaName] meta tag to
/// `index.html`; in that case the app already runs on the server it should talk
/// to, so the server-selection screen would be redundant. Standalone web
/// deployments have neither and keep asking for the API URL.
String? embeddedServerUriOrNull() {
  if (_apiUrlOverride.isNotEmpty) {
    return _apiUrlOverride.endsWith('/')
        ? _apiUrlOverride.substring(0, _apiUrlOverride.length - 1)
        : _apiUrlOverride;
  }

  final marker = web.document.querySelector('meta[name="$_embeddedMetaName"]');
  if (marker?.getAttribute('content') != 'true') {
    return null;
  }

  final origin = web.window.location.origin;
  return origin.isEmpty ? null : origin;
}
