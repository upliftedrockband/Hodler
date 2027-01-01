import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/blockchain_transaction_status.dart';
import 'package:hodler/features/transactions/domain/transaction_details.dart';

import 'transaction_type.dart';

class BlockchainTransactionDto implements TransactionDetails {
  final double amount;
  final String transactionHash;
  @override
  final FiatAmountDto marketPrice;
  final FiatAmountDto fiatValue;
  @override
  final DateTime timestamp;
  final BlockchainTransactionStatus status;
  final String fromAddress;
  final String toAddress;
  final double networkFee;
  final FiatAmountDto fiatFee;
  final String? note;
  @override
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
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      transactionHash: json['transactionHash'],
      marketPrice: FiatAmountDto.fromJson(json['marketPrice']),
      fiatValue: FiatAmountDto.fromJson(json['fiatValue']),
      timestamp: DateTime.parse(json['timestamp']).toLocal(),
      status: BlockchainTransactionStatus.fromValue(
        json['status'] is int ? json['status'] as int : null,
      ),
      fromAddress: json['fromAddress'],
      toAddress: json['toAddress'],
      networkFee: (json['networkFee'] ?? 0).toDouble(),
      fiatFee: FiatAmountDto.fromJson(json['fiatFee']),
      note: json['note'],
      transactionType: json['transactionType'] is int
          ? TransactionType.values[json['transactionType'] as int]
          : TransactionType.unknown,
      bitcoinWalletId: json['bitcoinWalletId'].toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'amount': amount,
      'transactionHash': transactionHash,
      'marketPrice': marketPrice.toJson(),
      'fiatValue': fiatValue.toJson(),
      'timestamp': timestamp.toUtc().toIso8601String(),
      'status': status.value,
      'fromAddress': fromAddress,
      'toAddress': toAddress,
      'networkFee': networkFee,
      'fiatFee': fiatFee.toJson(),
      'note': note,
      'transactionType': transactionType.index,
      'bitcoinWalletId': bitcoinWalletId,
    };
  }

  @override
  String get identifier => transactionHash;

  @override
  double get btcAmount => amount;

  @override
  FiatAmountDto get fiatAmountOrValue => fiatValue;
}
