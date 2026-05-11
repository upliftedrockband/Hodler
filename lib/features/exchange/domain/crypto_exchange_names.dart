enum CryptoExchangeId {
  unknown,
  bitPanda,
  kraken,
}

extension CryptoExchangeNamesExtension on CryptoExchangeId {
  String get value {
    switch (this) {
      case CryptoExchangeId.bitPanda:
        return 'BitPanda';
      case CryptoExchangeId.kraken:
        return 'Kraken';
      case CryptoExchangeId.unknown:
        return 'Unknown';
    }
  }
}
