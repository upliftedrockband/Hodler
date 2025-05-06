import 'package:equatable/equatable.dart';
import '../../../core/models/fiat_amount_dto.dart';
import 'transaction_type.dart';

class TransactionInfoDto extends Equatable {
  final String id;
  final TransactionType type;
  final FiatAmountDto fiatAmount;
  final double btcAmount;
  final FiatAmountDto marketPrice;
  final DateTime timestamp;

  const TransactionInfoDto({
    required this.id,
    required this.type,
    required this.fiatAmount,
    required this.btcAmount,
    required this.marketPrice,
    required this.timestamp,
  });

  @override
  List<Object?> get props =>
      [type, fiatAmount, btcAmount, marketPrice, timestamp];

  factory TransactionInfoDto.fromJson(Map<String, dynamic> json) {
    return TransactionInfoDto(
      id: json['id'],
      type: TransactionType.values[json['type']],
      fiatAmount: FiatAmountDto.fromJson(json['fiatAmount']),
      btcAmount: json['btcAmount'],
      marketPrice: FiatAmountDto.fromJson(json['marketPrice']),
      timestamp: DateTime.parse(json['timestamp']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'fiatAmount': fiatAmount,
      'btcAmount': btcAmount,
      'marketPrice': marketPrice,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
