part of 'transaction_bloc.dart';

abstract class TransactionEvent {
  const TransactionEvent();
}

class LoadTransactions extends TransactionEvent {
  final bool forceReload;
  const LoadTransactions({this.forceReload = false});
}

class LoadYearTransactions extends TransactionEvent {
  final int year;

  const LoadYearTransactions(this.year);
}

class FilterTransactions extends TransactionEvent {
  final TransactionFilter filter;

  FilterTransactions(this.filter);
}

class AddTransaction extends TransactionEvent {
  final AddTransactionRequestDto request;

  AddTransaction(this.request);
}

class UpdateTransaction extends TransactionEvent {
  final String transactionId;
  final ModifyTransactionRequestDto request;

  UpdateTransaction(this.transactionId, this.request);
}

/// Updates only the note of a transaction, used for read-only on-chain wallet rows.
class UpdateTransactionNote extends TransactionEvent {
  final String transactionId;
  final String? note;

  UpdateTransactionNote(this.transactionId, this.note);
}

class DeleteTransaction extends TransactionEvent {
  final TransactionInfoDto transaction;

  DeleteTransaction(this.transaction);
}

class SortTransactions extends TransactionEvent {
  final SortOption option;
  final SortOrder order;

  SortTransactions(this.option, this.order);
}

class ExportTransactions extends TransactionEvent {
  const ExportTransactions();
}
