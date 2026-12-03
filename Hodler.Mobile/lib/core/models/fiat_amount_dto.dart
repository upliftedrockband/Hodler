import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

import 'fiat_currency.dart';

class FiatAmountDto extends Equatable {
  final double amount;
  final FiatCurrency fiatCurrency;

  // Formatting objects are expensive to construct (they parse locale number
  // patterns) and `toString` runs for every visible ledger row. Reuse one
  // formatter per currency for the lifetime of the process.
  static final Map<String, NumberFormat> _currencyFormats = {};
  static final Map<String, NumberFormat> _compactFormats = {};

  static NumberFormat _currencyFormat(String symbol) =>
      _currencyFormats.putIfAbsent(
        symbol,
        () => NumberFormat.currency(symbol: symbol, decimalDigits: 2),
      );

  static NumberFormat _compactFormat(String symbol) =>
      _compactFormats.putIfAbsent(
        symbol,
        () => NumberFormat.compactCurrency(symbol: symbol, decimalDigits: 3),
      );

  const FiatAmountDto({
    required this.amount,
    required this.fiatCurrency,
  });

  @override
  List<Object?> get props => [amount, fiatCurrency];

  factory FiatAmountDto.fromJson(Map<String, dynamic> json) {
    return FiatAmountDto(
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      fiatCurrency: FiatCurrencyExtension.fromValue(
        json['fiatCurrency'] is int ? json['fiatCurrency'] as int : null,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'fiatCurrency': fiatCurrency.value,
    };
  }

  @override
  String toString() {
    return formatAmount(amount, fiatCurrency.symbol);
  }

  String formatAmount(double amount, String currencySymbol) {
    if (amount >= 1000000000000) {
      return '${_compactFormat(currencySymbol).format(amount / 1000000000000)} T';
    } else if (amount >= 1000000000) {
      return '${_compactFormat(currencySymbol).format(amount / 1000000000)} B';
    } else if (amount >= 1000000) {
      return '${_compactFormat(currencySymbol).format(amount / 1000000)} M';
    } else {
      return _currencyFormat(currencySymbol).format(amount);
    }
  }
}
