import '../../domain/wallet_connector_exception.dart';
import 'bitbox_connector_base.dart';

/// Used on platforms without a BitBox02 transport.
class UnsupportedBitBoxConnector implements BitBoxConnector {
  const UnsupportedBitBoxConnector();

  @override
  Future<List<String>> getBitcoinAddress({
    void Function(String code)? onPairingCode,
  }) async {
    throw const WalletConnectorException(WalletConnectorFailure.unsupported);
  }
}

BitBoxConnector createPlatformBitBoxConnector() =>
    const UnsupportedBitBoxConnector();
