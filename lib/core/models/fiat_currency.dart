enum FiatCurrency {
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
    }
  }

  static FiatCurrency fromValue(String value) {
    switch (value) {
      case 'EUR':
        return FiatCurrency.euro;
      case 'USD':
        return FiatCurrency.usDollar;
      case 'CHF':
        return FiatCurrency.swissFranc;
      case 'GBP':
        return FiatCurrency.britishPound;
      case 'TRY':
        return FiatCurrency.turkishLira;
      case 'PLN':
        return FiatCurrency.polishZloty;
      case 'HUF':
        return FiatCurrency.hungarianForint;
      case 'CZK':
        return FiatCurrency.czechKoruna;
      case 'SEK':
        return FiatCurrency.swedishKrona;
      case 'DKK':
        return FiatCurrency.danishKrone;
      default:
        throw ArgumentError('Unknown FiatCurrency value: $value');
    }
  }
}
