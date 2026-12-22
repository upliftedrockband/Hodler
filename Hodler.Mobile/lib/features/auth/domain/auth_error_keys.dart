/// Stable keys for authentication failures. The UI maps them to localized
/// text with `localizedAuthError`.
class AuthErrorKeys {
  const AuthErrorKeys._();

  static const invalidCredentials = 'authInvalidCredentials';
  static const loginFailed = 'authLoginFailed';
  static const registrationFailed = 'authRegistrationFailed';
  static const twoFactorStartFailed = 'authTwoFactorStartFailed';
  static const unexpected = 'authUnexpectedError';
  static const timeout = 'authRequestTimeout';
  static const connection = 'authServerUnreachable';
  static const serverUnavailable = 'authServerUnavailable';
  static const notFound = 'authResourceNotFound';
  static const cancelled = 'authRequestCancelled';
  static const tooManyAttempts = 'authTooManyAttempts';

  /// The temporary-password sign-in did not return a password change token.
  static const passwordChangeStartFailed = 'authPasswordChangeStartFailed';

  /// The password change token expired before the new password was sent.
  static const passwordChangeExpired = 'authPasswordChangeExpired';

  /// Saving the new password failed for a reason the server did not explain.
  static const passwordChangeFailed = 'authPasswordChangeFailed';
}
