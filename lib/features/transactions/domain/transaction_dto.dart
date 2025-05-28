import 'package:identity_demo/core/models/fiat_amount_dto.dart';
import 'package:identity_demo/core/models/transaction_source_dto.dart';
import 'transaction_type.dart';

class AddTransactionRequestDto {
  final DateTime timestamp;
  final double bitcoinAmount;
  final FiatAmountDto fiatAmount;
  final TransactionType type;
  final TransactionSourceDto? transactionSource;

  AddTransactionRequestDto({
    required this.timestamp,
    required this.bitcoinAmount,
    required this.fiatAmount,
    required this.type,
    this.transactionSource,
  });

  factory AddTransactionRequestDto.fromJson(Map<String, dynamic> json) {
    return AddTransactionRequestDto(
      timestamp: DateTime.parse(json['timestamp'] as String),
      bitcoinAmount: json['bitcoinAmount'].toDouble(),
      fiatAmount:
          FiatAmountDto.fromJson(json['fiatAmount'] as Map<String, dynamic>),
      type: TransactionTypeExtension.fromValue(json['type'] as String),
      transactionSource: json['transactionSource'] != null
          ? TransactionSourceDto.fromJson(
              json['transactionSource'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'bitcoinAmount': bitcoinAmount,
      'fiatAmount': fiatAmount.toJson(),
      'type': type.toJson(),
      if (transactionSource != null)
        'transactionSource': transactionSource!.toJson(),
    };
  }
}

class ModifyTransactionRequestDto {
  final DateTime timestamp;
  final double bitcoinAmount;
  final FiatAmountDto fiatAmount;
  final TransactionType type;
  final TransactionSourceDto? transactionSource;

  ModifyTransactionRequestDto({
    required this.timestamp,
    required this.bitcoinAmount,
    required this.fiatAmount,
    required this.type,
    this.transactionSource,
  });

  factory ModifyTransactionRequestDto.fromJson(Map<String, dynamic> json) {
    return ModifyTransactionRequestDto(
      timestamp: DateTime.parse(json['timestamp'] as String),
      bitcoinAmount: json['bitcoinAmount'].toDouble(),
      fiatAmount:
          FiatAmountDto.fromJson(json['fiatAmount'] as Map<String, dynamic>),
      type: TransactionTypeExtension.fromValue(json['type'] as String),
      transactionSource: json['transactionSource'] != null
          ? TransactionSourceDto.fromJson(
              json['transactionSource'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toIso8601String(),
      'bitcoinAmount': bitcoinAmount,
      'fiatAmount': fiatAmount.toJson(),
      'type': type.toJson(),
      if (transactionSource != null)
        'transactionSource': transactionSource!.toJson(),
    };
  }
}
