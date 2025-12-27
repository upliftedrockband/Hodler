import '../../../core/models/fiat_currency.dart';

class ChangeDisplayCurrencyRequestContract {
  final FiatCurrency newDisplayCurrency;

  ChangeDisplayCurrencyRequestContract({
    required this.newDisplayCurrency,
  });

  Map<String, dynamic> toJson() {
    return {
      'newDisplayCurrency': newDisplayCurrency.index,
    };
  }
}
