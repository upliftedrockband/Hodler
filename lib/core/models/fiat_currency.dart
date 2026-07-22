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
  String get displayText => '$shortName − $longName';

  String get shortName {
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

  String get code => shortName;

  String get symbol {
    switch (this) {
      case FiatCurrency.euro:
        return '€';
      case FiatCurrency.usDollar:
        return '\$';
      case FiatCurrency.swissFranc:
        return '₣';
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

  String get longName {
    switch (this) {
      case FiatCurrency.euro:
        return 'Euro';
      case FiatCurrency.usDollar:
        return 'US Dollar';
      case FiatCurrency.swissFranc:
        return 'Swiss Franc';
      case FiatCurrency.britishPound:
        return 'British Pound';
      case FiatCurrency.turkishLira:
        return 'Turkish Lira';
      case FiatCurrency.polishZloty:
        return 'Polish Zloty';
      case FiatCurrency.hungarianForint:
        return 'Hungarian Forint';
      case FiatCurrency.czechKoruna:
        return 'Czech Koruna';
      case FiatCurrency.swedishKrona:
        return 'Swedish Krona';
      case FiatCurrency.danishKrone:
        return 'Danish Krone';
      case FiatCurrency.none:
        throw UnimplementedError();
    }
  }

  String get flag {
    switch (this) {
      case FiatCurrency.euro:
        return 'DE';
      case FiatCurrency.usDollar:
        return 'US';
      case FiatCurrency.swissFranc:
        return 'CH';
      case FiatCurrency.britishPound:
        return 'GB';
      case FiatCurrency.turkishLira:
        return 'TR';
      case FiatCurrency.polishZloty:
        return 'PL';
      case FiatCurrency.hungarianForint:
        return 'HU';
      case FiatCurrency.czechKoruna:
        return 'CZ';
      case FiatCurrency.swedishKrona:
        return 'SE';
      case FiatCurrency.danishKrone:
        return 'DK';
      case FiatCurrency.none:
        throw UnimplementedError();
    }
  }

  static FiatCurrency fromValue(int? value) {
    return FiatCurrency.values.firstWhere(
      (element) => element.index == value,
      orElse: () => FiatCurrency.usDollar,
    );
  }
}
