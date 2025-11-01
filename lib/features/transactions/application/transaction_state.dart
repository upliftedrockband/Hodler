part of 'transaction_bloc.dart';

abstract class TransactionState {}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionsLoaded extends TransactionState {
  final String portfolioId;
  final List<TransactionInfoDto> transactions;

  TransactionsLoaded(this.portfolioId, this.transactions);
}

class TransactionsFiltered extends TransactionState {
  final String portfolioId;
  final List<TransactionInfoDto> transactions;
  final bool hasActiveFilter;

  TransactionsFiltered(this.portfolioId, this.transactions, this.hasActiveFilter);
}

class TransactionAdded extends TransactionState {}

class TransactionUpdated extends TransactionState {}

class TransactionDeleted extends TransactionState {}

class TransactionError extends TransactionState {
  final String message;

  TransactionError(this.message);
}
