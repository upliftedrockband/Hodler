import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/removable_chip.dart';
import 'package:hodler/features/dashboard/application/exchange/exchange_bloc.dart';
import 'package:hodler/features/dashboard/application/exchange/exchange_event.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:hodler/features/dashboard/presentation/exchange/exchange_connection_wizard.dart';
import 'package:hodler/features/dashboard/presentation/wallets/wallet_connection_form.dart';
import 'package:hodler/features/transactions/presentation/empty_transactions_view.dart';
import 'package:hodler/features/transactions/presentation/transactions_view.dart';
import 'package:hodler/features/settings/presentation/pages/restore_portfolio_page.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/content_wrapper.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../application/transaction_bloc.dart';
import '../domain/sort_option.dart';
import '../domain/transaction_filter.dart';
import '../domain/transaction_info_dto.dart';
import '../domain/transaction_type.dart';
import 'add_transaction_form.dart';
import 'filter_bottom_sheet.dart';
import 'sort_bottom_sheet.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage>
    {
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
  void dispose() {
    super.dispose();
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
          onRestoreFromBackup: _navigateToRestoreBackup,
        );
    } else {
      viewContent = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTotalBalanceSection(context),
          if (_transactions.isEmpty && _hasActiveFilter)
            context.spacing.gapXl,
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
          notificationService.success(context, l10n.transactionAdded);
          setState(() => _isLoading = false);
        } else if (state is TransactionUpdated) {
          notificationService.success(context, l10n.transactionUpdated);
          setState(() => _isLoading = false);
        } else if (state is TransactionDeleted) {
          notificationService.success(context, l10n.transactionDeleted);
          setState(() => _isLoading = false);
        }
      },
      child: Scaffold(
        key: scaffoldKey,
        appBar: AppBar(
          title: Text(l10n.transactions),
          centerTitle: true,
        ),
        body: RefreshIndicator(
          onRefresh: () async {
            context.read<TransactionBloc>().add(LoadTransactions());
          },
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 800),
              child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: viewContent,
            ),
            ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddTransactionForm()),
          ),
          child: const Icon(Icons.add_rounded),
        ),
      ),
    );
  }

  Widget _buildTotalBalanceSection(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final netFiatSpent = _calculateNetFiatSpent();
    final activeFilterCount = _getActiveFilterCount();

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: context.glassCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.netFiatSpent, style: context.theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(netFiatSpent,
              style: context.theme.textTheme.displayLarge?.copyWith(fontSize: 28)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon: Icons.filter_list,
                  label: activeFilterCount > 0
                      ? l10n.filterWithCount(activeFilterCount)
                      : l10n.filter,
                  onTap: () => _showFilterBottomSheet(context),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildActionButton(
                  icon: Icons.swap_vert,
                  label: l10n.sort,
                  onTap: () => _showSortBottomSheet(context),
                ),
              ),
            ],
          ),
          if (!_currentFilter.isEmpty) ...[
            const SizedBox(height: 12),
            _buildActiveFilterChips(context, _currentFilter),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: context.theme.colorScheme.surface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppThemes.primary.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: AppThemes.primary),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      color: AppThemes.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13)),
            ],
          ),
        ),
      ),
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
    if (_currentFilter.startDate != null || _currentFilter.endDate != null) count++;
    return count;
  }

  Widget _buildActiveFilterChips(
      BuildContext context, TransactionFilter filter) {
    final chips = <Widget>[];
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
    if (filter.startDate != null || filter.endDate != null) {
      final df = DateFormat.Md().add_y();
      final start = filter.startDate != null ? df.format(filter.startDate!) : '';
      final end = filter.endDate != null ? df.format(filter.endDate!) : '';
      final label = (start.isNotEmpty && end.isNotEmpty)
          ? 'Date: $start - $end'
          : start.isNotEmpty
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
    if (filter.sourceType != null) {
      chips.add(RemovableChip(
        label: 'Source: ${filter.sourceType!.name}',
        onDeleted: () {
          final updated = filter.copyWith(clearSourceType: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }
    if (chips.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 8, runSpacing: 8, children: chips);
  }

  String _calculateNetFiatSpent() {
    double balance = 0.0;
    if (_transactions.isEmpty) return '-';
    for (var t in _transactions) {
      if (t.type.isReceiveOrBuy) balance += t.fiatAmount.amount;
      else if (t.type.isSendOrSell) balance -= t.fiatAmount.amount;
    }
    final currency = _transactions.first.fiatAmount.fiatCurrency;
    return FiatAmountDto(amount: balance, fiatCurrency: currency).toString();
  }

  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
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
      barrierColor: Colors.black54,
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
          children: [
            Icon(Icons.filter_alt_off, size: 64,
                color: AppThemes.primary.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            Text(l10n.noTransactionsMatchFilters,
                style: context.theme.textTheme.titleMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(l10n.tryAdjustingFilters,
                style: context.theme.textTheme.bodyMedium,
                textAlign: TextAlign.center),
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
                  ConnectWallet(address, name, emoji,
                      FormattingService.colorToHex(color)),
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
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) => ExchangeConnectionWizard(
        onConnect: (exchangeType, apiKey, secret) {
          context.read<ExchangeBloc>().add(
                ConnectExchange(
                    cryptoExchangeId: exchangeType,
                    apiKey: apiKey,
                    secret: secret),
              );
          Navigator.pop(context);
          context.read<TransactionBloc>().add(LoadTransactions());
        },
      ),
    );
  }

  void _navigateToRestoreBackup() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RestorePortfolioPage()),
    );
  }

}