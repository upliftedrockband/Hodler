part of 'transaction_bloc.dart';

abstract class TransactionEvent {}

class LoadTransactions extends TransactionEvent {}

class AddTransaction extends TransactionEvent {
  final AddTransactionRequestDto request;

  AddTransaction(this.request);
}

class UpdateTransaction extends TransactionEvent {
  final String transactionId;
  final ModifyTransactionRequestDto request;

  UpdateTransaction(this.transactionId, this.request);
}

class DeleteTransaction extends TransactionEvent {
  final TransactionInfoDto transaction;

  DeleteTransaction(this.transaction);
}
