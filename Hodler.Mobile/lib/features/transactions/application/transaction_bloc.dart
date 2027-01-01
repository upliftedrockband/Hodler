import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/features/transactions/domain/transaction_error_keys.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';

import '../data/transaction_service.dart';
import '../domain/sort_option.dart';
import '../domain/transaction_dto.dart';
import '../domain/transaction_filter.dart';

part 'transaction_event.dart';
part 'transaction_state.dart';

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final TransactionService _transactionService;
  List<TransactionInfoDto> _allTransactions = [];
  TransactionFilter _currentFilter = TransactionFilter.empty;
  SortOption _currentSortOption = SortOption.date;
  SortOrder _currentSortOrder = SortOrder.descending;
  String? _portfolioId;
  double _netBtc = 0;
  double? _netFiatAmount;

  TransactionBloc(this._transactionService) : super(TransactionInitial()) {
    on<LoadTransactions>(_onLoadTransactions);
    on<FilterTransactions>(_onFilterTransactions);
    on<LoadYearTransactions>(_onLoadYearTransactions);
    on<AddTransaction>(_onAddTransaction);
    on<UpdateTransaction>(_onUpdateTransaction);
    on<UpdateTransactionNote>(_onUpdateTransactionNote);
    on<DeleteTransaction>(_onDeleteTransaction);
    on<SortTransactions>(_onSortTransactions);
    on<ExportTransactions>(_onExportTransactions);
  }

  Future<void> _onLoadTransactions(
    LoadTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    _currentFilter = TransactionFilter.empty;
    _currentSortOption = SortOption.date;
    _currentSortOrder = SortOrder.descending;

    if (!event.forceReload &&
        _allTransactions.isNotEmpty &&
        _portfolioId != null) {
      // Emit from cache without API call — preserves data during offline
      final sorted = _applySort(List.from(_allTransactions));
      emit(
        TransactionsLoaded(
          _portfolioId!,
          sorted,
          _currentFilter,
          _currentSortOption,
          _currentSortOrder,
          netBtc: _netBtc,
          netFiatAmount: _netFiatAmount,
        ),
      );
      return;
    }

    emit(TransactionLoading());
    try {
      final response = await _transactionService.getPortfolioTransactions();
      response.fold((result) {
        _allTransactions = result.transactions;
        _portfolioId = result.id;
        _netBtc = result.netBtc;
        _netFiatAmount = result.netFiatAmount?.amount;
        final sorted = _applySort(List.from(_allTransactions));
        emit(
          TransactionsLoaded(
            _portfolioId!,
            sorted,
            _currentFilter,
            _currentSortOption,
            _currentSortOrder,
            netBtc: result.netBtc,
            netFiatAmount: result.netFiatAmount?.amount,
          ),
        );
      }, (error) => emit(TransactionError(error)));
    } catch (e) {
      if (!event.forceReload &&
          _allTransactions.isNotEmpty &&
          _portfolioId != null) {
        final sorted = _applySort(List.from(_allTransactions));
        emit(
          TransactionsLoaded(
            _portfolioId!,
            sorted,
            _currentFilter,
            _currentSortOption,
            _currentSortOrder,
            netBtc: _netBtc,
            netFiatAmount: _netFiatAmount,
          ),
        );
      } else {
        emit(TransactionError(e.toString()));
      }
    }
  }

  Future<void> _onLoadYearTransactions(
    LoadYearTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    if (_allTransactions.isEmpty) {
      emit(TransactionLoading());
      try {
        final response = await _transactionService.getPortfolioTransactions();
        response.fold(
          (result) {
            _allTransactions = result.transactions;
            _portfolioId = result.id;
          },
          (error) {
            emit(TransactionError(error));
            return;
          },
        );
      } catch (e) {
        emit(TransactionError(e.toString()));
        return;
      }
    }
    final filtered = _allTransactions
        .where((t) => t.timestamp.year == event.year)
        .toList();
    final sorted = _applySort(filtered);
    if (_portfolioId == null) {
      emit(TransactionError('Portfolio id unknown'));
      return;
    }
    emit(
      TransactionsLoaded(
        _portfolioId!,
        sorted,
        TransactionFilter.empty,
        _currentSortOption,
        _currentSortOrder,
      ),
    );
  }

  void _onFilterTransactions(
    FilterTransactions event,
    Emitter<TransactionState> emit,
  ) {
    _currentFilter = event.filter;
    if (_portfolioId == null || _allTransactions.isEmpty) {
      return;
    }
    final filtered = _applyFilter(_allTransactions);
    final sorted = _applySort(filtered);
    emit(
      TransactionsFiltered(
        _portfolioId!,
        sorted,
        !_currentFilter.isEmpty,
        _currentFilter,
        _currentSortOption,
        _currentSortOrder,
      ),
    );
  }

  Future<void> _onAddTransaction(
    AddTransaction event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      var result = await _transactionService.addTransaction(event.request);
      result.fold((success) {
        if (success) {
          emit(TransactionAdded());
          add(LoadTransactions(forceReload: true));
        } else {
          emit(TransactionError(TransactionErrorKeys.failed));
        }
      }, (error) => emit(TransactionError(error)));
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
      result.fold((success) {
        if (success) {
          emit(TransactionUpdated());
          add(LoadTransactions(forceReload: true));
        } else {
          emit(TransactionError(TransactionErrorKeys.failed));
        }
      }, (error) => emit(TransactionError(error)));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onUpdateTransactionNote(
    UpdateTransactionNote event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      final result = await _transactionService.updateTransactionNote(
        event.transactionId,
        event.note,
      );
      result.fold((success) {
        if (success) {
          emit(TransactionUpdated());
          add(LoadTransactions(forceReload: true));
        } else {
          emit(TransactionError(TransactionErrorKeys.failed));
        }
      }, (error) => emit(TransactionError(error)));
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
      add(LoadTransactions(forceReload: true));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onExportTransactions(
    ExportTransactions event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      final result = await _transactionService.exportTransactionsCsv();
      result.fold(
        (bytes) => emit(TransactionsExported(bytes)),
        (error) => emit(TransactionError(error)),
      );
    } catch (_) {
      emit(TransactionError(TransactionErrorKeys.exportFailed));
    }
  }

  void _onSortTransactions(
    SortTransactions event,
    Emitter<TransactionState> emit,
  ) {
    _currentSortOption = event.option;
    _currentSortOrder = event.order;
    final filtered = _applyFilter(_allTransactions);
    final sorted = _applySort(filtered);
    if (_portfolioId == null) {
      emit(TransactionError('Portfolio id unknown'));
      return;
    }
    if (_currentFilter.isEmpty) {
      emit(
        TransactionsLoaded(
          _portfolioId!,
          sorted,
          _currentFilter,
          _currentSortOption,
          _currentSortOrder,
        ),
      );
    } else {
      emit(
        TransactionsFiltered(
          _portfolioId!,
          sorted,
          !_currentFilter.isEmpty,
          _currentFilter,
          _currentSortOption,
          _currentSortOrder,
        ),
      );
    }
  }

  List<TransactionInfoDto> _applyFilter(List<TransactionInfoDto> transactions) {
    if (_currentFilter.isEmpty) {
      return transactions;
    }
    return transactions.where((transaction) {
      if (_currentFilter.type != null &&
          !_currentFilter.type!.contains(transaction.type)) {
        return false;
      }
      final fiatAmount = transaction.fiatAmount.amount.abs();
      if (_currentFilter.minFiatAmount != null &&
          fiatAmount < _currentFilter.minFiatAmount!) {
        return false;
      }
      if (_currentFilter.maxFiatAmount != null &&
          fiatAmount > _currentFilter.maxFiatAmount!) {
        return false;
      }
      final btcAmount = transaction.btcAmount.abs();
      if (_currentFilter.minBtcAmount != null &&
          btcAmount < _currentFilter.minBtcAmount!) {
        return false;
      }
      if (_currentFilter.maxBtcAmount != null &&
          btcAmount > _currentFilter.maxBtcAmount!) {
        return false;
      }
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
      if (_currentFilter.sourceType != null) {
        if (transaction.source == null) {
          return false;
        }
        if (transaction.source!.type != _currentFilter.sourceType) {
          return false;
        }
      }
      if (_currentFilter.sourceIdentifier != null) {
        if (transaction.source == null) {
          return false;
        }
        if (transaction.source!.identifier != _currentFilter.sourceIdentifier) {
          return false;
        }
      }

      if (_currentFilter.searchQuery != null &&
          _currentFilter.searchQuery!.isNotEmpty) {
        final q = _currentFilter.searchQuery!.toLowerCase();
        if (!transaction.id.toLowerCase().contains(q) &&
            !transaction.btcAmount.toString().toLowerCase().contains(q) &&
            !transaction.fiatAmount.toString().toLowerCase().contains(q) &&
            !transaction.fiatAmount.fiatCurrency.longName
                .toString()
                .toLowerCase()
                .contains(q) &&
            !(transaction.source?.name?.toLowerCase().contains(q) ?? false) &&
            !(transaction.source?.identifier?.toLowerCase().contains(q) ??
                false)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  List<TransactionInfoDto> _applySort(List<TransactionInfoDto> transactions) {
    final list = List<TransactionInfoDto>.of(transactions);
    switch (_currentSortOption) {
      case SortOption.date:
        list.sort((a, b) {
          final comparison = a.timestamp.compareTo(b.timestamp);
          return _currentSortOrder == SortOrder.descending
              ? -comparison
              : comparison;
        });
        break;
      case SortOption.fiatAmount:
        list.sort((a, b) {
          final comparison = a.fiatAmount.amount.abs().compareTo(
            b.fiatAmount.amount.abs(),
          );
          return _currentSortOrder == SortOrder.descending
              ? -comparison
              : comparison;
        });
        break;
      case SortOption.btcAmount:
        list.sort((a, b) {
          final comparison = a.btcAmount.abs().compareTo(b.btcAmount.abs());
          return _currentSortOrder == SortOrder.descending
              ? -comparison
              : comparison;
        });
        break;
      case SortOption.marketPrice:
        list.sort((a, b) {
          final comparison = a.marketPrice.amount.compareTo(
            b.marketPrice.amount,
          );
          return _currentSortOrder == SortOrder.descending
              ? -comparison
              : comparison;
        });
        break;
    }
    return list;
  }
}
