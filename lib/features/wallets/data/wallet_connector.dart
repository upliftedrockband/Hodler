import '../domain/wallet_connector_exception.dart';
import '../domain/wallet_type.dart';
import 'bitbox/bitbox_connector.dart';

/// Reads public Bitcoin addresses from a supported wallet.
///
/// Implementations never sign transactions and never see private keys.
abstract class WalletConnector {
  /// Returns the public addresses exposed by [type].
  ///
  /// [onPairingCode] is invoked when a hardware wallet shows a pairing code,
  /// so the UI can display it for comparison before the user confirms on the
  /// device.
  Future<List<String>> getBitcoinAddress(
    WalletType type, {
    void Function(String code)? onPairingCode,
  });
}

class DefaultWalletConnector implements WalletConnector {
  DefaultWalletConnector({BitBoxConnector? bitbox})
    : _bitbox = bitbox ?? createBitBoxConnector();

  final BitBoxConnector _bitbox;

  @override
  Future<List<String>> getBitcoinAddress(
    WalletType type, {
    void Function(String code)? onPairingCode,
  }) async {
    switch (type) {
      case WalletType.manual:
        // Manual entry is handled by the form; there is no remote call.
        return const <String>[];
      case WalletType.bitbox:
        return _normalize(
          await _bitbox.getBitcoinAddress(onPairingCode: onPairingCode),
        );
      case WalletType.ledger:
      case WalletType.trezor:
      case WalletType.cake:
      case WalletType.trust:
        // The form falls back to manual entry so the user is never blocked.
        throw WalletConnectorException(
          WalletConnectorFailure.unsupported,
          type,
        );
    }
  }

  static List<String> _normalize(List<String> addresses) {
    final result = <String>[];
    final seen = <String>{};
    for (final raw in addresses) {
      final address = raw.trim();
      if (address.isNotEmpty && seen.add(address)) result.add(address);
    }
    if (result.isEmpty) {
      throw const WalletConnectorException(WalletConnectorFailure.noAddress);
    }
    return List.unmodifiable(result);
  }
}
