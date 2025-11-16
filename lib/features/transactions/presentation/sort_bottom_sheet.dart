import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import '../../../core/widgets/section_header.dart';
import '../domain/sort_option.dart';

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
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.radii.lg),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(context.spacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color:
                      Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              context.spacing.gapLg,
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SectionHeader(
                    title: l10n.sortTransactions,
                    icon: Icons.swap_vert,
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, size: context.sizes.iconLg),
                  ),
                ],
              ),
              context.spacing.gapLg,
              // Sort options
              _buildSortingButton(context),
              context.spacing.gapLg,
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSortingButton(BuildContext context) {
    var theme = Theme.of(context);
    final options = SortOption.values;
    var optionTextStyle = theme.textTheme.bodyMedium?.copyWith(
      fontFamily: 'Inter',
      color: theme.colorScheme.onPrimary,
      letterSpacing: 0.0,
    );

    // Split options into rows of 2
    final rows = <List<SortOption>>[];
    for (int i = 0; i < options.length; i += 2) {
      rows.add(options.sublist(i, (i + 2).clamp(0, options.length)));
    }

    return Column(
      children: rows.map((rowOptions) {
        final isSelected = rowOptions.map((o) => o == _sortOption).toList();

        return Padding(
          padding: EdgeInsets.only(
              bottom: rows.last == rowOptions ? 0 : context.spacing.md),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final int count = rowOptions.length;
              final double totalWidth = constraints.maxWidth;
              const double borderW = 1.0;
              final double reservedForBorders =
                  count > 0 ? borderW * (count + 1) : 0.0;
              const double safety = 2.0;
              final double contentWidth =
                  (totalWidth - reservedForBorders - safety)
                      .clamp(0.0, totalWidth);
              final double buttonWidth =
                  count > 0 ? (contentWidth / count).floorToDouble() : 0.0;

              return ToggleButtons(
                isSelected: isSelected,
                onPressed: (index) {
                  final selectedOption = rowOptions[index];
                  setState(() {
                    if (_sortOption == selectedOption) {
                      _sortOrder = _sortOrder.toggle();
                    } else {
                      _sortOption = selectedOption;
                      _sortOrder = SortOrder.descending;
                    }
                  });
                  widget.onSortChanged(_sortOption, _sortOrder);
                },
                borderRadius: BorderRadius.circular(context.radii.lg),
                borderWidth: borderW,
                constraints: BoxConstraints.tightFor(
                  width: buttonWidth,
                  height: 40,
                ),
                children: rowOptions.map((option) {
                  final selected = option == _sortOption;
                  return Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Flexible(
                          child: Text(
                            option.label,
                            style: optionTextStyle?.copyWith(
                              color: selected
                                  ? theme.colorScheme.onPrimary
                                  : theme.textTheme.bodyMedium?.color,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            softWrap: false,
                          ),
                        ),
                        if (selected) context.spacing.gapWSm,
                        if (selected)
                          Icon(
                            _sortOrder == SortOrder.descending
                                ? Icons.arrow_downward
                                : Icons.arrow_upward,
                            size: 14,
                            color: theme.colorScheme.onPrimary,
                          ),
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
