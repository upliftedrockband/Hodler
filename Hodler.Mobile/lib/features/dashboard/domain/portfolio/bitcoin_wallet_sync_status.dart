enum BitcoinWalletSyncStatus {
  syncing(0, 'Syncing'),
  synced(1, 'Synced'),
  failed(2, 'Failed'),
  ;

  final int value;
  final String label;
  const BitcoinWalletSyncStatus(this.value, this.label);

  factory BitcoinWalletSyncStatus.fromJson(dynamic value) {
    if (value is int) {
      return values.firstWhere(
        (status) => status.value == value,
        orElse: () => BitcoinWalletSyncStatus.syncing,
      );
    }
    if (value is String) {
      final normalized = value.toLowerCase();
      return values.firstWhere(
        (status) =>
            status.name.toLowerCase() == normalized ||
            status.label.toLowerCase() == normalized,
        orElse: () => BitcoinWalletSyncStatus.syncing,
      );
    }
    return BitcoinWalletSyncStatus.syncing;
  }
}
