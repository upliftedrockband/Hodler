/// Device-local biometric authentication used to unlock an existing session.
///
/// The biometric prompt is only a local gate: it never talks to the API and it
/// does not replace the auth tokens stored by the backend session.
///
/// Enrollments are per account. Each account has its own independent on/off
/// setting on the device, and removing one account never affects another.
abstract class BiometricService {
  /// False on web. Used to hide the setting entirely, not merely disable it.
  bool get isAvailableOnPlatform;

  /// Whether this device can perform a biometric check.
  Future<bool> isSupported();

  /// All account keys with biometric unlock enabled on this device.
  Future<Set<String>> enrolledAccountKeys();

  /// Whether biometric unlock is enabled for [accountKey].
  Future<bool> isEnabledFor(String accountKey);

  /// Prompts the user and, on success, enrolls [accountKey].
  Future<BiometricEnableOutcome> enable({
    required String accountKey,
    required String reason,
  });

  /// Removes [accountKey] only. Returns true when it was enrolled.
  Future<bool> disable(String accountKey);

  /// Prompts the user for biometrics. Returns true when they succeeded.
  Future<bool> authenticate({required String reason});
}

enum BiometricEnableOutcome { enabled, unsupported, cancelled, failed }
