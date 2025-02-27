enum FiatCurrency {
  none,
  euro,
  usDollar,
  swissFranc,
  britishPound,
  turkishLira,
  polishZloty,
  hungarianForint,
  czechKoruna,
  swedishKrona,
  danishKrone,
}

extension FiatCurrencyExtension on FiatCurrency {
  String get value {
    switch (this) {
      case FiatCurrency.euro:
        return 'EUR';
      case FiatCurrency.usDollar:
        return 'USD';
      case FiatCurrency.swissFranc:
        return 'CHF';
      case FiatCurrency.britishPound:
        return 'GBP';
      case FiatCurrency.turkishLira:
        return 'TRY';
      case FiatCurrency.polishZloty:
        return 'PLN';
      case FiatCurrency.hungarianForint:
        return 'HUF';
      case FiatCurrency.czechKoruna:
        return 'CZK';
      case FiatCurrency.swedishKrona:
        return 'SEK';
      case FiatCurrency.danishKrone:
        return 'DKK';
      case FiatCurrency.none:
        throw UnimplementedError();
    }
  }

  static FiatCurrency fromValue(int value) {
    return FiatCurrency.values.firstWhere((element) => element.index == value);
  }
}
