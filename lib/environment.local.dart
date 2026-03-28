/// Compile-time build configuration for local development.
///
/// Runtime server selection is handled via [ServerStorageService] –
/// the server URI is entered by the user and persisted in secure storage.
class Environment {
  // No compile-time server URL constants here; the server is self-hostable
  // and configured by the user at runtime.
}
