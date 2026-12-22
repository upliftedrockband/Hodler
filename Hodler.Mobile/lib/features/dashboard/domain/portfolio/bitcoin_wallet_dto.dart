import 'package:hodler/features/transactions/domain/blockchain_transaction_dto.dart';

import 'bitcoin_wallet_sync_status.dart';

class BitcoinWalletDto {
  final String id;
  final String walletName;
  final List<String> addresses;
  final double balance;
  final DateTime connectedDate;
  final DateTime? lastSynced;
  final BitcoinWalletSyncStatus syncStatus;
  final String? syncFailureCode;
  final List<BlockchainTransactionDto> transactions;

  /// Total transactions imported for the wallet. [transactions] only carries the
  /// most recent page, so busy addresses report a larger number here.
  final int totalTransactionCount;
  final String icon;
  final String color;

  /// The wallet brand's official mark (a `brand:` code) captured when the
  /// wallet was connected. It survives a custom avatar so the picker can offer
  /// the original logo again; null for wallets without a brand mark.
  final String? brand;
  final bool treatTransactionsAsInvestments;
  BitcoinWalletDto({
    required this.id,
    required this.walletName,
    required this.addresses,
    required this.balance,
    required this.connectedDate,
    this.lastSynced,
    BitcoinWalletSyncStatus? syncStatus,
    this.syncFailureCode,
    required this.transactions,
    int? totalTransactionCount,
    required this.icon,
    required this.color,
    this.brand,
    this.treatTransactionsAsInvestments = false,
  }) : totalTransactionCount = totalTransactionCount ?? transactions.length,
       syncStatus = syncStatus ??
           (lastSynced != null
               ? BitcoinWalletSyncStatus.synced
               : BitcoinWalletSyncStatus.syncing);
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
      syncStatus: json['syncStatus'] != null || json['SyncStatus'] != null
          ? BitcoinWalletSyncStatus.fromJson(
              json['syncStatus'] ?? json['SyncStatus'],
            )
          : (json['lastSynced'] != null
                ? BitcoinWalletSyncStatus.synced
                : BitcoinWalletSyncStatus.syncing),
      syncFailureCode:
          json['syncFailureCode'] as String? ??
          json['SyncFailureCode'] as String?,
      transactions: (json['transactions'] ?? json['Transactions'] ?? [])
          .map<BlockchainTransactionDto>(
            (e) => BlockchainTransactionDto.fromJson(e),
          )
          .toList(),
      totalTransactionCount:
          (json['totalTransactionCount'] ?? json['TotalTransactionCount']) as int?,
      icon: json['icon'] ?? json['Icon'],
      color: json['color'] ?? json['Color'],
      brand: json['brand'] ?? json['Brand'],
      treatTransactionsAsInvestments:
          json['treatTransactionsAsInvestments'] ??
          json['TreatTransactionsAsInvestments'] ??
          false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'walletName': walletName,
      'addresses': addresses,
      'balance': balance,
      'connectedDate': connectedDate.toIso8601String(),
      'lastSynced': lastSynced?.toIso8601String(),
      'syncStatus': syncStatus.value,
      'syncFailureCode': syncFailureCode,
      'transactions':
          transactions.map((transaction) => transaction.toJson()).toList(),
      'totalTransactionCount': totalTransactionCount,
      'icon': icon,
      'color': color,
      'brand': brand,
      'treatTransactionsAsInvestments': treatTransactionsAsInvestments,
    };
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
