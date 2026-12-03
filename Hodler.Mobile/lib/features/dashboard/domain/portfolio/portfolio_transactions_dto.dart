import 'package:equatable/equatable.dart';

import 'package:hodler/core/models/fiat_amount_dto.dart';
import '../../../transactions/domain/transaction_info_dto.dart';

class PortfolioTransactionsDto extends Equatable {
  final String id;
  final List<TransactionInfoDto> transactions;
  final double netBtc;
  final FiatAmountDto? netFiatAmount;

  const PortfolioTransactionsDto({
    required this.id,
    required this.transactions,
    required this.netBtc,
    this.netFiatAmount,
  });

  @override
  List<Object?> get props => [id, transactions, netBtc, netFiatAmount];

  factory PortfolioTransactionsDto.fromJson(Map<String, dynamic> json) {
    var transactionsFromJson = json['transactions'] as List;
    List<TransactionInfoDto> transactionList = transactionsFromJson
        .map((transaction) => TransactionInfoDto.fromJson(transaction))
        .toList();
    return PortfolioTransactionsDto(
      id: json['id'],
      transactions: transactionList,
      netBtc: (json['netBtc'] as num?)?.toDouble() ?? 0,
      netFiatAmount: json['netFiatAmount'] != null
          ? FiatAmountDto.fromJson(
              json['netFiatAmount'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transactions':
          transactions.map((transaction) => transaction.toJson()).toList(),
      'netBtc': netBtc,
      if (netFiatAmount != null) 'netFiatAmount': netFiatAmount!.toJson(),
    };
  }
}
