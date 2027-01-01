import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';

import 'transaction_type.dart';

class AddTransactionRequestDto {
  final DateTime timestamp;
  final double bitcoinAmount;
  final FiatAmountDto fiatAmount;
  final TransactionType type;
  final TransactionSourceDto? transactionSource;
  final String? note;

  AddTransactionRequestDto({
    required this.timestamp,
    required this.bitcoinAmount,
    required this.fiatAmount,
    required this.type,
    this.transactionSource,
    this.note,
  });

  factory AddTransactionRequestDto.fromJson(Map<String, dynamic> json) {
    return AddTransactionRequestDto(
      timestamp: DateTime.parse(json['timestamp'] as String).toLocal(),
      bitcoinAmount: json['bitcoinAmount'].toDouble(),
      fiatAmount: FiatAmountDto.fromJson(
        json['fiatAmount'] as Map<String, dynamic>,
      ),
      type: TransactionTypeExtension.fromValue(json['type'] as String),
      transactionSource: json['transactionSource'] != null
          ? TransactionSourceDto.fromJson(
              json['transactionSource'] as Map<String, dynamic>,
            )
          : null,
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toUtc().toIso8601String(),
      'bitcoinAmount': bitcoinAmount,
      'fiatAmount': fiatAmount.toJson(),
      'type': type.toJson(),
      if (transactionSource != null)
        'transactionSource': transactionSource!.toJson(),
      if (note != null) 'note': note,
    };
  }
}

class ModifyTransactionRequestDto {
  final DateTime timestamp;
  final double bitcoinAmount;
  final FiatAmountDto fiatAmount;
  final TransactionType type;
  final TransactionSourceDto? transactionSource;
  final String? note;

  ModifyTransactionRequestDto({
    required this.timestamp,
    required this.bitcoinAmount,
    required this.fiatAmount,
    required this.type,
    this.transactionSource,
    this.note,
  });

  factory ModifyTransactionRequestDto.fromJson(Map<String, dynamic> json) {
    return ModifyTransactionRequestDto(
      timestamp: DateTime.parse(json['timestamp'] as String).toLocal(),
      bitcoinAmount: json['bitcoinAmount'].toDouble(),
      fiatAmount: FiatAmountDto.fromJson(
        json['fiatAmount'] as Map<String, dynamic>,
      ),
      type: TransactionTypeExtension.fromValue(json['type'] as String),
      transactionSource: json['transactionSource'] != null
          ? TransactionSourceDto.fromJson(
              json['transactionSource'] as Map<String, dynamic>,
            )
          : null,
      note: json['note'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timestamp': timestamp.toUtc().toIso8601String(),
      'bitcoinAmount': bitcoinAmount,
      'fiatAmount': fiatAmount.toJson(),
      'type': type.toJson(),
      if (transactionSource != null)
        'transactionSource': transactionSource!.toJson(),
      if (note != null) 'note': note,
    };
  }
}
