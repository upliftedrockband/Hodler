import 'package:identity_demo/core/models/fiat_amount_dto.dart';
import 'transaction_type.dart';

class BlockchainTransactionDto {
  final double amount;
  final String transactionHash;
  final FiatAmountDto marketPrice;
  final FiatAmountDto fiatValue;
  final DateTime timestamp;
  final BlockchainTransactionStatus status;
  final String fromAddress;
  final String toAddress;
  final double networkFee;
  final FiatAmountDto fiatFee;
  final String? note;
  final TransactionType transactionType;
  final String bitcoinWalletId;

  BlockchainTransactionDto({
    required this.amount,
    required this.transactionHash,
    required this.marketPrice,
    required this.fiatValue,
    required this.timestamp,
    required this.status,
    required this.fromAddress,
    required this.toAddress,
    required this.networkFee,
    required this.fiatFee,
    this.note,
    required this.transactionType,
    required this.bitcoinWalletId,
  });

  factory BlockchainTransactionDto.fromJson(Map<String, dynamic> json) {
    return BlockchainTransactionDto(
      timestamp: DateTime.parse(json['timestamp'] as String),
      amount: json['amount'].toDouble(),
      transactionHash: json['transactionHash'] as String,
      marketPrice:
          FiatAmountDto.fromJson(json['marketPrice'] as Map<String, dynamic>),
      fiatValue:
          FiatAmountDto.fromJson(json['fiatValue'] as Map<String, dynamic>),
      status: BlockchainTransactionStatus.fromValue(json['status'] as int),
      fromAddress: json['fromAddress'] as String,
      toAddress: json['toAddress'] as String,
      networkFee: json['networkFee'].toDouble(),
      fiatFee: FiatAmountDto.fromJson(json['fiatFee'] as Map<String, dynamic>),
      note: json['note'] as String?,
      transactionType:
          TransactionTypeExtension.fromValue(json['transactionType'] as String),
      bitcoinWalletId: json['bitcoinWalletId'] as String,
    );
  }
}

enum BlockchainTransactionStatus {
  pending(0, "Pending"),
  confirmed(1, "Confirmed"),
  failed(2, "Failed"),
  ;

  final int value;
  final String label;

  const BlockchainTransactionStatus(this.value, this.label);

  factory BlockchainTransactionStatus.fromValue(int value) {
    return values.firstWhere(
      (e) => e.value == value,
      orElse: () => BlockchainTransactionStatus.pending,
    );
  }
}
