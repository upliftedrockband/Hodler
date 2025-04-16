import 'package:identity_demo/core/models/fiat_amount_dto.dart';

class TransactionDto {
  final String id;
  final DateTime date;
  final double bitcoinAmount;
  final String type;
  final String exchange;

  TransactionDto({
    required this.id,
    required this.date,
    required this.bitcoinAmount,
    required this.type,
    required this.exchange,
  });

  factory TransactionDto.fromJson(Map<String, dynamic> json) => TransactionDto(
        id: json['id'],
        date: DateTime.parse(json['date']),
        bitcoinAmount: json['bitcoinAmount'],
        type: json['type'],
        exchange: json['exchange'],
      );
}

class AddTransactionRequestDto {
  final DateTime date;
  final double bitcoinAmount;
  final FiatAmountDto fiatAmount;
  final int type;
  final int? cryptoExchange;

  AddTransactionRequestDto({
    required this.date,
    required this.bitcoinAmount,
    required this.fiatAmount,
    required this.type,
    this.cryptoExchange,
  });

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'bitcoinAmount': bitcoinAmount,
        'fiatAmount': fiatAmount.toJson(),
        'type': type,
        'cryptoExchange': cryptoExchange,
      };
}
