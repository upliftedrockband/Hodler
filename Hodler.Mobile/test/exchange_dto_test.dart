import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/exchange/domain/crypto_exchange_names.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';

void main() {
  test('ExchangeDto parses the masked API key returned by the API', () {
    final dto = ExchangeDto.fromJson({
      'id': 'f1b1c2d3-0000-0000-0000-000000000001',
      'cryptoExchangeId': 2,
      'name': 'Kraken',
      'connectedSince': '2026-01-01T00:00:00Z',
      'lastSynced': null,
      'maskedApiKey': 'kr........51d',
    });

    expect(dto.cryptoExchangeId, CryptoExchangeId.kraken);
    expect(dto.maskedApiKey, 'kr........51d');
  });

  test('ExchangeDto tolerates a missing masked API key', () {
    final dto = ExchangeDto.fromJson({
      'id': 'f1b1c2d3-0000-0000-0000-000000000001',
      'cryptoExchangeId': 1,
      'name': 'BitPanda',
      'connectedSince': '2026-01-01T00:00:00Z',
      'lastSynced': null,
    });

    expect(dto.maskedApiKey, isNull);
  });
}
