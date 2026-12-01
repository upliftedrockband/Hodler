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
  norwegianKrone,
  romanianLeu,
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
      case FiatCurrency.norwegianKrone:
        return 'NOK';
      case FiatCurrency.romanianLeu:
        return 'RON';
      case FiatCurrency.none:
        return '';
    }
  }

  String get code => shortName;

  /// The number the API uses for this currency.
  ///
  /// This is deliberately not [index]: the backend keeps stable ids, so after
  /// inserting NOK and RON the Swedish krona is still 15 and the Danish krone
  /// 17. Serialising the Dart order instead would send the wrong currency.
  int get value {
    switch (this) {
      case FiatCurrency.none:
        return 0;
      case FiatCurrency.euro:
        return 1;
      case FiatCurrency.usDollar:
        return 2;
      case FiatCurrency.swissFranc:
        return 3;
      case FiatCurrency.britishPound:
        return 4;
      case FiatCurrency.turkishLira:
        return 5;
      case FiatCurrency.polishZloty:
        return 6;
      case FiatCurrency.hungarianForint:
        return 7;
      case FiatCurrency.czechKoruna:
        return 8;
      case FiatCurrency.norwegianKrone:
        return 9;
      case FiatCurrency.romanianLeu:
        return 10;
      case FiatCurrency.swedishKrona:
        return 15;
      case FiatCurrency.danishKrone:
        return 17;
    }
  }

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
        return 'kr';
      case FiatCurrency.danishKrone:
        return 'kr';
      case FiatCurrency.norwegianKrone:
        return 'kr';
      case FiatCurrency.romanianLeu:
        return 'lei';
      case FiatCurrency.none:
        return '';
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
      case FiatCurrency.norwegianKrone:
        return 'Norwegian Krone';
      case FiatCurrency.romanianLeu:
        return 'Romanian Leu';
      case FiatCurrency.none:
        return '';
    }
  }

  String get flag {
    switch (this) {
      case FiatCurrency.euro:
        return 'EU';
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
      case FiatCurrency.norwegianKrone:
        return 'NO';
      case FiatCurrency.romanianLeu:
        return 'RO';
      case FiatCurrency.none:
        return '';
    }
  }

  static FiatCurrency fromValue(int? value) {
    return FiatCurrency.values.firstWhere(
      (currency) => currency.value == value,
      orElse: () => FiatCurrency.usDollar,
    );
  }

  static FiatCurrency fromCode(String? code) {
    return FiatCurrency.values.firstWhere(
      (currency) => currency.code == code,
      orElse: () => FiatCurrency.usDollar,
    );
  }
}
