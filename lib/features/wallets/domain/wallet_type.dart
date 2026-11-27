/// Wallets that Hodler can track.
///
/// BitBox is imported through its watch-only descriptor or extended public key,
/// so it works the same on web and mobile without a device transport.
enum WalletType {
  bitbox,
  ledger,
  trezor,
  cake,
  trust,
  manual;

  /// Wallet types offered in the connect sheet. The remaining values are kept
  /// for future integrations; selecting them is not possible today.
  static const List<WalletType> selectable = [bitbox, manual];
}
