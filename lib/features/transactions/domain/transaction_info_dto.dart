import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_details.dart';

import 'transaction_type.dart';

class TransactionInfoDto implements TransactionDetails {
  final String id;
  @override
  final DateTime timestamp;
  @override
  final double btcAmount;
  final FiatAmountDto fiatAmount;
  @override
  final FiatAmountDto marketPrice;
  final TransactionType type;
  final TransactionSourceDto? source;
  final String? notes;
  final FiatAmountDto? totalFiatAmount;

  @override
  String get identifier => id;

  @override
  FiatAmountDto get fiatAmountOrValue => fiatAmount;

  @override
  TransactionType get transactionType => type;

  TransactionInfoDto({
    required this.id,
    required this.timestamp,
    required this.btcAmount,
    required this.fiatAmount,
    required this.marketPrice,
    required this.type,
    this.source,
    this.notes,
    this.totalFiatAmount,
  });

  factory TransactionInfoDto.fromJson(Map<String, dynamic> json) {
    return TransactionInfoDto(
      id: json['id'] as String? ?? '',
      timestamp: DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      btcAmount: (json['btcAmount'] as num?)?.toDouble() ?? 0,
      fiatAmount: FiatAmountDto.fromJson(
          json['fiatAmount'] as Map<String, dynamic>? ?? {}),
      marketPrice: FiatAmountDto.fromJson(
          json['marketPrice'] as Map<String, dynamic>? ?? {}),
      type: json['type'] is int
          ? TransactionType.values[json['type'] as int]
          : TransactionType.unknown,
      source: json['source'] != null
          ? TransactionSourceDto.fromJson(
              json['source'] as Map<String, dynamic>)
          : null,
      notes: json['notes'] as String?,
      totalFiatAmount: json['totalFiatAmount'] != null
          ? FiatAmountDto.fromJson(
              json['totalFiatAmount'] as Map<String, dynamic>)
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
      if (notes != null) 'notes': notes,
      if (totalFiatAmount != null)
        'totalFiatAmount': totalFiatAmount!.toJson(),
    };
  }
}
