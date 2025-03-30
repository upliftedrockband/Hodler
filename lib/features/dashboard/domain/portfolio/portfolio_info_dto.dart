import 'package:equatable/equatable.dart';
import 'package:identity_demo/features/transactions/domain/transaction_type.dart';
import '../../../transactions/domain/transaction_info_dto.dart';

class PortfolioInfoDto extends Equatable {
  final String id;
  final List<TransactionInfoDto> transactions;

  const PortfolioInfoDto({
    required this.id,
    required this.transactions,
  });

  @override
  List<Object?> get props => [id, transactions];

  factory PortfolioInfoDto.fromJson(Map<String, dynamic> json) {
    var transactionsFromJson = json['transactions'] as List;
    List<TransactionInfoDto> transactionList = transactionsFromJson
        .map((transaction) => TransactionInfoDto.fromJson(transaction))
        .toList();

    return PortfolioInfoDto(
      id: json['id'],
      transactions: transactionList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'transactions':
          transactions.map((transaction) => transaction.toJson()).toList(),
    };
  }

  static PortfolioInfoDto createTestPortfolioInfo() {
    return PortfolioInfoDto(
      id: 'test-id',
      transactions: [
        TransactionInfoDto(
          type: TransactionType.buy,
          fiatAmount: 1000.0,
          btcAmount: 0.1,
          marketPrice: 10000.0,
          timestamp: DateTime.now(),
        ),
        TransactionInfoDto(
          type: TransactionType.sell,
          fiatAmount: 500.0,
          btcAmount: 0.05,
          marketPrice: 11000.0,
          timestamp: DateTime.now().subtract(Duration(days: 1)),
        ),
      ],
    );
  }
}
