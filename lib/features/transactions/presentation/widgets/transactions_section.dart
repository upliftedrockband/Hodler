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

/// Shared transactions list used by the transactions, yearly performance and
/// exchange details pages so they all render exactly the same controls,
/// filters and rows.
class TransactionsSection extends StatefulWidget {
  final List<TransactionInfoDto> transactions;
  final List<TransactionInfoDto> allTransactions;
  final TransactionFilter filter;
  final SortOption sortOption;
  final SortOrder sortOrder;
  final ValueChanged<TransactionFilter> onFilterChanged;
  final void Function(SortOption option, SortOrder order) onSortChanged;
  final TextEditingController? searchController;
  final bool showEmptyMessage;

  const TransactionsSection({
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
  });

  @override
  State<TransactionsSection> createState() => _TransactionsSectionState();
}

class _TransactionsSectionState extends State<TransactionsSection> {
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
      widget.onFilterChanged(widget.filter.copyWith(
        searchQuery: text.isEmpty ? null : text,
        clearSearchQuery: text.isEmpty,
      ));
    });
  }

  TransactionType? get _quickFilterType {
    final types = widget.filter.type;
    if (types == null || types.length != 1) return null;
    return types.first;
  }

  Map<TransactionType?, int> get _filterCounts {
    final counts = <TransactionType?, int>{
      null: widget.allTransactions.length,
    };
    for (final type in const [
      TransactionType.buy,
      TransactionType.sell,
      TransactionType.sent,
      TransactionType.received,
    ]) {
      counts[type] =
          widget.allTransactions.where((tx) => tx.type == type).length;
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
        chips.add(RemovableChip(
          label: t.label,
          onDeleted: () {
            final newSet = {...filter.type!}..remove(t);
            apply(filter.copyWith(
              type: newSet.isEmpty ? null : newSet,
              clearType: newSet.isEmpty,
            ));
          },
        ));
      }
    }
    if (filter.minFiatAmount != null) {
      chips.add(RemovableChip(
        label:
            '${l10n.fiatAmount} \u2265 ${filter.minFiatAmount!.toStringAsFixed(0)}',
        onDeleted: () => apply(filter.copyWith(clearMinFiatAmount: true)),
      ));
    }
    if (filter.maxFiatAmount != null) {
      chips.add(RemovableChip(
        label:
            '${l10n.fiatAmount} \u2264 ${filter.maxFiatAmount!.toStringAsFixed(0)}',
        onDeleted: () => apply(filter.copyWith(clearMaxFiatAmount: true)),
      ));
    }
    if (filter.minBtcAmount != null) {
      chips.add(RemovableChip(
        label:
            '${l10n.bitcoinAmount} \u2265 ${filter.minBtcAmount!.toStringAsFixed(8)}',
        onDeleted: () => apply(filter.copyWith(clearMinBtcAmount: true)),
      ));
    }
    if (filter.maxBtcAmount != null) {
      chips.add(RemovableChip(
        label:
            '${l10n.bitcoinAmount} \u2264 ${filter.maxBtcAmount!.toStringAsFixed(8)}',
        onDeleted: () => apply(filter.copyWith(clearMaxBtcAmount: true)),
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
        onDeleted: () =>
            apply(filter.copyWith(clearStartDate: true, clearEndDate: true)),
      ));
    }
    if (filter.sourceType != null) {
      chips.add(RemovableChip(
        label: '${l10n.source}: ${filter.sourceType!.name}',
        onDeleted: () => apply(filter.copyWith(clearSourceType: true)),
      ));
    }
    if (chips.isEmpty) return null;
    return chips;
  }

  void _onQuickFilterTap(TransactionType? type) {
    widget.onFilterChanged(widget.filter.copyWith(
      type: type != null ? {type} : null,
      clearType: type == null,
    ));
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

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1440),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TransactionLedger(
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
              if (widget.transactions.isNotEmpty) ...[
                const SizedBox(height: 8),
                _TransactionsTable(transactions: widget.transactions),
              ] else if (widget.showEmptyMessage) ...[
                const SizedBox(height: 24),
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: 24, horizontal: 16),
                    child: Text(
                      widget.filter.isEmpty
                          ? l10n.noTransactions
                          : l10n.noTransactionsMatchFilters,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TransactionsTable extends StatelessWidget {
  final List<TransactionInfoDto> transactions;

  const _TransactionsTable({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor =
        isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight;

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline.withValues(alpha: 0.12)),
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
            transactions.length,
            (i) => TransactionRow(
              transactions[i],
              isLast: i == transactions.length - 1,
            ),
          ),
        ],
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
          bottom: BorderSide(color: cs.outline.withValues(alpha: 0.12)),
        ),
      ),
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
}
