import 'package:hodler/l10n/app_localizations.dart';

import 'transaction_error_keys.dart';

/// Resolves the stable failure keys emitted by `TransactionService` into text
/// for the current locale. Unknown messages (for example validation details
/// returned by the API) pass through unchanged.
String localizedTransactionError(AppLocalizations l10n, String message) {
  switch (message) {
    case TransactionErrorKeys.timedOut:
      return l10n.transactionSaveTimedOut;
    case TransactionErrorKeys.failed:
      return l10n.transactionSaveFailed;
    case TransactionErrorKeys.exportFailed:
      return l10n.transactionsExportError;
    default:
      return message;
  }
}
