import 'package:hodler/features/transactions/domain/blockchain_transaction_dto.dart';

class BitcoinWalletDto {
  final String id;
  final String walletName;
  final List<String> addresses;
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
    required this.addresses,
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
      addresses: _parseAddresses(json),
      balance: (json['balance'] ?? json['Balance'] ?? 0).toDouble(),
      connectedDate: DateTime.parse(
        json['connectedDate'] ?? json['ConnectedDate'],
      ),
      lastSynced: json['lastSynced'] != null
          ? DateTime.parse(json['lastSynced'])
          : null,
      transactions: (json['transactions'] ?? json['Transactions'] ?? [])
          .map<BlockchainTransactionDto>(
            (e) => BlockchainTransactionDto.fromJson(e),
          )
          .toList(),
      icon: json['icon'] ?? json['Icon'],
      color: json['color'] ?? json['Color'],
      treatTransactionsAsInvestments:
          json['treatTransactionsAsInvestments'] ??
          json['TreatTransactionsAsInvestments'] ??
          false,
    );
  }

  /// Display address; the first address is the wallet's primary address.
  String get primaryAddress => addresses.isEmpty ? '' : addresses.first;

  static List<String> _parseAddresses(Map<String, dynamic> json) {
    final raw = json['addresses'] ?? json['Addresses'];
    if (raw is! List) return const [];

    return raw
        .map((value) => value?.toString().trim() ?? '')
        .where((value) => value.isNotEmpty)
        .toList();
  }
}
