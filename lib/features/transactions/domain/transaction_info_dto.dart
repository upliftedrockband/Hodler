import 'package:identity_demo/core/models/fiat_amount_dto.dart';
import 'package:identity_demo/core/models/transaction_source_dto.dart';
import 'transaction_type.dart';

class TransactionInfoDto {
  final String id;
  final DateTime timestamp;
  final double btcAmount;
  final FiatAmountDto fiatAmount;
  final FiatAmountDto marketPrice;
  final TransactionType type;
  final TransactionSourceDto? source;

  TransactionInfoDto({
    required this.id,
    required this.timestamp,
    required this.btcAmount,
    required this.fiatAmount,
    required this.marketPrice,
    required this.type,
    this.source,
  });

  factory TransactionInfoDto.fromJson(Map<String, dynamic> json) {
    return TransactionInfoDto(
      id: json['id'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      btcAmount: json['btcAmount'].toDouble(),
      fiatAmount:
          FiatAmountDto.fromJson(json['fiatAmount'] as Map<String, dynamic>),
      marketPrice:
          FiatAmountDto.fromJson(json['marketPrice'] as Map<String, dynamic>),
      type: TransactionType.values[json['type'] as int],
      source: json['source'] != null
          ? TransactionSourceDto.fromJson(
              json['source'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toIso8601String(),
      'btcAmount': btcAmount,
      'fiatAmount': fiatAmount.toJson(),
      'marketPrice': marketPrice.toJson(),
      'type': type.toJson(),
      if (source != null) 'source': source!.toJson(),
    };
  }
}
