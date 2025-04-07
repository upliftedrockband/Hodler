part of 'transaction_bloc.dart';

sealed class TransactionState {
  const TransactionState();
}

class TransactionInitial extends TransactionState {}

class TransactionLoading extends TransactionState {}

class TransactionsLoaded extends TransactionState {
  final List<TransactionDto> transactions;

  TransactionsLoaded(this.transactions);
}

class TransactionError extends TransactionState {
  final String failure;

  TransactionError(this.failure);
}
