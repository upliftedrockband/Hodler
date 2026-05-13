import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/extensions/transaction_type_extensions.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/core/widgets/removable_chip.dart';
import 'package:hodler/core/widgets/section_header.dart';
import 'package:hodler/core/widgets/sort_bottom_sheet.dart';
import 'package:hodler/features/exchange/domain/exchange_data.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/data/transaction_service.dart';
import 'package:hodler/features/transactions/domain/sort_option.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/add_transaction_form.dart';
import 'package:hodler/features/transactions/presentation/transaction_details_page.dart';
import 'package:hodler/features/transactions/presentation/transactions_filter_bottom_sheet.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ExchangeDetailsPage extends StatefulWidget {
  final ExchangeDto exchange;

  const ExchangeDetailsPage({super.key, required this.exchange});

  @override
  State<ExchangeDetailsPage> createState() => _ExchangeDetailsPageState();
}

class _ExchangeDetailsPageState extends State<ExchangeDetailsPage> {
  final _transactionService = getIt<TransactionService>();
  final _notificationService = getIt<NotificationService>();

  List<TransactionInfoDto> _allTransactions = [];
  List<TransactionInfoDto> _exchangeTransactions = [];
  bool _isLoading = true;
  TransactionFilter _currentFilter = TransactionFilter.empty;
  SortOption _sortOption = SortOption.date;
  SortOrder _sortOrder = SortOrder.descending;
  bool _hasActiveFilter = false;

  String get _exchangeSourceId =>
      widget.exchange.cryptoExchangeId.index.toString();

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() => _isLoading = true);
    final result = await _transactionService.getPortfolioTransactions();
    result.fold(
      (dto) {
        _allTransactions = dto.transactions;
        _applyAllFilters();
      },
      (error) {
        _notificationService.error(context, error);
      },
    );
    if (mounted) setState(() => _isLoading = false);
  }

  void _applyAllFilters() {
    var filtered = _allTransactions.where((tx) {
      return tx.source != null &&
          tx.source!.type == TransactionSourceType.cryptoExchange &&
          tx.source!.identifier == _exchangeSourceId;
    }).toList();

    if (!_currentFilter.isEmpty) {
      filtered = _applyUserFilter(filtered);
      _hasActiveFilter = true;
    } else {
      _hasActiveFilter = false;
    }

    _exchangeTransactions = _applySort(filtered);
    if (mounted) setState(() {});
  }

  List<TransactionInfoDto> _applyUserFilter(
      List<TransactionInfoDto> transactions) {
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
        if (transaction.source == null ||
            transaction.source!.type != _currentFilter.sourceType) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  List<TransactionInfoDto> _applySort(List<TransactionInfoDto> transactions) {
    final list = List<TransactionInfoDto>.of(transactions);
    switch (_sortOption) {
      case SortOption.date:
        list.sort((a, b) {
          final comparison = a.timestamp.compareTo(b.timestamp);
          return _sortOrder == SortOrder.descending ? -comparison : comparison;
        });
        break;
      case SortOption.fiatAmount:
        list.sort((a, b) {
          final comparison =
              a.fiatAmount.amount.abs().compareTo(b.fiatAmount.amount.abs());
          return _sortOrder == SortOrder.descending ? -comparison : comparison;
        });
        break;
      case SortOption.btcAmount:
        list.sort((a, b) {
          final comparison = a.btcAmount.abs().compareTo(b.btcAmount.abs());
          return _sortOrder == SortOrder.descending ? -comparison : comparison;
        });
        break;
      case SortOption.marketPrice:
        list.sort((a, b) {
          final comparison =
              a.marketPrice.amount.compareTo(b.marketPrice.amount);
          return _sortOrder == SortOrder.descending ? -comparison : comparison;
        });
        break;
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is TransactionAdded) {
          _notificationService.success(context, l10n.transactionAdded);
          _loadTransactions();
        } else if (state is TransactionUpdated) {
          _notificationService.success(context, l10n.transactionUpdated);
          _loadTransactions();
        } else if (state is TransactionDeleted) {
          _notificationService.success(context, l10n.transactionDeleted);
          _loadTransactions();
        } else if (state is TransactionError) {
          _notificationService.error(context, state.message);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.exchange.name),
          centerTitle: true,
        ),
        body: RefreshIndicator(
          onRefresh: _loadTransactions,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildExchangeSummary(context),
                  const SizedBox(height: 24),
                  _buildTransactionsSection(context),
                ],
              ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: Theme.of(context).colorScheme.secondary,
          child: const Icon(Icons.add, size: 30),
          onPressed: () => _onAddTransaction(context),
        ),
      ),
    );
  }

  Widget _buildExchangeSummary(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context);
    final exchangeInfo =
        ExchangeData.getExchangeById(widget.exchange.cryptoExchangeId);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (exchangeInfo != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      exchangeInfo.logoPath,
                      width: 48,
                      height: 48,
                      errorBuilder: (context, error, stackTrace) =>
                          _buildExchangeIconPlaceholder(context),
                    ),
                  )
                else
                  _buildExchangeIconPlaceholder(context),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    '${l10n.name}: ${widget.exchange.name}',
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              '${l10n.connected}: ${FormattingService.formatDate(widget.exchange.connectedSince, locale)}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 4),
            Text(
              widget.exchange.lastSynced != null
                  ? '${l10n.lastSynced}: ${FormattingService.formatDateTime(widget.exchange.lastSynced!, locale)}'
                  : '${l10n.lastSynced}: ${l10n.notSyncedYet}',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildExchangeIconPlaceholder(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.tertiary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Icon(Icons.account_balance),
    );
  }

  Widget _buildTransactionsSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_isLoading) {
      return const LoadingIndicator();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: l10n.recentTransactions,
          icon: Icons.swap_horiz,
        ),
        const SizedBox(height: 8),
        _buildNetFiatSpent(context),
        const SizedBox(height: 12),
        _buildFilterSortRow(context),
        if (_hasActiveFilter) ...[
          const SizedBox(height: 12),
          _buildActiveFilterChips(context),
        ],
        const SizedBox(height: 12),
        if (_exchangeTransactions.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Text(
                _hasActiveFilter
                    ? l10n.noTransactionsMatchFilters
                    : l10n.noTransactions,
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          _buildTransactionsList(),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildNetFiatSpent(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    double balance = 0.0;
    for (var tx in _exchangeTransactions) {
      if (tx.type.isReceiveOrBuy) {
        balance += tx.fiatAmount.amount;
      } else if (tx.type.isSendOrSell) {
        balance -= tx.fiatAmount.amount;
      }
    }
    final netFiat = _exchangeTransactions.isEmpty
        ? '-'
        : FiatAmountDto(
                amount: balance,
                fiatCurrency:
                    _exchangeTransactions.first.fiatAmount.fiatCurrency)
            .toString();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.netFiatSpent, style: Theme.of(context).textTheme.labelLarge),
            Text(netFiat, style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterSortRow(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final activeFilterCount = _getActiveFilterCount();
    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _showFilterBottomSheet(context),
            icon: Icon(
              Icons.filter_list,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            label: Text(
              activeFilterCount > 0
                  ? l10n.filterWithCount(activeFilterCount)
                  : l10n.filter,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surface,
              padding: Theme.of(context).insets.xl,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.radii.md),
              ),
            ),
          ),
        ),
        context.spacing.gapWSm,
        Expanded(
          child: FilledButton.icon(
            onPressed: () => _showSortBottomSheet(context),
            icon: Icon(
              Icons.swap_vert,
              size: 20,
              color: Theme.of(context).colorScheme.primary,
            ),
            label: Text(l10n.sort,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    )),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.surface,
              padding: Theme.of(context).insets.xl,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(context.radii.md),
              ),
            ),
          ),
        ),
      ],
    );
  }

  int _getActiveFilterCount() {
    int count = 0;
    if (_currentFilter.type != null && _currentFilter.type!.isNotEmpty) {
      count += _currentFilter.type!.length;
    }
    if (_currentFilter.minFiatAmount != null) count++;
    if (_currentFilter.maxFiatAmount != null) count++;
    if (_currentFilter.minBtcAmount != null) count++;
    if (_currentFilter.maxBtcAmount != null) count++;
    if (_currentFilter.sourceType != null) count++;
    if (_currentFilter.startDate != null || _currentFilter.endDate != null) {
      count++;
    }
    return count;
  }

  Widget _buildActiveFilterChips(BuildContext context) {
    final chips = <Widget>[];
    final filter = _currentFilter;
    if (filter.type != null && filter.type!.isNotEmpty) {
      for (final t in filter.type!) {
        chips.add(RemovableChip(
          label: t.label,
          onDeleted: () {
            final newSet = {...filter.type!}..remove(t);
            setState(() {
              _currentFilter = _currentFilter.copyWith(
                type: newSet.isEmpty ? null : newSet,
                clearType: newSet.isEmpty,
              );
            });
            _applyAllFilters();
          },
        ));
      }
    }
    if (filter.minFiatAmount != null) {
      chips.add(RemovableChip(
        label: 'Fiat ≥ ${filter.minFiatAmount!.toStringAsFixed(0)}',
        onDeleted: () {
          setState(() {
            _currentFilter = _currentFilter.copyWith(clearMinFiatAmount: true);
          });
          _applyAllFilters();
        },
      ));
    }
    if (filter.maxFiatAmount != null) {
      chips.add(RemovableChip(
        label: 'Fiat ≤ ${filter.maxFiatAmount!.toStringAsFixed(0)}',
        onDeleted: () {
          setState(() {
            _currentFilter = _currentFilter.copyWith(clearMaxFiatAmount: true);
          });
          _applyAllFilters();
        },
      ));
    }
    if (filter.minBtcAmount != null) {
      chips.add(RemovableChip(
        label:
            'BTC ≥ ${FormattingService.bitcoinAmount(filter.minBtcAmount!)}',
        onDeleted: () {
          setState(() {
            _currentFilter = _currentFilter.copyWith(clearMinBtcAmount: true);
          });
          _applyAllFilters();
        },
      ));
    }
    if (filter.maxBtcAmount != null) {
      chips.add(RemovableChip(
        label:
            'BTC ≤ ${FormattingService.bitcoinAmount(filter.maxBtcAmount!)}',
        onDeleted: () {
          setState(() {
            _currentFilter = _currentFilter.copyWith(clearMaxBtcAmount: true);
          });
          _applyAllFilters();
        },
      ));
    }
    if (filter.startDate != null || filter.endDate != null) {
      final df = DateFormat.Md().add_y();
      final start =
          filter.startDate != null ? df.format(filter.startDate!) : '';
      final end = filter.endDate != null ? df.format(filter.endDate!) : '';
      final label = (start.isNotEmpty && end.isNotEmpty)
          ? 'Date: $start - $end'
          : (start.isNotEmpty)
              ? 'Date: since $start'
              : 'Date: until $end';
      chips.add(RemovableChip(
        label: label,
        onDeleted: () {
          setState(() {
            _currentFilter = _currentFilter.copyWith(
              clearStartDate: true,
              clearEndDate: true,
            );
          });
          _applyAllFilters();
        },
      ));
    }
    if (filter.sourceType != null) {
      chips.add(RemovableChip(
        label: 'Source: ${filter.sourceType!.name}',
        onDeleted: () {
          setState(() {
            _currentFilter = _currentFilter.copyWith(clearSourceType: true);
          });
          _applyAllFilters();
        },
      ));
    }
    if (chips.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: chips,
    );
  }

  Widget _buildTransactionsList() {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _exchangeTransactions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, i) {
        final tx = _exchangeTransactions[i];
        return _buildTransactionCard(context, tx);
      },
    );
  }

  Widget _buildTransactionCard(BuildContext context, TransactionInfoDto tx) {
    final theme = Theme.of(context);
    final typeStyle = tx.type.getStyle(context);
    return Dismissible(
      key: Key('${tx.id}_${tx.timestamp.toIso8601String()}'),
      background: Container(
        color: theme.colorScheme.error,
        alignment: Alignment.centerLeft,
        child: const Padding(
          padding: EdgeInsets.only(left: 20),
          child: Icon(Icons.delete, color: Colors.white),
        ),
      ),
      secondaryBackground: Container(
        color: theme.colorScheme.primary,
        alignment: Alignment.centerRight,
        child: const Padding(
          padding: EdgeInsets.only(right: 20),
          child: Icon(Icons.edit, color: Colors.white),
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          return await _confirmDelete(context, tx);
        } else if (direction == DismissDirection.endToStart) {
          _navigateToEdit(context, tx);
          return false;
        }
        return false;
      },
      child: GestureDetector(
        onTap: () => _navigateToDetails(context, tx),
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.colorScheme.surface, width: 2),
          ),
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: typeStyle.color.withValues(alpha: 0.15),
                    child: Icon(typeStyle.icon, color: typeStyle.color, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(tx.type.label, style: theme.textTheme.bodyLarge),
                      Text(
                        '${AppLocalizations.of(context)!.fiatPrice}: ${tx.marketPrice}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${tx.btcAmount} ₿',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: typeStyle.color,
                    ),
                  ),
                  Text(
                    DateFormat('yyyy-MM-dd HH:mm').format(tx.timestamp),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToDetails(BuildContext context, TransactionInfoDto tx) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransactionDetailsPage(transaction: tx),
      ),
    );
  }

  void _navigateToEdit(BuildContext context, TransactionInfoDto tx) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTransactionForm(transaction: tx),
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context, TransactionInfoDto tx) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.confirmDeletion),
        content: Text(l10n.confirmDeleteTransaction),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<TransactionBloc>().add(DeleteTransaction(tx));
    }
    return confirmed ?? false;
  }

  void _onAddTransaction(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddTransactionForm(
          initialExchangeId: widget.exchange.cryptoExchangeId,
          initialSourceType: TransactionSourceType.cryptoExchange,
        ),
      ),
    );
  }

  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SortBottomSheet(
        currentSortOption: _sortOption,
        currentSortOrder: _sortOrder,
        onSortChanged: (option, order) {
          setState(() {
            _sortOption = option;
            _sortOrder = order;
          });
          _applyAllFilters();
        },
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TransactionsFilterBottomSheet(
        currentFilter: _currentFilter,
        onFilterApplied: (filter) {
          setState(() {
            _currentFilter = filter;
          });
          _applyAllFilters();
        },
        onFilterReset: () {
          setState(() {
            _currentFilter = TransactionFilter.empty;
          });
          _applyAllFilters();
        },
      ),
    );
  }
}
