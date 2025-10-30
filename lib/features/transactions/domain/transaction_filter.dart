import 'package:identity_demo/features/transactions/domain/transaction_type.dart';

class TransactionFilter {
  final TransactionType? type;
  final double? minAmount;
  final double? maxAmount;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? source;

  const TransactionFilter({
    this.type,
    this.minAmount,
    this.maxAmount,
    this.startDate,
    this.endDate,
    this.source,
  });

  TransactionFilter copyWith({
    TransactionType? type,
    double? minAmount,
    double? maxAmount,
    DateTime? startDate,
    DateTime? endDate,
    String? source,
    bool clearType = false,
    bool clearMinAmount = false,
    bool clearMaxAmount = false,
    bool clearStartDate = false,
    bool clearEndDate = false,
    bool clearSource = false,
  }) {
    return TransactionFilter(
      type: clearType ? null : type ?? this.type,
      minAmount: clearMinAmount ? null : minAmount ?? this.minAmount,
      maxAmount: clearMaxAmount ? null : maxAmount ?? this.maxAmount,
      startDate: clearStartDate ? null : startDate ?? this.startDate,
      endDate: clearEndDate ? null : endDate ?? this.endDate,
      source: clearSource ? null : source ?? this.source,
    );
  }

  bool get isEmpty =>
      type == null &&
      minAmount == null &&
      maxAmount == null &&
      startDate == null &&
      endDate == null &&
      source == null;

  static const empty = TransactionFilter();
}
