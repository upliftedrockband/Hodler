import 'package:flutter/widgets.dart';
import 'package:hodler/features/auth/domain/auth_error_keys.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Converts a stable authentication error key into localized text.
String localizedAuthError(BuildContext context, String errorKey) {
  final l10n = AppLocalizations.of(context)!;
  switch (errorKey) {
    case AuthErrorKeys.invalidCredentials:
      return l10n.authInvalidCredentials;
    case AuthErrorKeys.loginFailed:
      return l10n.authLoginFailed;
    case AuthErrorKeys.registrationFailed:
      return l10n.authRegistrationFailed;
    case AuthErrorKeys.twoFactorStartFailed:
      return l10n.authTwoFactorStartFailed;
    case AuthErrorKeys.timeout:
      return l10n.authRequestTimeout;
    case AuthErrorKeys.connection:
      return l10n.authServerUnreachable;
    case AuthErrorKeys.serverUnavailable:
      return l10n.authServerUnavailable;
    case AuthErrorKeys.notFound:
      return l10n.authResourceNotFound;
    case AuthErrorKeys.cancelled:
      return l10n.authRequestCancelled;
    case AuthErrorKeys.tooManyAttempts:
      return l10n.authTooManyAttempts;
    case AuthErrorKeys.passwordChangeStartFailed:
      return l10n.authPasswordChangeStartFailed;
    case AuthErrorKeys.passwordChangeExpired:
      return l10n.authPasswordChangeExpired;
    case AuthErrorKeys.passwordChangeFailed:
      return l10n.authPasswordChangeFailed;
    default:
      return l10n.authUnexpectedError;
  }
}
