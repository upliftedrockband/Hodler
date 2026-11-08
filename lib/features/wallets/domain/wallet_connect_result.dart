/// Result of a successful WalletConnect pairing.
///
/// Only public address data is kept; private keys never leave the wallet.
class WalletConnectResult {
  const WalletConnectResult({
    required this.addresses,
    required this.walletName,
  });

  /// Every address the wallet returned for the account, including change
  /// addresses. Backends that index all of them produce a complete history.
  final List<String> addresses;

  /// Name advertised by the wallet app, e.g. `Xverse`.
  final String walletName;
}
