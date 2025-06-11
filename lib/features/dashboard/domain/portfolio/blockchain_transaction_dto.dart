import 'package:identity_demo/core/models/fiat_amount_dto.dart';
import 'package:identity_demo/features/transactions/domain/transaction_type.dart';

enum BlockchainTransactionStatus {
  pending,
  confirmed,
  failed,
  ;

  static BlockchainTransactionStatus fromValue(int value) {
    switch (value) {
      case 1:
        return BlockchainTransactionStatus.confirmed;
      case 2:
        return BlockchainTransactionStatus.failed;
      default:
        return BlockchainTransactionStatus.pending;
    }
  }
}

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
      amount: (json['amount']).toDouble(),
      transactionHash: json['transactionHash'],
      marketPrice: FiatAmountDto.fromJson(json['marketPrice']),
      fiatValue: FiatAmountDto.fromJson(json['fiatValue']),
      timestamp: DateTime.parse(json['timestamp']),
      status: BlockchainTransactionStatus.fromValue(json['status']),
      fromAddress: json['fromAddress'],
      toAddress: json['toAddress'],
      networkFee: (json['networkFee'] ?? 0).toDouble(),
      fiatFee: FiatAmountDto.fromJson(json['fiatFee']),
      note: json['note'],
      transactionType: TransactionType.values[json['transactionType'] as int],
      bitcoinWalletId: json['bitcoinWalletId'].toString(),
    );
  }
}
