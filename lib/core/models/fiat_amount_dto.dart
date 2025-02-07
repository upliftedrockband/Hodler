import 'package:equatable/equatable.dart';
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

  // Factory method to create a FiatAmountDto from JSON
  factory FiatAmountDto.fromJson(Map<String, dynamic> json) {
    return FiatAmountDto(
      amount: json['amount'].toDouble(),
      fiatCurrency: FiatCurrencyExtension.fromValue(json['fiatCurrency']),
    );
  }
}
