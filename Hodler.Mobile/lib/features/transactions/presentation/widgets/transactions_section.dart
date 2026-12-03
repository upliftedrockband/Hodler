import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/removable_chip.dart';
import 'package:hodler/core/widgets/sort_bottom_sheet.dart';
import 'package:hodler/features/transactions/domain/sort_option.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/transaction_ledger.dart';
import 'package:hodler/features/transactions/presentation/transaction_row.dart';
import 'package:hodler/features/transactions/presentation/transactions_filter_bottom_sheet.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// Shared transactions sliver used by the transactions, yearly performance,
/// exchange details and wallet details pages so they all render exactly the
/// same controls, filters and rows.
///
/// The rows are rendered by a [SliverList] so a ledger with thousands of
/// on-chain wallet transactions only builds the handful of rows that are on
/// screen. The eager `Column` this replaced built every row at once and froze
/// the UI for seconds after connecting a busy wallet.
class TransactionsSectionSliver extends StatefulWidget {
  final List<TransactionInfoDto> transactions;
  final List<TransactionInfoDto> allTransactions;
  final TransactionFilter filter;
  final SortOption sortOption;
  final SortOrder sortOrder;
  final ValueChanged<TransactionFilter> onFilterChanged;
  final void Function(SortOption option, SortOrder order) onSortChanged;
  final TextEditingController? searchController;
  final bool showEmptyMessage;
  final bool valuesHidden;

  /// Wallet ids the app currently knows to be connected. Rows from unknown or
  /// disconnected wallets stay deletable.
  final Set<String>? connectedWalletIds;

  /// Maximum width of the section. The host page's horizontal padding is passed
  /// through [pageHorizontalInset] so the section stays centered on wide
  /// screens.
  final double maxWidth;
  final double pageHorizontalInset;

  const TransactionsSectionSliver({
    super.key,
    required this.transactions,
    required this.allTransactions,
    required this.filter,
    required this.sortOption,
    required this.sortOrder,
    required this.onFilterChanged,
    required this.onSortChanged,
    this.searchController,
    this.showEmptyMessage = true,
    this.valuesHidden = false,
    this.connectedWalletIds,
    this.maxWidth = 1440,
    this.pageHorizontalInset = 0,
  });

  @override
  State<TransactionsSectionSliver> createState() =>
      _TransactionsSectionSliverState();
}

class _TransactionsSectionSliverState extends State<TransactionsSectionSliver> {
  late final TextEditingController _searchController;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _searchController = widget.searchController ?? TextEditingController();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.removeListener(_onSearchChanged);
    if (widget.searchController == null) {
      _searchController.dispose();
    }
    super.dispose();
  }

  void _onSearchChanged() {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      final text = _searchController.text;
      widget.onFilterChanged(
        widget.filter.copyWith(
          searchQuery: text.isEmpty ? null : text,
          clearSearchQuery: text.isEmpty,
        ),
      );
    });
  }

  TransactionType? get _quickFilterType {
    final types = widget.filter.type;
    if (types == null || types.length != 1) return null;
    return types.first;
  }

  Map<TransactionType?, int> get _filterCounts {
    final counts = <TransactionType?, int>{null: widget.allTransactions.length};
    for (final type in const [
      TransactionType.buy,
      TransactionType.sell,
      TransactionType.sent,
      TransactionType.received,
    ]) {
      counts[type] = widget.allTransactions
          .where((tx) => tx.type == type)
          .length;
    }
    return counts;
  }

  int get _activeFilterCount => _countActiveFilters(widget.filter);

  int _countActiveFilters(TransactionFilter filter) {
    int count = 0;
    if (filter.type != null && filter.type!.isNotEmpty) {
      count += filter.type!.length;
    }
    if (filter.minFiatAmount != null) count++;
    if (filter.maxFiatAmount != null) count++;
    if (filter.minBtcAmount != null) count++;
    if (filter.maxBtcAmount != null) count++;
    if (filter.sourceType != null) count++;
    if (filter.startDate != null || filter.endDate != null) count++;
    return count;
  }

  List<Widget>? get _activeFilterChips {
    final l10n = AppLocalizations.of(context)!;
    final filter = widget.filter;
    final chips = <Widget>[];
    void apply(TransactionFilter next) => widget.onFilterChanged(next);

    if (filter.type != null && filter.type!.isNotEmpty) {
      for (final t in filter.type!) {
        chips.add(
          RemovableChip(
            label: t.label,
            onDeleted: () {
              final newSet = {...filter.type!}..remove(t);
              apply(
                filter.copyWith(
                  type: newSet.isEmpty ? null : newSet,
                  clearType: newSet.isEmpty,
                ),
              );
            },
          ),
        );
      }
    }
    if (filter.minFiatAmount != null) {
      chips.add(
        RemovableChip(
          label:
              '${l10n.fiatAmount} \u2265 ${filter.minFiatAmount!.toStringAsFixed(0)}',
          onDeleted: () => apply(filter.copyWith(clearMinFiatAmount: true)),
        ),
      );
    }
    if (filter.maxFiatAmount != null) {
      chips.add(
        RemovableChip(
          label:
              '${l10n.fiatAmount} \u2264 ${filter.maxFiatAmount!.toStringAsFixed(0)}',
          onDeleted: () => apply(filter.copyWith(clearMaxFiatAmount: true)),
        ),
      );
    }
    if (filter.minBtcAmount != null) {
      chips.add(
        RemovableChip(
          label:
              '${l10n.bitcoinAmount} \u2265 ${filter.minBtcAmount!.toStringAsFixed(8)}',
          onDeleted: () => apply(filter.copyWith(clearMinBtcAmount: true)),
        ),
      );
    }
    if (filter.maxBtcAmount != null) {
      chips.add(
        RemovableChip(
          label:
              '${l10n.bitcoinAmount} \u2264 ${filter.maxBtcAmount!.toStringAsFixed(8)}',
          onDeleted: () => apply(filter.copyWith(clearMaxBtcAmount: true)),
        ),
      );
    }
    if (filter.startDate != null || filter.endDate != null) {
      final df = DateFormat.Md().add_y();
      final start = filter.startDate != null
          ? df.format(filter.startDate!)
          : '';
      final end = filter.endDate != null ? df.format(filter.endDate!) : '';
      final label = (start.isNotEmpty && end.isNotEmpty)
          ? '${l10n.date}: $start - $end'
          : start.isNotEmpty
          ? '${l10n.date}: ${l10n.from} $start'
          : '${l10n.date}: ${l10n.to} $end';
      chips.add(
        RemovableChip(
          label: label,
          onDeleted: () =>
              apply(filter.copyWith(clearStartDate: true, clearEndDate: true)),
        ),
      );
    }
    if (filter.sourceType != null) {
      chips.add(
        RemovableChip(
          label: '${l10n.source}: ${filter.sourceType!.name}',
          onDeleted: () => apply(filter.copyWith(clearSourceType: true)),
        ),
      );
    }
    if (chips.isEmpty) return null;
    return chips;
  }

  void _onQuickFilterTap(TransactionType? type) {
    widget.onFilterChanged(
      widget.filter.copyWith(
        type: type != null ? {type} : null,
        clearType: type == null,
      ),
    );
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => TransactionsFilterBottomSheet(
        currentFilter: widget.filter,
        onFilterApplied: widget.onFilterChanged,
        onFilterReset: () => widget.onFilterChanged(TransactionFilter.empty),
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
        currentSortOption: widget.sortOption,
        currentSortOrder: widget.sortOrder,
        onSortChanged: widget.onSortChanged,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = context.theme;
    final spacing = context.spacing;
    final viewportWidth = MediaQuery.sizeOf(context).width;
    final availableWidth = viewportWidth - widget.pageHorizontalInset;
    final sidePadding = availableWidth > widget.maxWidth
        ? (availableWidth - widget.maxWidth) / 2
        : 0.0;

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: sidePadding),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: TransactionLedger(
              transactions: widget.transactions,
              allTransactions: widget.allTransactions,
              filterCounts: _filterCounts,
              quickFilterType: _quickFilterType,
              activeFilterCount: _activeFilterCount,
              activeFilterChips: _activeFilterChips,
              hasActiveFilter: !widget.filter.isEmpty,
              searchController: _searchController,
              onSearchChanged: (_) {},
              onQuickFilterTap: _onQuickFilterTap,
              onFilterTap: _showFilterSheet,
              onSortTap: _showSortSheet,
            ),
          ),
          if (widget.transactions.isNotEmpty) ...[
            SliverToBoxAdapter(child: spacing.gapSm),
            _TransactionsTableSliver(
              transactions: widget.transactions,
              valuesHidden: widget.valuesHidden,
              connectedWalletIds: widget.connectedWalletIds,
            ),
          ] else if (widget.showEmptyMessage) ...[
            SliverToBoxAdapter(child: spacing.gapXl),
            SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: spacing.xl,
                    horizontal: spacing.lg,
                  ),
                  child: Text(
                    widget.filter.isEmpty
                        ? l10n.noTransactions
                        : l10n.noTransactionsMatchFilters,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TransactionsTableSliver extends StatelessWidget {
  final List<TransactionInfoDto> transactions;
  final bool valuesHidden;
  final Set<String>? connectedWalletIds;

  const _TransactionsTableSliver({
    required this.transactions,
    this.valuesHidden = false,
    this.connectedWalletIds,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppThemes.surfaceDark
        : AppThemes.surfaceLight;

    return DecoratedSliver(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(context.radii.md),
        border: Border.all(color: cs.outline),
      ),
      sliver: SliverMainAxisGroup(
        slivers: [
          SliverToBoxAdapter(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 600) {
                  return _buildDesktopColumnHeaders(context, l10n, cs);
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          SliverList.builder(
            itemCount: transactions.length,
            itemBuilder: (context, i) => TransactionRow(
              transactions[i],
              isLast: i == transactions.length - 1,
              valuesHidden: valuesHidden,
              connectedWalletIds: connectedWalletIds,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopColumnHeaders(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme cs,
  ) {
    final spacing = context.spacing;
    final style = context.theme.textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.w500,
      letterSpacing: 1.2,
      color: cs.onSurfaceVariant,
    );
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: spacing.lg,
        vertical: spacing.md,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: cs.outline)),
      ),
      child: Row(
        children: [
          Expanded(flex: 4, child: Text(l10n.transactionColumn, style: style)),
          Expanded(flex: 2, child: Text(l10n.source, style: style)),
          Expanded(
            flex: 2,
            child: Text(l10n.amount, textAlign: TextAlign.end, style: style),
          ),
          Expanded(
            flex: 2,
            child: Text(
              l10n.valueColumn,
              textAlign: TextAlign.end,
              style: style,
            ),
          ),
          SizedBox(
            width: 56,
            child: Text(l10n.status, textAlign: TextAlign.end, style: style),
          ),
        ],
      ),
    );
  }
}
