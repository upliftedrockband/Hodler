import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_details.dart';

import 'transaction_type.dart';

class TransactionInfoDto implements TransactionDetails {
  final String id;
  @override
  final DateTime timestamp;
  @override
  final double btcAmount;
  final FiatAmountDto fiatAmount;
  @override
  final FiatAmountDto marketPrice;
  final TransactionType type;
  final TransactionSourceDto? source;
  final String? notes;
  final FiatAmountDto? totalFiatAmount;

  @override
  String get identifier => id;

  @override
  FiatAmountDto get fiatAmountOrValue => fiatAmount;

  @override
  TransactionType get transactionType => type;

  /// True for rows the API imported from a wallet's on-chain history.
  bool get hasWalletSource => source?.type == TransactionSourceType.wallet;

  /// A wallet source the app can still resolve to a wallet reference. The API
  /// can return historical rows whose source was left behind when the wallet
  /// was removed; those arrive without an identifier.
  bool get hasIdentifiedWalletSource =>
      hasWalletSource && (source?.identifier?.trim().isNotEmpty ?? false);

  /// On-chain rows are read-only only while their wallet is connected. Rows
  /// from an unknown or disconnected wallet are orphaned imports: they are no
  /// longer backed by a wallet the app can sync, so they must stay deletable
  /// instead of being stuck in the ledger forever.
  ///
  /// [connectedWalletIds] is the set of wallet ids the dashboard currently has
  /// loaded. A null set means connectivity is unknown, so the row keeps the
  /// conservative read-only behaviour.
  bool isReadOnlyWalletSource(Set<String>? connectedWalletIds) {
    if (!hasIdentifiedWalletSource) return false;
    if (connectedWalletIds == null) return true;
    return connectedWalletIds.contains(source!.identifier);
  }

  TransactionInfoDto({
    required this.id,
    required this.timestamp,
    required this.btcAmount,
    required this.fiatAmount,
    required this.marketPrice,
    required this.type,
    this.source,
    this.notes,
    this.totalFiatAmount,
  });

  factory TransactionInfoDto.fromJson(Map<String, dynamic> json) {
    return TransactionInfoDto(
      id: json['id'] as String? ?? '',
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '')?.toLocal() ??
          DateTime.now(),
      btcAmount: (json['btcAmount'] as num?)?.toDouble() ?? 0,
      fiatAmount: FiatAmountDto.fromJson(
        json['fiatAmount'] as Map<String, dynamic>? ?? {},
      ),
      marketPrice: FiatAmountDto.fromJson(
        json['marketPrice'] as Map<String, dynamic>? ?? {},
      ),
      type: json['type'] is int
          ? TransactionType.values[json['type'] as int]
          : TransactionType.unknown,
      source: json['source'] != null
          ? TransactionSourceDto.fromJson(
              json['source'] as Map<String, dynamic>,
            )
          : null,
      notes: json['notes'] as String?,
      totalFiatAmount: json['totalFiatAmount'] != null
          ? FiatAmountDto.fromJson(
              json['totalFiatAmount'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'timestamp': timestamp.toUtc().toIso8601String(),
      'btcAmount': btcAmount,
      'fiatAmount': fiatAmount.toJson(),
      'marketPrice': marketPrice.toJson(),
      'type': type.toJson(),
      if (source != null) 'source': source!.toJson(),
      if (notes != null) 'notes': notes,
      if (totalFiatAmount != null) 'totalFiatAmount': totalFiatAmount!.toJson(),
    };
  }
}
