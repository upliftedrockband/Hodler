/// The server URI of the Hodler instance that serves this app, when it is known
/// up front.
///
/// Mobile builds always return `null`, which keeps the server-selection screen
/// available. Desktop All-in-One builds set the runtime URI of the local API
/// before the app starts; web builds resolve the `HODLER_API_URL` dart-define
/// or the `hodler-embedded` meta tag in `embedded_server_web.dart`.
String? _runtimeEmbeddedServerUri;

/// Binds the app to a runtime-known server (the desktop All-in-One local API).
void setRuntimeEmbeddedServerUri(String? uri) {
  if (uri == null || uri.trim().isEmpty) {
    _runtimeEmbeddedServerUri = null;
    return;
  }
  final trimmed = uri.trim();
  _runtimeEmbeddedServerUri = trimmed.endsWith('/')
      ? trimmed.substring(0, trimmed.length - 1)
      : trimmed;
}

String? embeddedServerUriOrNull() => _runtimeEmbeddedServerUri;
