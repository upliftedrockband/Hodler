import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/wallets/data/bitbox/bitbox_connector_base.dart';
import 'package:hodler/features/wallets/data/wallet_connector.dart';
import 'package:hodler/features/wallets/domain/wallet_connector_exception.dart';
import 'package:hodler/features/wallets/domain/wallet_type.dart';

class _FakeBitBoxConnector implements BitBoxConnector {
  _FakeBitBoxConnector(this.addresses);

  final List<String> addresses;

  @override
  Future<List<String>> getBitcoinAddress({
    void Function(String code)? onPairingCode,
  }) async => addresses;
}

void main() {
  test(
    'routes BitBox to the platform connector and normalizes addresses',
    () async {
      final connector = DefaultWalletConnector(
        bitbox: _FakeBitBoxConnector([
          ' bc1qfirst ',
          'bc1qfirst',
          'bc1qchange',
          '',
        ]),
      );

      expect(await connector.getBitcoinAddress(WalletType.bitbox), [
        'bc1qfirst',
        'bc1qchange',
      ]);
    },
  );

  test('manual entry has no remote call', () async {
    final connector = DefaultWalletConnector(
      bitbox: _FakeBitBoxConnector(const []),
    );

    expect(await connector.getBitcoinAddress(WalletType.manual), isEmpty);
  });

  test('wallets without a direct integration report unsupported', () async {
    final connector = DefaultWalletConnector(
      bitbox: _FakeBitBoxConnector(const []),
    );

    for (final type in [
      WalletType.ledger,
      WalletType.trezor,
      WalletType.cake,
      WalletType.trust,
    ]) {
      await expectLater(
        connector.getBitcoinAddress(type),
        throwsA(
          isA<WalletConnectorException>().having(
            (error) => error.failure,
            'failure',
            WalletConnectorFailure.unsupported,
          ),
        ),
      );
    }
  });

  test('an empty BitBox result reports noAddress', () async {
    final connector = DefaultWalletConnector(
      bitbox: _FakeBitBoxConnector(const []),
    );

    await expectLater(
      connector.getBitcoinAddress(WalletType.bitbox),
      throwsA(
        isA<WalletConnectorException>().having(
          (error) => error.failure,
          'failure',
          WalletConnectorFailure.noAddress,
        ),
      ),
    );
  });

  test('web offers manual entry only', () {
    expect(WalletType.selectableOn(isWeb: true), [WalletType.manual]);
    expect(WalletType.selectableOn(isWeb: false), [
      WalletType.bitbox,
      WalletType.manual,
    ]);
  });
}
