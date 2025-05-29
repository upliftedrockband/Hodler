import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/features/transactions/domain/transaction_info_dto.dart';

import '../data/transaction_service.dart';
import '../domain/transaction_dto.dart';

part 'transaction_event.dart';

part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionService _transactionService;

  TransactionBloc(this._transactionService) : super(TransactionInitial()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<AddTransaction>(_onAddTransaction);
    on<UpdateTransaction>(_onUpdateTransaction);
    on<DeleteTransaction>(_onDeleteTransaction);
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    emit(TransactionLoading());
    try {
      final response = await _transactionService.getPortfolioTransactions();

      response.fold(
        (result) => emit(TransactionsLoaded(result.id, result.transactions)),
        (error) => emit(TransactionError(error)),
      );
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onAddTransaction(
    AddTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      var result = await _transactionService.addTransaction(event.request);

      result.fold(
        (success) {
          if (success) {
            emit(TransactionAdded());
            add(LoadTransactions());
          } else {
            emit(TransactionError('Failed to add transaction'));
          }
        },
        (error) => emit(TransactionError(error)),
      );
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onUpdateTransaction(
    UpdateTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      var result = await _transactionService.updateTransaction(
        event.transactionId,
        event.request,
      );

      result.fold(
        (success) {
          if (success) {
            emit(TransactionUpdated());
            add(LoadTransactions());
          } else {
            emit(TransactionError('Failed to update transaction'));
          }
        },
        (error) => emit(TransactionError(error)),
      );
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onDeleteTransaction(
    DeleteTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      await _transactionService.deleteTransaction(event.transaction.id);

      add(LoadTransactions());
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }
}
