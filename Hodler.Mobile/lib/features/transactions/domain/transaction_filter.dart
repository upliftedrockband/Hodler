import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';

class TransactionFilter {
  final Set<TransactionType>? type;
  final double? minFiatAmount;
  final double? maxFiatAmount;
  final double? minBtcAmount;
  final double? maxBtcAmount;
  final DateTime? startDate;
  final DateTime? endDate;
  final TransactionSourceType? sourceType;
  final String? sourceIdentifier;
  final String? searchQuery;
  const TransactionFilter({
    this.type,
    this.minFiatAmount,
    this.maxFiatAmount,
    this.minBtcAmount,
    this.maxBtcAmount,
    this.startDate,
    this.endDate,
    this.sourceType,
    this.sourceIdentifier,
    this.searchQuery,
  });
  TransactionFilter copyWith({
    Set<TransactionType>? type,
    double? minFiatAmount,
    double? maxFiatAmount,
    double? minBtcAmount,
    double? maxBtcAmount,
    DateTime? startDate,
    DateTime? endDate,
    TransactionSourceType? sourceType,
    String? sourceIdentifier,
    bool clearType = false,
    bool clearMinFiatAmount = false,
    bool clearMaxFiatAmount = false,
    bool clearMinBtcAmount = false,
    bool clearMaxBtcAmount = false,
    bool clearStartDate = false,
    bool clearEndDate = false,
    bool clearSourceType = false,
    bool clearSourceIdentifier = false,
    bool clearSearchQuery = false,
    String? searchQuery,
  }) {
    return TransactionFilter(
      type: clearType ? null : type ?? this.type,
      minFiatAmount:
          clearMinFiatAmount ? null : minFiatAmount ?? this.minFiatAmount,
      maxFiatAmount:
          clearMaxFiatAmount ? null : maxFiatAmount ?? this.maxFiatAmount,
      minBtcAmount:
          clearMinBtcAmount ? null : minBtcAmount ?? this.minBtcAmount,
      maxBtcAmount:
          clearMaxBtcAmount ? null : maxBtcAmount ?? this.maxBtcAmount,
      startDate: clearStartDate ? null : startDate ?? this.startDate,
      endDate: clearEndDate ? null : endDate ?? this.endDate,
      sourceType: clearSourceType ? null : sourceType ?? this.sourceType,
      sourceIdentifier: clearSourceIdentifier
          ? null
          : sourceIdentifier ?? this.sourceIdentifier,
      searchQuery: clearSearchQuery ? null : searchQuery ?? this.searchQuery,
    );
  }

  bool get isEmpty =>
      type == null &&
      minFiatAmount == null &&
      maxFiatAmount == null &&
      minBtcAmount == null &&
      maxBtcAmount == null &&
      startDate == null &&
      endDate == null &&
      sourceType == null &&
      sourceIdentifier == null &&
      searchQuery == null;
  static const empty = TransactionFilter();
}
