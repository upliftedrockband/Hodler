import 'package:hodler/l10n/app_localizations.dart';

/// Human-readable explanation for a failed wallet sync. The backend stores a
/// non-sensitive code; the UI turns it into an actionable message.
String walletSyncFailureMessage(
  AppLocalizations l10n,
  String? failureCode,
) {
  return switch (failureCode) {
    'invalid_address' => l10n.syncFailedInvalidAddress,
    'history_mismatch' => l10n.syncFailedHistoryMismatch,
    'provider_error' => l10n.syncFailedProvider,
    _ => l10n.syncFailedGeneric,
  };
}
