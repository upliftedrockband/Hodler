part of 'transaction_bloc.dart';

sealed class TransactionState {
  const TransactionState();
}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionAdded extends TransactionState {
  final String message = 'Transaction added successfully';
}

class TransactionDeleted extends TransactionState {}

class TransactionsLoaded extends TransactionState {
  final String portfolioId;
  final List<TransactionInfoDto> transactions;

  TransactionsLoaded(this.portfolioId, this.transactions);
}

class TransactionError extends TransactionState {
  final String message;

  TransactionError(this.message);
}
