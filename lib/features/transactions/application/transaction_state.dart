part of 'transaction_bloc.dart';

abstract class TransactionState {}

class TransactionInitial extends TransactionState {
  final List<TransactionInfoDto> transactions = [];
  final TransactionFilter filter = TransactionFilter();
  final SortOption sortOption = SortOption.date;
  final SortOrder sortOrder = SortOrder.descending;
}

class TransactionLoading extends TransactionState {}

class TransactionsLoaded extends TransactionState {
  final String portfolioId;
  final List<TransactionInfoDto> transactions;
  final TransactionFilter filter;
  final SortOption sortOption;
  final SortOrder sortOrder;
  TransactionsLoaded(
    this.portfolioId,
    this.transactions,
    this.filter,
    this.sortOption,
    this.sortOrder,
  );
}

class TransactionsFiltered extends TransactionState {
  final String portfolioId;
  final List<TransactionInfoDto> transactions;
  final bool hasActiveFilter;
  final TransactionFilter filter;
  final SortOption sortOption;
  final SortOrder sortOrder;
  TransactionsFiltered(
    this.portfolioId,
    this.transactions,
    this.hasActiveFilter,
    this.filter,
    this.sortOption,
    this.sortOrder,
  );
}

class TransactionAdded extends TransactionState {}

class TransactionUpdated extends TransactionState {}

class TransactionDeleted extends TransactionState {}

class TransactionError extends TransactionState {
  final String message;
  TransactionError(this.message);
}
