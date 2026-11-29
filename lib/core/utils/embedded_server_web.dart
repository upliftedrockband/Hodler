import 'package:web/web.dart' as web;

/// The Hodler API marks the `index.html` it serves with this meta tag. The
/// standalone `hodler-app` image does not, so it still asks for a server.
const String _embeddedMetaName = 'hodler-embedded';

/// Returns the origin of the Hodler instance that served this web app.
///
/// The API image copies the Flutter build into `wwwroot` and adds the
/// [embeddedMetaName] meta tag to `index.html`; in that case the app already
/// runs on the server it should talk to, so the server-selection screen would
/// be redundant. A standalone `hodler-app` deployment on a different host has
/// no such tag and keeps asking for the API URL.
String? embeddedServerUriOrNull() {
  final marker = web.document.querySelector('meta[name="$_embeddedMetaName"]');
  if (marker?.getAttribute('content') != 'true') {
    return null;
  }

  final origin = web.window.location.origin;
  return origin.isEmpty ? null : origin;
}
