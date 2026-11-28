/// The server URI of the Hodler instance that serves this app, when the web
/// build is embedded in that instance.
///
/// Mobile builds and standalone web deployments always return `null`, which
/// keeps the server-selection screen available.
String? embeddedServerUriOrNull() => null;
