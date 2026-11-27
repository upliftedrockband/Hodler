import 'package:jwt_decoder/jwt_decoder.dart';

/// A normalized identity used to bind local biometric enrolment to an account.
///
/// The access token is preferred because its subject claim is stable even if
/// the login email changes. When the backend does not expose a user identifier,
/// the normalized email (the login identifier) is used instead.
String? accountKeyFromAccessToken(String? token) {
  if (token == null || token.isEmpty) {
    return null;
  }
  try {
    final claims = JwtDecoder.decode(token);
    for (final claim in const [
      'sub',
      'nameid',
      'nameidentifier',
      'oid',
      'email',
    ]) {
      final value = claims[claim];
      if (value is String && value.trim().isNotEmpty) {
        return value.trim().toLowerCase();
      }
    }
  } catch (_) {
    // Malformed or non-JWT tokens fall back to the email.
  }
  return null;
}

/// Normalizes the login email into the same shape as [accountKeyFromAccessToken].
String? accountKeyFromEmail(String? email) {
  final normalized = email?.trim().toLowerCase();
  if (normalized == null || normalized.isEmpty) {
    return null;
  }
  return normalized;
}

/// Whether a restored session belongs to the account that owns the local
/// biometric enrolment.
///
/// Interactive logins are never gated, and an enrolment with no matching owner
/// is never applied to another account.
bool biometricEnrollmentMatches({
  required String? boundAccountKey,
  required String? sessionAccountKey,
  required bool restored,
}) {
  if (!restored) {
    return false;
  }
  if (boundAccountKey == null || boundAccountKey.isEmpty) {
    return false;
  }
  if (sessionAccountKey == null || sessionAccountKey.isEmpty) {
    return false;
  }
  return boundAccountKey == sessionAccountKey;
}
