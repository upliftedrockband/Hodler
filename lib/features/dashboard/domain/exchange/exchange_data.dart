class ExchangeData {
  static const exchanges = {
    1: ExchangeInfo(
      id: 1,
      name: 'BitPanda',
      logoPath: 'assets/images/exchanges/bitpanda.png',
      requiresSecret: true,
    ),
    2: ExchangeInfo(
      id: 2,
      name: 'Kraken',
      logoPath: 'assets/images/exchanges/kraken.png',
      requiresSecret: true,
    ),
  };

  static ExchangeInfo? getExchangeById(int id) => exchanges[id];

  static List<ExchangeInfo> getAllExchanges() => exchanges.values.toList();
}

class ExchangeInfo {
  final int id;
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
