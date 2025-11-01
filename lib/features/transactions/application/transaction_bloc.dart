import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/features/transactions/domain/transaction_info_dto.dart';

import '../data/transaction_service.dart';
import '../domain/transaction_dto.dart';
import '../domain/transaction_filter.dart';

part 'transaction_event.dart';

part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionService _transactionService;
  List<TransactionInfoDto> _allTransactions = [];
  TransactionFilter _currentFilter = TransactionFilter.empty;

  TransactionBloc(this._transactionService) : super(TransactionInitial()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<FilterTransactions>(_onFilterTransactions);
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
        (result) {
          _allTransactions = result.transactions;
          final filteredTransactions = _applyFilter(_allTransactions);
          emit(TransactionsLoaded(result.id, filteredTransactions));
        },
        (error) => emit(TransactionError(error)),
      );
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  void _onFilterTransactions(
    FilterTransactions event,
    Emitter<TransactionState> emit,
  ) {
    _currentFilter = event.filter;
    final filteredTransactions = _applyFilter(_allTransactions);
    
    if (state is TransactionsLoaded || state is TransactionsFiltered) {
      String portfolioId;
      if (state is TransactionsLoaded) {
        portfolioId = (state as TransactionsLoaded).portfolioId;
      } else {
        portfolioId = (state as TransactionsFiltered).portfolioId;
      }
      
      emit(TransactionsFiltered(
        portfolioId,
        filteredTransactions,
        !_currentFilter.isEmpty,
      ));
    }
  }

  List<TransactionInfoDto> _applyFilter(List<TransactionInfoDto> transactions) {
    if (_currentFilter.isEmpty) {
      return transactions;
    }

    return transactions.where((transaction) {
      // Filter by type
      if (_currentFilter.type != null &&
          transaction.type != _currentFilter.type) {
        return false;
      }

      // Filter by fiat amount range
      final fiatAmount = transaction.fiatAmount.amount.abs();
      if (_currentFilter.minFiatAmount != null &&
          fiatAmount < _currentFilter.minFiatAmount!) {
        return false;
      }
      if (_currentFilter.maxFiatAmount != null &&
          fiatAmount > _currentFilter.maxFiatAmount!) {
        return false;
      }

      // Filter by BTC amount range
      final btcAmount = transaction.btcAmount.abs();
      if (_currentFilter.minBtcAmount != null &&
          btcAmount < _currentFilter.minBtcAmount!) {
        return false;
      }
      if (_currentFilter.maxBtcAmount != null &&
          btcAmount > _currentFilter.maxBtcAmount!) {
        return false;
      }

      // Filter by date range
      if (_currentFilter.startDate != null) {
        final startOfDay = DateTime(
          _currentFilter.startDate!.year,
          _currentFilter.startDate!.month,
          _currentFilter.startDate!.day,
        );
        if (transaction.timestamp.isBefore(startOfDay)) {
          return false;
        }
      }
      if (_currentFilter.endDate != null) {
        final endOfDay = DateTime(
          _currentFilter.endDate!.year,
          _currentFilter.endDate!.month,
          _currentFilter.endDate!.day,
          23,
          59,
          59,
        );
        if (transaction.timestamp.isAfter(endOfDay)) {
          return false;
        }
      }

      // Filter by source
      if (_currentFilter.source != null &&
          _currentFilter.source!.isNotEmpty &&
          _currentFilter.source != 'All Sources') {
        if (transaction.source == null) {
          return false;
        }
        if (transaction.source!.name != _currentFilter.source) {
          return false;
        }
      }

      return true;
    }).toList();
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
