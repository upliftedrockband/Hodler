/// Why a wallet connector could not produce a public Bitcoin address.
enum WalletConnectorFailure {
  /// Direct integration for this wallet does not exist yet.
  unsupported,
  noDevice,

  /// The browser refused to expose the device to the page. Chromium hides HID
  /// devices that advertise a security-key (FIDO) collection, which is what
  /// the BitBox02 does, so web builds cannot reach it over WebHID.
  blockedByBrowser,
  permissionDenied,
  pairingRejected,
  noAddress,
  unavailable,
}

class WalletConnectorException implements Exception {
  const WalletConnectorException(this.failure, [this.cause]);

  final WalletConnectorFailure failure;
  final Object? cause;

  @override
  String toString() {
    final suffix = cause == null ? '' : ': $cause';
    return 'WalletConnectorException($failure$suffix)';
  }
}
