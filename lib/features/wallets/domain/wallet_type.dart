/// Wallets that Hodler can track.
///
/// Every hardware wallet is imported through its watch-only descriptor or
/// extended public key, so they all work the same on web and mobile without a
/// device transport: the brand only decides which instructions to show.
enum WalletType {
  bitbox,
  coldcard,
  ledger,
  trezor,
  keystone,
  liana,
  cake,
  trust,
  manual;

  /// Wallet types offered in the connect sheet. The remaining values are kept
  /// for future integrations; selecting them is not possible today.
  static const List<WalletType> selectable = [
    bitbox,
    coldcard,
    ledger,
    trezor,
    keystone,
    liana,
    manual,
  ];

  /// Whether connecting this wallet means pasting a descriptor or an xpub
  /// rather than a single receive address.
  bool get importsDescriptor => this != manual;
}
