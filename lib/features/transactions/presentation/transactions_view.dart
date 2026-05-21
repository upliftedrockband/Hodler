import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/extensions/widget_extensions.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/content_wrapper.dart';
import 'package:hodler/core/widgets/sort_bottom_sheet.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/domain/sort_option.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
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

    var transactionsResultsView = widget.transactions.isEmpty
        ? _buildNoResultsMessage(context)
        : ListView(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: widget.transactions
                .map((transaction) => TransactionView(transaction))
                .toList()
                .divide(const SizedBox(height: 8)),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search + filter pills
        const SizedBox(height: 12),
        Row(children: [
          Expanded(
            child: SizedBox(
              height: 40,
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.search,
                    size: 18,
                  ),
                  hintText: l10n.search,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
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
          ),
          Gaps.gapW4,
          IconButton(
              icon: const Icon(Icons.filter_list, size: 18),
              onPressed: () => _showFilterSheet(filter),
              visualDensity: VisualDensity.compact),
          IconButton(
              icon: const Icon(Icons.swap_vert, size: 18),
              onPressed: _showSortSheet,
              visualDensity: VisualDensity.compact),
        ]),
        Gaps.gap24,
        transactionsResultsView,
      ],
    );
  }

  void _onSearchChanged() {
    final state = context.read<TransactionBloc>().state;
    final filter = state is TransactionsLoaded
        ? state.filter
        : state is TransactionsFiltered
            ? state.filter
            : TransactionFilter.empty;
    context.read<TransactionBloc>().add(FilterTransactions(
          filter.copyWith(
            searchQuery: _searchController.text,
          ),
        ));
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
            }));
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
            onSortChanged: (sortOptions, d) {
              context
                  .read<TransactionBloc>()
                  .add(SortTransactions(sortOptions, d));
            }));
  }

  Widget _buildNoResultsMessage(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ContentWrapper(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(
              Icons.filter_alt_off,
              size: 64,
              color: AppThemes.primary.withValues(alpha: 0.4),
            ),
            const SizedBox(height: 16),
            Text(l10n.noTransactionsMatchFilters,
                style: context.theme.textTheme.titleMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(
              l10n.tryAdjustingFilters,
              style: context.theme.textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
