/// Device-local biometric authentication used to unlock an existing session.
///
/// The biometric prompt is only a local gate: it never talks to the API and it
/// does not replace the auth tokens stored by the backend session.
///
/// An enrollment is always owned by a single account. Only the account that
/// turned biometrics on can have its restored session gated by it.
abstract class BiometricService {
  /// Whether this device can perform a biometric check.
  Future<bool> isSupported();

  /// The account key that owns the current enrollment, or null when biometrics
  /// are disabled.
  Future<String?> boundAccountKey();

  /// Whether biometric unlock is enabled for [accountKey].
  Future<bool> isEnabledFor(String accountKey);

  /// Prompts the user and, on success, binds biometric unlock to [accountKey].
  ///
  /// Returns false when the device does not support it or the user cancels.
  /// Replaces any previous enrollment owned by another account.
  Future<bool> enable({required String accountKey, required String reason});

  /// Turns biometric unlock off and forgets the account binding.
  Future<void> disable();

  /// Prompts the user for biometrics. Returns true when they succeeded.
  Future<bool> authenticate({required String reason});
}
