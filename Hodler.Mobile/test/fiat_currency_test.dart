import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/features/settings/domain/change_display_currency_request.dart';

void main() {
  test('NOK and RON use the backend ids', () {
    // The API carries fiat currencies as the backend enum value, which is not
    // the Dart enum order: SEK and DKK kept 15 and 17 after NOK and RON were
    // inserted as 9 and 10.
    const krone = FiatCurrency.norwegianKrone;
    expect(krone.value, 9);
    expect(krone.code, 'NOK');
    expect(krone.longName, 'Norwegian Krone');
    expect(krone.symbol, 'kr');
    expect(krone.flag, 'NO');

    const leu = FiatCurrency.romanianLeu;
    expect(leu.value, 10);
    expect(leu.code, 'RON');
    expect(leu.longName, 'Romanian Leu');
    expect(leu.symbol, 'lei');
    expect(leu.flag, 'RO');

    expect(FiatCurrencyExtension.fromValue(9), krone);
    expect(FiatCurrencyExtension.fromValue(10), leu);
    expect(FiatCurrencyExtension.fromCode('NOK'), krone);
    expect(FiatCurrencyExtension.fromCode('RON'), leu);
  });

  test('SEK and DKK map to their stable backend ids', () {
    expect(FiatCurrency.swedishKrona.value, 15);
    expect(FiatCurrency.danishKrone.value, 17);
    expect(FiatCurrencyExtension.fromValue(15), FiatCurrency.swedishKrona);
    expect(FiatCurrencyExtension.fromValue(17), FiatCurrency.danishKrone);

    // 9 and 10 are NOK and RON now, not the Nordic krone currencies.
    expect(
      FiatCurrencyExtension.fromValue(9),
      isNot(FiatCurrency.swedishKrona),
    );
    expect(
      FiatCurrencyExtension.fromValue(10),
      isNot(FiatCurrency.danishKrone),
    );
  });

  test('fiat amounts serialise the backend currency id', () {
    final dto = FiatAmountDto(
      amount: 1200,
      fiatCurrency: FiatCurrency.swedishKrona,
    );
    expect(dto.toJson()['fiatCurrency'], 15);

    final parsed = FiatAmountDto.fromJson({'amount': 1200, 'fiatCurrency': 10});
    expect(parsed.fiatCurrency, FiatCurrency.romanianLeu);
  });

  test('changing the display currency sends the backend currency id', () {
    final request = ChangeDisplayCurrencyRequestContract(
      newDisplayCurrency: FiatCurrency.norwegianKrone,
    );
    expect(request.toJson()['newDisplayCurrency'], 9);
  });

  test('every selectable currency has a code, name, symbol and flag', () {
    for (final currency in FiatCurrency.values) {
      if (currency == FiatCurrency.none) continue;
      expect(currency.code, isNotEmpty, reason: '$currency code');
      expect(currency.longName, isNotEmpty, reason: '$currency name');
      expect(currency.symbol, isNotEmpty, reason: '$currency symbol');
      expect(currency.flag, isNotEmpty, reason: '$currency flag');
      expect(currency.value, isNot(0), reason: '$currency backend id');
    }
  });

  test('unknown currency codes fall back to the US dollar', () {
    expect(FiatCurrencyExtension.fromCode(null), FiatCurrency.usDollar);
    expect(FiatCurrencyExtension.fromCode('XYZ'), FiatCurrency.usDollar);
    expect(FiatCurrencyExtension.fromValue(null), FiatCurrency.usDollar);
    expect(FiatCurrencyExtension.fromValue(999), FiatCurrency.usDollar);
    expect(FiatCurrencyExtension.fromValue(0), FiatCurrency.none);
  });
}
