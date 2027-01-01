/// Stable keys for transaction save failures. The UI maps them to localized
/// text with `localizedTransactionError`, so the bloc never has to guess which
/// language the user reads.
class TransactionErrorKeys {
  const TransactionErrorKeys._();

  /// The request was sent but the server never confirmed before the client's
  /// timeout. The transaction may or may not have been created server-side.
  static const timedOut = 'transactionSaveTimedOut';

  /// The request could not be delivered, or the server rejected it.
  static const failed = 'transactionSaveFailed';

  /// The CSV export could not be generated or downloaded.
  static const exportFailed = 'transactionsExportFailed';
}
