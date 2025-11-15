import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:identity_demo/core/models/fiat_amount_dto.dart';
import 'package:identity_demo/core/models/transaction_source_dto.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/core/services/notification_service.dart';
import 'package:identity_demo/core/utils/dependency_injection.dart';
import 'package:identity_demo/core/widgets/removable_chip.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_bloc.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_event.dart';
import 'package:identity_demo/features/transactions/presentation/transactions_view.dart';
import 'package:identity_demo/features/transactions/presentation/empty_transactions_view.dart';
import 'package:identity_demo/features/dashboard/presentation/wallets/wallet_connection_form.dart';
import 'package:identity_demo/features/dashboard/presentation/exchange/exchange_connection_wizard.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:intl/intl.dart';
import 'package:identity_demo/core/theme/app_theme_extensions.dart';

import '../../../core/widgets/content_wrapper.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/page_wrapper.dart';
import '../application/transaction_bloc.dart';
import '../domain/transaction_info_dto.dart';
import '../domain/transaction_filter.dart';
import '../domain/transaction_type.dart';
import '../domain/sort_option.dart';
import 'add_transaction_form.dart';
import 'sort_bottom_sheet.dart';
import 'filter_bottom_sheet.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final notificationService = getIt<NotificationService>();
  final scaffoldKey = GlobalKey<ScaffoldState>();

  List<TransactionInfoDto> _transactions = [];
  bool _isLoading = false;
  bool _hasActiveFilter = false;

  TransactionFilter _currentFilter = TransactionFilter.empty;
  SortOption _sortOption = SortOption.date;
  SortOrder _sortOrder = SortOrder.descending;

  @override
  void initState() {
    super.initState();
    _isLoading = true;
    context.read<TransactionBloc>().add(LoadTransactions());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Widget viewContent;

    if (_isLoading) {
      viewContent = const LoadingIndicator();
    } else if (_transactions.isEmpty && !_hasActiveFilter) {
      viewContent = EmptyTransactionsView(
        onConnectCryptoWallet: _navigateToConnectWallet,
        onConnectCryptoExchange: _navigateToConnectExchange,
      );
    } else {
      viewContent = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTotalBalanceSection(context),
          if (_transactions.isEmpty && _hasActiveFilter) context.spacing.gapXl,
          if (_transactions.isEmpty && _hasActiveFilter)
            _buildNoResultsMessage(context)
          else
            TransactionsView(transactions: _transactions),
          context.spacing.gapXl,
        ],
      );
    }

    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        final l10n = AppLocalizations.of(context)!;
        if (state is TransactionError) {
          notificationService.error(context, state.message);
        } else if (state is TransactionsLoaded) {
          setState(() {
            _isLoading = false;
            _transactions = state.transactions;
            _hasActiveFilter = !state.filter.isEmpty;
            _currentFilter = state.filter;
            _sortOption = state.sortOption;
            _sortOrder = state.sortOrder;
          });
        } else if (state is TransactionsFiltered) {
          setState(() {
            _isLoading = false;
            _transactions = state.transactions;
            _hasActiveFilter = state.hasActiveFilter;
            _currentFilter = state.filter;
            _sortOption = state.sortOption;
            _sortOrder = state.sortOrder;
          });
        } else if (state is TransactionAdded) {
          notificationService.success(
              context, l10n.transactionAddedSuccess);
          setState(() {
            _isLoading = false;
          });
        } else if (state is TransactionUpdated) {
          notificationService.success(
              context, l10n.transactionUpdatedSuccess);
          setState(() {
            _isLoading = false;
          });
        } else if (state is TransactionDeleted) {
          notificationService.success(
              context, l10n.transactionDeletedSuccess);
          setState(() {
            _isLoading = false;
          });
        }
      },
      child: PageWrapper(
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: Scaffold(
            key: scaffoldKey,
            appBar: AppBar(
              title: Text(l10n.transactions),
              centerTitle: true,
              backgroundColor: Colors.transparent,
            ),
            body: RefreshIndicator(
              onRefresh: () async {
                context.read<TransactionBloc>().add(LoadTransactions());
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: viewContent,
              ),
            ),
            floatingActionButton: FloatingActionButton(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              child: const Icon(Icons.add, size: 30),
              onPressed: () => _onAddTransaction(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTotalBalanceSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final netFiatSpent = _calculateNetFiatSpent();
    final activeFilterCount = _getActiveFilterCount();

    var content = Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.netFiatSpent,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text(
                  netFiatSpent,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
          ],
        ),
        context.spacing.gapMd,
        // Filter and Sort buttons
        Row(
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
        ),
        // Active filter chips
        if (!_currentFilter.isEmpty) ...[
          context.spacing.gapMd,
          Align(
            alignment: Alignment.centerLeft,
            child: _buildActiveFilterChips(context, _currentFilter),
          ),
        ],
      ],
    );
    return content;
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
    if (_currentFilter.startDate != null || _currentFilter.endDate != null)
      count++;
    if (_currentFilter.sourceType != null) count++;
    return count;
  }

  // Build chips for active filters with ability to clear each filter independently
  Widget _buildActiveFilterChips(
      BuildContext context, TransactionFilter filter) {
    final chips = <Widget>[];

    // Transaction types - one chip per type
    if (filter.type != null && filter.type!.isNotEmpty) {
      for (final t in filter.type!) {
        chips.add(RemovableChip(
          label: t.label,
          onDeleted: () {
            final newSet = {...filter.type!}..remove(t);
            final updated = filter.copyWith(
              type: newSet.isEmpty ? null : newSet,
              clearType: newSet.isEmpty,
            );
            context.read<TransactionBloc>().add(FilterTransactions(updated));
          },
        ));
      }
    }

    // Fiat amount min/max
    if (filter.minFiatAmount != null) {
      chips.add(RemovableChip(
        label: 'Fiat ≥ ${filter.minFiatAmount!.toStringAsFixed(0)}',
        onDeleted: () {
          final updated = filter.copyWith(clearMinFiatAmount: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }
    if (filter.maxFiatAmount != null) {
      chips.add(RemovableChip(
        label: 'Fiat ≤ ${filter.maxFiatAmount!.toStringAsFixed(0)}',
        onDeleted: () {
          final updated = filter.copyWith(clearMaxFiatAmount: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }

    // BTC amount min/max
    if (filter.minBtcAmount != null) {
      chips.add(RemovableChip(
        label: 'BTC ≥ ${FormattingService.bitcoinAmount(filter.minBtcAmount!)}',
        onDeleted: () {
          final updated = filter.copyWith(clearMinBtcAmount: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }
    if (filter.maxBtcAmount != null) {
      chips.add(RemovableChip(
        label: 'BTC ≤ ${FormattingService.bitcoinAmount(filter.maxBtcAmount!)}',
        onDeleted: () {
          final updated = filter.copyWith(clearMaxBtcAmount: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }

    // Date range (single chip clears both start and end)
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
          final updated = filter.copyWith(
            clearStartDate: true,
            clearEndDate: true,
          );
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }

    // Source type
    if (filter.sourceType != null) {
      final label = 'Source: ${filter.sourceType!.name}';
      chips.add(RemovableChip(
        label: label,
        onDeleted: () {
          final updated = filter.copyWith(clearSourceType: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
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

  String _calculateNetFiatSpent() {
    double balance = 0.0;
    if (_transactions.isEmpty) {
      return '-';
    }

    for (var transaction in _transactions) {
      if (transaction.type.isReceiveOrBuy) {
        balance += transaction.fiatAmount.amount;
      } else if (transaction.type.isSendOrSell) {
        balance -= transaction.fiatAmount.amount;
      }
    }

    final currency = _transactions.first.fiatAmount.fiatCurrency;
    return FiatAmountDto(amount: balance, fiatCurrency: currency).toString();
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
          context.read<TransactionBloc>().add(SortTransactions(option, order));
        },
      ),
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheet(
        currentFilter: _currentFilter,
        onFilterApplied: (filter) {
          context.read<TransactionBloc>().add(FilterTransactions(filter));
        },
        onFilterReset: () {
          context.read<TransactionBloc>().add(
                FilterTransactions(TransactionFilter.empty),
              );
        },
      ),
    );
  }

  Widget _buildNoResultsMessage(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ContentWrapper(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.filter_alt_off,
              size: 64,
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withAlpha((0.5 * 255).round()),
            ),
            context.spacing.gapLg,
            Text(
              l10n.noTransactionsMatchFilters,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              textAlign: TextAlign.center,
            ),
            context.spacing.gapSm,
            Text(
              l10n.tryAdjustingFilters,
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToConnectWallet() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConnectWalletForm(
          onSubmit: (address, name, emoji, color) {
            context.read<PortfolioBloc>().add(
                  ConnectWallet(
                    address,
                    name,
                    emoji,
                    FormattingService.colorToHex(color),
                  ),
                );
            Navigator.pop(context);
            context.read<TransactionBloc>().add(LoadTransactions());
          },
        ),
      ),
    );
  }

  void _navigateToConnectExchange() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ExchangeConnectionWizard(
        onConnect: (exchangeType, apiKey, secret) {
          context.read<ExchangeBloc>().add(
                ConnectExchange(
                  cryptoExchangeId: exchangeType,
                  apiKey: apiKey,
                  secret: secret,
                ),
              );
          Navigator.pop(context);
          context.read<TransactionBloc>().add(LoadTransactions());
        },
      ),
    );
  }

  void _onAddTransaction(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddTransactionForm()),
    );
  }
}
