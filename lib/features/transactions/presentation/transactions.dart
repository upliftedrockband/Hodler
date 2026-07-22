import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';
import 'package:hodler/core/widgets/removable_chip.dart';
import 'package:hodler/core/widgets/sort_bottom_sheet.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/exchange/application/exchange_event.dart';
import 'package:hodler/features/exchange/presentation/exchange_connection_wizard.dart';
import 'package:hodler/features/settings/presentation/pages/restore_portfolio_page.dart';
import 'package:hodler/features/transactions/presentation/empty_transactions_view.dart';
import 'package:hodler/features/transactions/presentation/transaction_ledger.dart';
import 'package:hodler/features/transactions/presentation/transaction_row.dart';
import 'package:hodler/features/transactions/presentation/transactions_filter_bottom_sheet.dart';
import 'package:hodler/features/wallets/presentation/wallet_connection_form.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/loading_indicator.dart';
import '../application/transaction_bloc.dart';
import '../domain/sort_option.dart';
import '../domain/transaction_filter.dart';
import '../domain/transaction_info_dto.dart';
import '../domain/transaction_type.dart';
import 'add_transaction_form.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final notificationService = getIt<NotificationService>();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  List<TransactionInfoDto> _transactions = [];
  List<TransactionInfoDto> _allTransactions = [];
  bool _isLoading = false;
  bool _hasActiveFilter = false;
  TransactionFilter _currentFilter = TransactionFilter.empty;
  TransactionType? _quickFilterType;
  SortOption _sortOption = SortOption.date;
  SortOrder _sortOrder = SortOrder.descending;

  double _apiNetBtc = 0;
  double? _apiNetFiat;
  final Map<TransactionType?, int> _cachedFilterCounts = {};
  List<Widget>? _cachedFilterChips;

  final _searchController = TextEditingController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _isLoading = true;
    _searchController.addListener(_onSearchChanged);
    context.read<TransactionBloc>().add(LoadTransactions());
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      final f = _currentFilter;
      final text = _searchController.text;
      context.read<TransactionBloc>().add(FilterTransactions(f.copyWith(
            searchQuery: text.isEmpty ? null : text,
            clearSearchQuery: text.isEmpty,
          )));
    });
  }

  void _onQuickFilterTap(TransactionType? type) {
    setState(() => _quickFilterType = type);
    final f = _currentFilter;
    context.read<TransactionBloc>().add(FilterTransactions(f.copyWith(
          type: type != null ? {type} : null,
          clearType: type == null,
        )));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outline = cs.outline;
    final surfaceColor =
        isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight;

    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        final l10n = AppLocalizations.of(context)!;
        if (state is TransactionError) {
          notificationService.error(context, state.message);
          setState(() => _isLoading = false);
        } else if (state is TransactionsLoaded) {
          setState(() {
            _isLoading = false;
            _transactions = state.transactions;
            if (state.filter.isEmpty) {
              _allTransactions = state.transactions;
            }
            _hasActiveFilter = !state.filter.isEmpty;
            _currentFilter = state.filter;
            _sortOption = state.sortOption;
            _sortOrder = state.sortOrder;
            _apiNetBtc = state.netBtc;
            _apiNetFiat = state.netFiatAmount;
            _invalidateCache();
          });
        } else if (state is TransactionsFiltered) {
          setState(() {
            _isLoading = false;
            _transactions = state.transactions;
            _hasActiveFilter = state.hasActiveFilter;
            _currentFilter = state.filter;
            _sortOption = state.sortOption;
            _sortOrder = state.sortOrder;
            _invalidateCache();
          });
        } else if (state is TransactionAdded) {
          notificationService.success(context, l10n.transactionAdded);
        } else if (state is TransactionUpdated) {
          notificationService.success(context, l10n.transactionUpdated);
        } else if (state is TransactionDeleted) {
          notificationService.success(context, l10n.transactionDeleted);
        }
      },
      child: Scaffold(
        key: scaffoldKey,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, size: 22),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(l10n.transactions,
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          centerTitle: true,
        ),
        body: SafeArea(
          child: RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _isLoading = true;
                _quickFilterType = null;
              });
              _searchController.clear();
              context
                  .read<TransactionBloc>()
                  .add(LoadTransactions(forceReload: true));
            },
            child: _isLoading
                ? const Center(child: LoadingIndicator())
                : _transactions.isEmpty && !_hasActiveFilter
                    ? _buildEmptyState()
                    : _buildSliverContent(
                        l10n, cs, isDark, outline, surfaceColor),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => AddTransactionForm())),
          child: const Icon(Icons.add_rounded),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return NoTransactionsView(
      onConnectCryptoWallet: _navigateToConnectWallet,
      onConnectCryptoExchange: _navigateToConnectExchange,
      onRestoreFromBackup: _navigateToRestoreBackup,
    );
  }

  Widget _buildSliverContent(AppLocalizations l10n, ColorScheme cs, bool isDark,
      Color outline, Color surfaceColor) {
    _ensureFilterCounts();
    final slivers = <Widget>[
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverToBoxAdapter(
          child: Center(
            child: SizedBox(
              width: 1440,
              child: _buildHeader(l10n, cs),
            ),
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 16)),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverToBoxAdapter(
          child: Center(
            child: SizedBox(
              width: 1440,
              child: TransactionLedger(
                transactions: _transactions,
                allTransactions: _allTransactions,
                filterCounts: _cachedFilterCounts,
                quickFilterType: _quickFilterType,
                activeFilterCount: _getActiveFilterCount(),
                activeFilterChips: _cachedFilterChips,
                hasActiveFilter: _hasActiveFilter,
                showEmptyMessage: _transactions.isEmpty && _hasActiveFilter,
                searchController: _searchController,
                onSearchChanged: (_) {},
                onQuickFilterTap: _onQuickFilterTap,
                onFilterTap: () => _showFilterSheet(_currentFilter),
                onSortTap: _showSortSheet,
              ),
            ),
          ),
        ),
      ),
    ];

    if (_transactions.isNotEmpty) {
      slivers.add(SliverToBoxAdapter(child: const SizedBox(height: 8)));
      slivers.add(_buildTableSliver(l10n, cs, isDark, outline, surfaceColor));
    } else if (_hasActiveFilter) {
      slivers.add(SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
          child: Center(
            child: Text(
              l10n.noTransactionsMatchFilters,
              style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            ),
          ),
        ),
      ));
    }

    slivers.add(const SliverToBoxAdapter(child: SizedBox(height: 24)));
    return CustomScrollView(slivers: slivers);
  }

  Widget _buildTableSliver(AppLocalizations l10n, ColorScheme cs, bool isDark,
      Color outline, Color surfaceColor) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      sliver: SliverToBoxAdapter(
        child: Center(
          child: Container(
            width: 1440,
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: outline.withValues(alpha: 0.12)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                LayoutBuilder(builder: (context, constraints) {
                  if (constraints.maxWidth >= 600) {
                    return _buildDesktopColumnHeaders(l10n, cs);
                  }
                  return const SizedBox.shrink();
                }),
                ...List.generate(
                    _transactions.length,
                    (i) => TransactionRow(
                          _transactions[i],
                          isLast: i == _transactions.length - 1,
                        )),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopColumnHeaders(AppLocalizations l10n, ColorScheme cs) {
    const ts = TextStyle(
        fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 1.2);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
          border: Border(
              bottom: BorderSide(color: cs.outline.withValues(alpha: 0.12)))),
      child: Row(children: [
        Expanded(
            flex: 4, child: Text(l10n.transactionColumn, style: _hdr(ts, cs))),
        Expanded(flex: 2, child: Text(l10n.source, style: _hdr(ts, cs))),
        Expanded(
            flex: 2,
            child: Text(l10n.amount,
                textAlign: TextAlign.right, style: _hdr(ts, cs))),
        Expanded(
            flex: 2,
            child: Text(l10n.valueColumn,
                textAlign: TextAlign.right, style: _hdr(ts, cs))),
        SizedBox(
            width: 56,
            child: Text(l10n.status,
                textAlign: TextAlign.right, style: _hdr(ts, cs))),
      ]),
    );
  }

  TextStyle _hdr(TextStyle ts, ColorScheme cs) =>
      ts.copyWith(color: cs.onSurfaceVariant);

  Widget _buildHeader(AppLocalizations l10n, ColorScheme cs) {
    final btc = _formatNetBtc(_apiNetBtc);
    final fiat = _apiNetFiat != null ? _formatAmount(_apiNetFiat!) : '-';
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.ledger.toUpperCase(),
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: cs.onSurfaceVariant,
                  letterSpacing: 2.16)),
          const SizedBox(height: 4),
          Text(l10n.transactions,
              style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: cs.onSurface,
                  height: 1.15)),
          const SizedBox(height: 4),
          Text(l10n.transactionLedgerDescription,
              style: TextStyle(
                  fontSize: 13, color: cs.onSurfaceVariant, height: 1.4)),
          const SizedBox(height: 18),
          MetricsGrid(
            metrics: [
              MetricEntry(l10n.netBtc, btc,
                  color: !btc.startsWith('-') && btc != '-'
                      ? AppThemes.success
                      : AppThemes.error),
              MetricEntry(l10n.netFiat, fiat,
                  color: !fiat.startsWith('-') && fiat != '-'
                      ? AppThemes.success
                      : AppThemes.error),
            ],
            columnsForWidth: (_) => 2,
          ),
        ],
      ),
    );
  }

  String _formatNetBtc(double value) {
    final sign = value >= 0 ? '+' : '';
    return '$sign\u20BF ${value.abs().toStringAsFixed(6)}';
  }

  String _formatAmount(double amount) {
    final sign = amount >= 0 ? '+' : '';
    final currency = _transactions.isNotEmpty
        ? _transactions.first.fiatAmount.fiatCurrency
        : FiatCurrency.usDollar;
    return '$sign${FiatAmountDto(amount: amount.abs(), fiatCurrency: currency)}';
  }

  void _invalidateCache() {
    _cachedFilterCounts.clear();
    _cachedFilterChips = _buildActiveFilterChips(_currentFilter);
  }

  void _ensureFilterCounts() {
    if (_cachedFilterCounts.isEmpty && _allTransactions.isNotEmpty) {
      for (final t in <TransactionType?>[
        null,
        TransactionType.buy,
        TransactionType.sell,
        TransactionType.sent,
        TransactionType.received,
      ]) {
        _cachedFilterCounts[t] = t == null
            ? _allTransactions.length
            : _allTransactions.where((tx) => tx.type == t).length;
      }
    }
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

  List<Widget>? _buildActiveFilterChips(TransactionFilter filter) {
    final l10n = AppLocalizations.of(context)!;
    final chips = <Widget>[];
    if (filter.type != null && filter.type!.isNotEmpty) {
      for (final t in filter.type!) {
        chips.add(RemovableChip(
          label: t.label,
          onDeleted: () {
            final newSet = {...filter.type!}..remove(t);
            ctx.read<TransactionBloc>().add(FilterTransactions(filter.copyWith(
                  type: newSet.isEmpty ? null : newSet,
                  clearType: newSet.isEmpty,
                )));
          },
        ));
      }
    }
    if (filter.minFiatAmount != null) {
      chips.add(RemovableChip(
        label:
            '${l10n.fiatAmount} \u2265 ${filter.minFiatAmount!.toStringAsFixed(0)}',
        onDeleted: () => ctx
            .read<TransactionBloc>()
            .add(FilterTransactions(filter.copyWith(clearMinFiatAmount: true))),
      ));
    }
    if (filter.maxFiatAmount != null) {
      chips.add(RemovableChip(
        label:
            '${l10n.fiatAmount} \u2264 ${filter.maxFiatAmount!.toStringAsFixed(0)}',
        onDeleted: () => ctx
            .read<TransactionBloc>()
            .add(FilterTransactions(filter.copyWith(clearMaxFiatAmount: true))),
      ));
    }
    if (filter.minBtcAmount != null) {
      chips.add(RemovableChip(
        label:
            '${l10n.bitcoinAmount} \u2265 ${filter.minBtcAmount!.toStringAsFixed(8)}',
        onDeleted: () => ctx
            .read<TransactionBloc>()
            .add(FilterTransactions(filter.copyWith(clearMinBtcAmount: true))),
      ));
    }
    if (filter.maxBtcAmount != null) {
      chips.add(RemovableChip(
        label:
            '${l10n.bitcoinAmount} \u2264 ${filter.maxBtcAmount!.toStringAsFixed(8)}',
        onDeleted: () => ctx
            .read<TransactionBloc>()
            .add(FilterTransactions(filter.copyWith(clearMaxBtcAmount: true))),
      ));
    }
    if (filter.startDate != null || filter.endDate != null) {
      final df = DateFormat.Md().add_y();
      final start =
          filter.startDate != null ? df.format(filter.startDate!) : '';
      final end = filter.endDate != null ? df.format(filter.endDate!) : '';
      final label = (start.isNotEmpty && end.isNotEmpty)
          ? '${l10n.date}: $start - $end'
          : start.isNotEmpty
              ? '${l10n.date}: ${l10n.from} $start'
              : '${l10n.date}: ${l10n.to} $end';
      chips.add(RemovableChip(
        label: label,
        onDeleted: () => ctx.read<TransactionBloc>().add(FilterTransactions(
            filter.copyWith(clearStartDate: true, clearEndDate: true))),
      ));
    }
    if (filter.sourceType != null) {
      chips.add(RemovableChip(
        label: '${l10n.source}: ${filter.sourceType!.name}',
        onDeleted: () => ctx
            .read<TransactionBloc>()
            .add(FilterTransactions(filter.copyWith(clearSourceType: true))),
      ));
    }
    if (chips.isEmpty) return null;
    return chips;
  }

  BuildContext get ctx => context;

  void _navigateToConnectWallet() {
    Navigator.push(
        context, MaterialPageRoute(builder: (_) => const ConnectWalletForm()));
  }

  void _navigateToConnectExchange() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => ExchangeConnectionWizard(
        onConnect: (exchangeType, apiKey, secret) {
          context.read<ExchangeBloc>().add(ConnectExchange(
              cryptoExchangeId: exchangeType, apiKey: apiKey, secret: secret));
          Navigator.pop(context);
          context.read<TransactionBloc>().add(LoadTransactions());
        },
      ),
    );
  }

  void _navigateToRestoreBackup() {
    Navigator.push(context,
        MaterialPageRoute(builder: (_) => const RestorePortfolioPage()));
  }

  void _showFilterSheet(TransactionFilter f) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => TransactionsFilterBottomSheet(
        currentFilter: f,
        onFilterApplied: (flt) {
          setState(() => _quickFilterType = null);
          context.read<TransactionBloc>().add(FilterTransactions(flt));
        },
        onFilterReset: () {
          setState(() => _quickFilterType = null);
          context
              .read<TransactionBloc>()
              .add(FilterTransactions(TransactionFilter.empty));
        },
      ),
    );
  }

  void _showSortSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => SortBottomSheet(
        currentSortOption: _sortOption,
        currentSortOrder: _sortOrder,
        onSortChanged: (o, d) =>
            context.read<TransactionBloc>().add(SortTransactions(o, d)),
      ),
    );
  }
}
