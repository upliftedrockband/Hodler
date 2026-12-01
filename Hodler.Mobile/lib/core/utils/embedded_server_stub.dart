/// The server URI of the Hodler instance that serves this app, when it is known
/// up front.
///
/// Mobile builds always return `null`, which keeps the server-selection screen
/// available. Web builds resolve the `HODLER_API_URL` dart-define or the
/// `hodler-embedded` meta tag instead.
String? embeddedServerUriOrNull() => null;
