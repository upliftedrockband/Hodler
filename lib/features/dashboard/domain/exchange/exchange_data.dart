class ExchangeData {
  static final exchanges = {
    'Binance': ExchangeInfo(
      name: 'Binance',
      logoPath: 'assets/exchange/binance.png',
    ),
    'Coinbase Pro': ExchangeInfo(
      name: 'Coinbase Pro',
      logoPath: 'assets/exchange/coinbase.png',
    ),
    'Kraken': ExchangeInfo(
      name: 'Kraken',
      logoPath: 'assets/exchange/kraken.png',
    ),
  };
}

class ExchangeInfo {
  final String name;
  final String logoPath;

  ExchangeInfo({required this.name, required this.logoPath});
}
