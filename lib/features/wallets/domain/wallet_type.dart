/// Wallets that Hodler can read public Bitcoin addresses from.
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

  /// Wallet types offered in the connect sheet on the current platform.
  ///
  /// The BitBox02 needs WebHID, which Chromium withholds from security-key
  /// (FIDO) devices such as this one, so it is only offered outside the
  /// browser. Web users enter their address manually.
  static List<WalletType> selectableOn({required bool isWeb}) => isWeb
      ? selectable
            .where((type) => type != WalletType.bitbox)
            .toList(growable: false)
      : selectable;

  /// Hardware wallets talk to the device directly or through a bridge.
  bool get isHardware =>
      this == WalletType.bitbox ||
      this == WalletType.ledger ||
      this == WalletType.trezor;

  /// Hot wallets are mobile apps; without a direct integration they require
  /// the address to be copied into the manual field.
  bool get isHot => this == WalletType.cake || this == WalletType.trust;
}
