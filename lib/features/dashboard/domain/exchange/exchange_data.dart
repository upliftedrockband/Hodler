import 'package:identity_demo/features/dashboard/domain/exchange/crypto_exchange_names.dart';

class ExchangeData {
  static const exchanges = {
    1: ExchangeInfo(
      id: CryptoExchangeId.bitPanda,
      name: 'BitPanda',
      logoPath: 'assets/images/exchanges/bitpanda.png',
      requiresSecret: false,
    ),
    2: ExchangeInfo(
      id: CryptoExchangeId.kraken,
      name: 'Kraken',
      logoPath: 'assets/images/exchanges/kraken.png',
      requiresSecret: true,
    ),
  };

  static ExchangeInfo? getExchangeById(CryptoExchangeId id) =>
      exchanges[id.index];

  static List<ExchangeInfo> getAllExchanges() => exchanges.values.toList();
}

class ExchangeInfo {
  final CryptoExchangeId id;
  final String name;
  final String logoPath;
  final bool requiresSecret;

  const ExchangeInfo({
    required this.id,
    required this.name,
    required this.logoPath,
    required this.requiresSecret,
  });
}
