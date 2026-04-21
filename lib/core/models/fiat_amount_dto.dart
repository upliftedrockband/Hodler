import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

import 'fiat_currency.dart';

class FiatAmountDto extends Equatable {
  final double amount;
  final FiatCurrency fiatCurrency;

  const FiatAmountDto({
    required this.amount,
    required this.fiatCurrency,
  });

  @override
  List<Object?> get props => [amount, fiatCurrency];

  factory FiatAmountDto.fromJson(Map<String, dynamic> json) {
    return FiatAmountDto(
      amount: json['amount'].toDouble(),
      fiatCurrency: FiatCurrencyExtension.fromValue(json['fiatCurrency']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'fiatCurrency': fiatCurrency.index,
    };
  }

  @override
  String toString() {
    return formatAmount(amount, fiatCurrency.symbol);
  }

  String formatAmount(double amount, String currencySymbol) {
    if (amount >= 1000000000000) {
      return '${NumberFormat.compactCurrency(symbol: currencySymbol, decimalDigits: 3).format(amount / 1000000000000)} T';
    } else if (amount >= 1000000000) {
      return '${NumberFormat.compactCurrency(symbol: currencySymbol, decimalDigits: 3).format(amount / 1000000000)} B';
    } else if (amount >= 1000000) {
      return '${NumberFormat.compactCurrency(symbol: currencySymbol, decimalDigits: 3).format(amount / 1000000)} M';
    } else {
      return NumberFormat.currency(symbol: currencySymbol, decimalDigits: 2)
          .format(amount);
    }
  }
}
