import 'package:equatable/equatable.dart';
import 'transaction_type.dart';

class TransactionInfoDto extends Equatable {
  final TransactionType type;
  final double fiatAmount;
  final double btcAmount;
  final double marketPrice;
  final DateTime timestamp;

  const TransactionInfoDto({
    required this.type,
    required this.fiatAmount,
    required this.btcAmount,
    required this.marketPrice,
    required this.timestamp,
  });

  @override
  List<Object?> get props =>
      [type, fiatAmount, btcAmount, marketPrice, timestamp];
}
