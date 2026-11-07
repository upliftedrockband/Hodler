import 'package:hodler/features/transactions/domain/blockchain_transaction_dto.dart';

class BitcoinWalletDto {
  final String id;
  final String walletName;
  final String address;
  final double balance;
  final DateTime connectedDate;
  final DateTime? lastSynced;
  final List<BlockchainTransactionDto> transactions;
  final String icon;
  final String color;
  final bool treatTransactionsAsInvestments;
  BitcoinWalletDto({
    required this.id,
    required this.walletName,
    required this.address,
    required this.balance,
    required this.connectedDate,
    this.lastSynced,
    required this.transactions,
    required this.icon,
    required this.color,
    this.treatTransactionsAsInvestments = false,
  });
  factory BitcoinWalletDto.fromJson(Map<String, dynamic> json) {
    return BitcoinWalletDto(
      id: json['id'] ?? json['Id'] ?? '',
      walletName: json['walletName'] ?? json['WalletName'] ?? '',
      address: json['address'] ?? json['Address'] ?? '',
      balance: (json['balance'] ?? json['Balance'] ?? 0).toDouble(),
      connectedDate:
          DateTime.parse(json['connectedDate'] ?? json['ConnectedDate']),
      lastSynced: json['lastSynced'] != null
          ? DateTime.parse(json['lastSynced'])
          : null,
      transactions: (json['transactions'] ?? json['Transactions'] ?? [])
          .map<BlockchainTransactionDto>(
              (e) => BlockchainTransactionDto.fromJson(e))
          .toList(),
      icon: json['icon'] ?? json['Icon'],
      color: json['color'] ?? json['Color'],
      treatTransactionsAsInvestments: json['treatTransactionsAsInvestments'] ??
          json['TreatTransactionsAsInvestments'] ??
          false,
    );
  }
}
