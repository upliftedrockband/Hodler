import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

import 'section_header.dart';
import '../../features/transactions/domain/sort_option.dart';

class SortBottomSheet extends StatefulWidget {
  final SortOption currentSortOption;
  final SortOrder currentSortOrder;
  final Function(SortOption, SortOrder) onSortChanged;

  const SortBottomSheet({
    super.key,
    required this.currentSortOption,
    required this.currentSortOrder,
    required this.onSortChanged,
  });

  @override
  State<SortBottomSheet> createState() => _SortBottomSheetState();
}

class _SortBottomSheetState extends State<SortBottomSheet> {
  late SortOption _sortOption;
  late SortOrder _sortOrder;

  @override
  void initState() {
    super.initState();
    _sortOption = widget.currentSortOption;
    _sortOrder = widget.currentSortOrder;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        decoration: BoxDecoration(
           color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white.withValues(alpha: 0.06)
              : Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(24),
          ),
          border: Border(
            top: BorderSide(
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.black.withValues(alpha: 0.1),
            ),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.all(context.spacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                context.spacing.gapLg,
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SectionHeader(
                      title: l10n.sortTransactions,
                      icon: Icons.swap_vert,
                    ),
                    IconButton(
                      tooltip: l10n.close,
                      onPressed: () => Navigator.pop(context),
                      icon:
                          Icon(Icons.close_rounded, size: context.sizes.iconLg),
                    ),
                  ],
                ),
                context.spacing.gapLg,
                _buildSortButtons(context),
                context.spacing.gapLg,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSortButtons(BuildContext context) {
    final options = SortOption.values;
    final rows = <List<SortOption>>[];
    for (int i = 0; i < options.length; i += 2) {
      rows.add(options.sublist(i, (i + 2).clamp(0, options.length)));
    }

    return Column(
      children: rows.map((rowOptions) {
        final selected = rowOptions.map((o) => o == _sortOption).toList();
        return Padding(
          padding: EdgeInsets.only(
              bottom: rows.last == rowOptions ? 0 : context.spacing.md),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final btnWidth =
                  ((width - (rowOptions.length + 1) * 1) / rowOptions.length)
                      .floorToDouble();
              return ToggleButtons(
                isSelected: selected,
                onPressed: (index) {
                  final opt = rowOptions[index];
                  setState(() {
                    if (_sortOption == opt) {
                      _sortOrder = _sortOrder.toggle();
                    } else {
                      _sortOption = opt;
                      _sortOrder = SortOrder.descending;
                    }
                  });
                  widget.onSortChanged(_sortOption, _sortOrder);
                },
                borderRadius: BorderRadius.circular(100),
                borderWidth: 1,
                selectedBorderColor: AppThemes.primary,
                selectedColor: Theme.of(context).colorScheme.onPrimary,
                fillColor: AppThemes.primary,
                constraints: BoxConstraints.tightFor(
                  width: btnWidth.clamp(80, double.infinity),
                  height: 42,
                ),
                children: rowOptions.map((option) {
                  final sel = option == _sortOption;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          option.label,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: sel ? Theme.of(context).colorScheme.onPrimary : null,
                          ),
                        ),
                        if (sel) ...[
                          const SizedBox(width: 4),
                          Icon(
                            _sortOrder == SortOrder.descending
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            size: 14,
                            color: Theme.of(context).colorScheme.onPrimary,
                          ),
                        ],
                      ],
                    ),
                  );
                }).toList(),
              );
            },
          ),
        );
      }).toList(),
    );
  }
}