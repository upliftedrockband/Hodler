enum CryptoExchangeNames {
  unknown,
  bitPanda,
  kraken,
}

extension CryptoExchangeNamesExtension on CryptoExchangeNames {
  String get value {
    switch (this) {
      case CryptoExchangeNames.bitPanda:
        return 'BitPanda';
      case CryptoExchangeNames.kraken:
        return 'Kraken';
      case CryptoExchangeNames.unknown:
        throw UnimplementedError();
    }
  }
}
