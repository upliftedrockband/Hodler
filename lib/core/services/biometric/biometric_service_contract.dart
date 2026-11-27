/// Device-local biometric authentication used to unlock an existing session.
///
/// The biometric prompt is only a local gate: it never talks to the API and it
/// does not replace the auth tokens stored by the backend session.
abstract class BiometricService {
  /// Whether this device/browser can perform a biometric (or platform
  /// authenticator) check.
  Future<bool> isSupported();

  /// Whether the user opted in to biometric unlock on this device.
  Future<bool> isEnabled();

  /// Prompts the user and, on success, turns biometric unlock on.
  ///
  /// Returns false when the device does not support it or the user cancels.
  Future<bool> enable({required String reason});

  /// Turns biometric unlock off and discards any platform credential.
  Future<void> disable();

  /// Prompts the user for biometrics. Returns true when they succeeded.
  Future<bool> authenticate({required String reason});
}
