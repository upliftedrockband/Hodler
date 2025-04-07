part of 'transaction_bloc.dart';

abstract class TransactionEvent {
  const TransactionEvent();
}

class LoadTransactions extends TransactionEvent {}

class AddTransaction extends TransactionEvent {
  final AddTransactionRequestDto request;

  AddTransaction(this.request);
}

class DeleteTransaction extends TransactionEvent {
  final TransactionInfoDto transaction;

  DeleteTransaction(this.transaction);
}
