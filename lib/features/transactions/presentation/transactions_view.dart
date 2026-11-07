import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/sort_bottom_sheet.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/domain/sort_option.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/transaction_view.dart';
import 'package:hodler/features/transactions/presentation/transactions_filter_bottom_sheet.dart';
import 'package:hodler/l10n/app_localizations.dart';

class TransactionsView extends StatefulWidget {
  final List<TransactionInfoDto> transactions;

  const TransactionsView({super.key, required this.transactions});

  @override
  State<TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<TransactionsView> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final state = context.read<TransactionBloc>().state;
    final filter = state is TransactionsLoaded
        ? state.filter
        : state is TransactionsFiltered
            ? state.filter
            : TransactionFilter.empty;
    final isEmpty = _searchController.text.isEmpty;
    context.read<TransactionBloc>().add(FilterTransactions(
          filter.copyWith(
            searchQuery: isEmpty ? null : _searchController.text,
            clearSearchQuery: isEmpty,
          ),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outline = Theme.of(context).colorScheme.outline;
    final state = context.read<TransactionBloc>().state;
    final filter = state is TransactionsLoaded
        ? state.filter
        : state is TransactionsFiltered
            ? state.filter
            : TransactionFilter.empty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 40,
          child: TextField(
            controller: _searchController,
            style: const TextStyle(fontSize: 13, color: Color(0xFFF1F5F9)),
            decoration: InputDecoration(
              prefixIcon:
                  const Icon(Icons.search, size: 18, color: Color(0xFF94A3B8)),
              hintText: l10n.search,
              hintStyle:
                  const TextStyle(fontSize: 13, color: Color(0xFF71717A)),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: outline)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide(color: outline)),
              filled: true,
              fillColor:
                  isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(children: [
          IconButton(
              tooltip: l10n.filter,
              icon: const Icon(Icons.filter_list, size: 18),
              onPressed: () => _showFilterSheet(filter),
              visualDensity: VisualDensity.compact),
          IconButton(
              tooltip: l10n.sort,
              icon: const Icon(Icons.swap_vert, size: 18),
              onPressed: _showSortSheet,
              visualDensity: VisualDensity.compact),
          const Spacer(),
          Text('${l10n.total}: ${widget.transactions.length}',
              style: const TextStyle(
                  fontSize: 12,
                  fontFamily: 'monospace',
                  color: Color(0xFF94A3B8))),
        ]),
        if (filter.type != null && filter.type!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Wrap(
              spacing: 6,
              children: filter.type!
                  .map((t) => Chip(
                        label:
                            Text(t.label, style: const TextStyle(fontSize: 11)),
                        deleteIcon: const Icon(Icons.close, size: 14),
                        onDeleted: () {
                          final newSet = {...filter.type!}..remove(t);
                          context.read<TransactionBloc>().add(
                              FilterTransactions(filter.copyWith(
                                  type: newSet.isEmpty ? null : newSet,
                                  clearType: newSet.isEmpty)));
                        },
                      ))
                  .toList()),
        ],
        const SizedBox(height: 16),
        if (widget.transactions.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Column(children: [
                Icon(Icons.filter_alt_off,
                    size: 48, color: AppThemes.primary.withValues(alpha: 0.4)),
                const SizedBox(height: 16),
                Text(l10n.noTransactionsMatchFilters,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFF1F5F9))),
                const SizedBox(height: 8),
                Text(l10n.tryAdjustingFilters,
                    style: const TextStyle(
                        fontSize: 13, color: Color(0xFF94A3B8))),
              ]),
            ),
          )
        else
          ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: widget.transactions.length,
            itemBuilder: (context, i) => TransactionView(widget.transactions[i],
                isWide: MediaQuery.of(context).size.width >= 600),
          ),
      ],
    );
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
          context.read<TransactionBloc>().add(FilterTransactions(flt));
        },
        onFilterReset: () {
          context
              .read<TransactionBloc>()
              .add(FilterTransactions(TransactionFilter.empty));
        },
      ),
    );
  }

  void _showSortSheet() {
    final state = context.read<TransactionBloc>().state;
    final sortOption = state is TransactionsLoaded
        ? state.sortOption
        : state is TransactionsFiltered
            ? state.sortOption
            : SortOption.date;
    final sortOrder = state is TransactionsLoaded
        ? state.sortOrder
        : state is TransactionsFiltered
            ? state.sortOrder
            : SortOrder.descending;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => SortBottomSheet(
        currentSortOption: sortOption,
        currentSortOrder: sortOrder,
        onSortChanged: (o, d) {
          context.read<TransactionBloc>().add(SortTransactions(o, d));
        },
      ),
    );
  }
}
