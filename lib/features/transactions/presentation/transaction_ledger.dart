import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_buttons.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/l10n/app_localizations.dart';

class TransactionLedger extends StatefulWidget {
  final List<TransactionInfoDto> transactions;
  final List<TransactionInfoDto> allTransactions;
  final Map<TransactionType?, int> filterCounts;
  final TransactionType? quickFilterType;
  final int activeFilterCount;
  final List<Widget>? activeFilterChips;
  final bool hasActiveFilter;

  final bool showEmptyMessage;

  final bool searchEnabled;
  final bool quickFilterEnabled;
  final bool filterButtonEnabled;
  final bool sortButtonEnabled;

  final TextEditingController? searchController;
  final ValueChanged<String>? onSearchChanged;
  final ValueChanged<TransactionType?>? onQuickFilterTap;
  final VoidCallback? onFilterTap;
  final VoidCallback? onSortTap;

  const TransactionLedger({
    super.key,
    required this.transactions,
    required this.allTransactions,
    this.filterCounts = const {},
    this.quickFilterType,
    this.activeFilterCount = 0,
    this.activeFilterChips,
    this.hasActiveFilter = false,
    this.showEmptyMessage = true,
    this.searchEnabled = true,
    this.quickFilterEnabled = true,
    this.filterButtonEnabled = true,
    this.sortButtonEnabled = true,
    this.searchController,
    this.onSearchChanged,
    this.onQuickFilterTap,
    this.onFilterTap,
    this.onSortTap,
  });

  @override
  State<TransactionLedger> createState() => _TransactionLedgerState();
}

class _TransactionLedgerState extends State<TransactionLedger> {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outline = cs.outline;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.searchEnabled || widget.quickFilterEnabled)
          _buildControlsCard(l10n, cs, isDark, outline),
        if (widget.filterButtonEnabled || widget.sortButtonEnabled) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              if (widget.filterButtonEnabled)
                Expanded(child: _buildFilterButton(l10n, isDark, cs)),
              if (widget.filterButtonEnabled && widget.sortButtonEnabled)
                const SizedBox(width: 8),
              if (widget.sortButtonEnabled)
                Expanded(child: _buildSortButton(l10n)),
            ],
          ),
        ],
        if (widget.activeFilterChips != null &&
            widget.activeFilterChips!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 8, children: widget.activeFilterChips!),
        ],
      ],
    );
  }

  Widget _buildControlsCard(
      AppLocalizations l10n, ColorScheme cs, bool isDark, Color outline) {
    final hasBoth = widget.searchEnabled && widget.quickFilterEnabled;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: outline.withValues(alpha: 0.12)),
      ),
      padding: const EdgeInsets.all(12),
      child: LayoutBuilder(builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600 && hasBoth;
        if (isWide) {
          return Row(children: [
            if (widget.quickFilterEnabled)
              _buildQuickFilterTabs(context, l10n, cs, isDark),
            const SizedBox(width: 12),
            if (widget.searchEnabled)
              Expanded(child: _buildSearchBar(context, l10n, isDark, outline)),
          ]);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.quickFilterEnabled)
              _buildQuickFilterTabs(context, l10n, cs, isDark),
            if (widget.quickFilterEnabled && widget.searchEnabled)
              const SizedBox(height: 12),
            if (widget.searchEnabled)
              _buildSearchBar(context, l10n, isDark, outline),
          ],
        );
      }),
    );
  }

  Widget _buildQuickFilterTabs(BuildContext context, AppLocalizations l10n,
      ColorScheme cs, bool isDark) {
    final filterTypes = <TransactionType?>[
      null,
      TransactionType.buy,
      TransactionType.sell,
      TransactionType.sent,
      TransactionType.received,
    ];
    final labels = [
      l10n.all,
      l10n.buy,
      l10n.sell,
      l10n.sent,
      l10n.received,
    ];

    final bgColor = isDark
        ? Theme.of(context).scaffoldBackgroundColor
        : Theme.of(context).colorScheme.surfaceContainerLow;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: cs.outline.withValues(alpha: 0.12)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: List.generate(filterTypes.length, (i) {
            final t = filterTypes[i];
            final isSelected = widget.quickFilterType == t;
            final count = widget.filterCounts[t] ?? 0;

            return Padding(
              padding:
                  EdgeInsets.only(right: i < filterTypes.length - 1 ? 2 : 0),
              child: Material(
                color: isSelected ? cs.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(7),
                child: InkWell(
                  borderRadius: BorderRadius.circular(7),
                  onTap: () => widget.onQuickFilterTap?.call(t),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(7),
                      border: isSelected
                          ? Border.all(
                              color: cs.outline.withValues(alpha: 0.12),
                              width: 1)
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(labels[i],
                            style: TextStyle(
                                fontSize: 12,
                                color: isSelected
                                    ? cs.onPrimary
                                    : cs.onSurfaceVariant)),
                        const SizedBox(width: 4),
                        Text('$count',
                            style: AppThemes.mono(
                                12,
                                isSelected
                                    ? cs.onPrimary
                                    : cs.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildSearchBar(
      BuildContext context, AppLocalizations l10n, bool isDark, Color outline) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 38,
      child: TextField(
        controller: widget.searchController,
        style: TextStyle(fontSize: 13, color: cs.onSurface),
        decoration: InputDecoration(
          prefixIcon:
              Icon(Icons.search_rounded, size: 17, color: cs.onSurfaceVariant),
          hintText: l10n.searchTransactionsHint,
          hintStyle: TextStyle(
              fontSize: 13, color: cs.onSurfaceVariant.withValues(alpha: 0.5)),
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: outline.withValues(alpha: 0.12))),
          enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: outline.withValues(alpha: 0.12))),
          filled: true,
          fillColor: isDark
              ? Theme.of(context).scaffoldBackgroundColor
              : Theme.of(context).colorScheme.surfaceContainerLow,
        ),
      ),
    );
  }

  Widget _buildFilterButton(
      AppLocalizations l10n, bool isDark, ColorScheme cs) {
    final label = widget.activeFilterCount > 0
        ? l10n.filterWithCount(widget.activeFilterCount)
        : l10n.filter;

    return SecondaryButton(
      label: label,
      icon: Icons.filter_list_rounded,
      onPressed: widget.onFilterTap,
      expanded: true,
      foregroundColor: widget.activeFilterCount > 0 ? AppThemes.primary : null,
    );
  }

  Widget _buildSortButton(AppLocalizations l10n) {
    return SecondaryButton(
      label: l10n.sort,
      icon: Icons.swap_vert_rounded,
      onPressed: widget.onSortTap,
      expanded: true,
    );
  }
}
