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

  String get symbol {
    switch (this) {
      case FiatCurrency.euro:
        return '€';
      case FiatCurrency.usDollar:
        return '\$';
      case FiatCurrency.swissFranc:
        return 'CHF';
      case FiatCurrency.britishPound:
        return '£';
      case FiatCurrency.turkishLira:
        return '₺';
      case FiatCurrency.polishZloty:
        return 'zł';
      case FiatCurrency.hungarianForint:
        return 'Ft';
      case FiatCurrency.czechKoruna:
        return 'Kč';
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
