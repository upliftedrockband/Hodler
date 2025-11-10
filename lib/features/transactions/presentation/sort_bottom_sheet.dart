import 'package:flutter/material.dart';
import 'package:identity_demo/core/theme/app_theme_extensions.dart';
import 'package:identity_demo/core/widgets/responsive_bottom_sheet.dart';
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
    return ResponsiveBottomSheet(
      title: 'Sort Transactions',
      icon: Icons.swap_vert,
      child: _buildSortOptions(context),
    );
  }

  Widget _buildSortOptions(BuildContext context) {
    var theme = Theme.of(context);
    final options = SortOption.values;
    
    // Split options into rows of 2
    final rows = <List<SortOption>>[];
    for (int i = 0; i < options.length; i += 2) {
      rows.add(options.sublist(i, (i + 2).clamp(0, options.length)));
    }

    return Column(
      children: rows.asMap().entries.map((entry) {
        final rowIndex = entry.key;
        final rowOptions = entry.value;
        final isLastRow = rowIndex == rows.length - 1;
        
        return Padding(
          padding: EdgeInsets.only(bottom: isLastRow ? 0 : context.spacing.md),
          child: _buildSegmentedRow(context, rowOptions, theme),
        );
      }).toList(),
    );
  }

  Widget _buildSegmentedRow(
    BuildContext context,
    List<SortOption> rowOptions,
    ThemeData theme,
  ) {
    return SegmentedButton<SortOption>(
      segments: rowOptions.map((option) {
        final selected = option == _sortOption;
        return ButtonSegment<SortOption>(
          value: option,
          label: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  option.label,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ),
              if (selected) ...[
                context.spacing.gapWSm,
                Icon(
                  _sortOrder == SortOrder.descending
                      ? Icons.arrow_downward
                      : Icons.arrow_upward,
                  size: 14,
                ),
              ],
            ],
          ),
        );
      }).toList(),
      selected: {_sortOption},
      onSelectionChanged: (Set<SortOption> selection) {
        if (selection.isNotEmpty) {
          final selectedOption = selection.first;
          setState(() {
            if (_sortOption == selectedOption) {
              _sortOrder = _sortOrder.toggle();
            } else {
              _sortOption = selectedOption;
              _sortOrder = SortOrder.descending;
            }
          });
          widget.onSortChanged(_sortOption, _sortOrder);
        }
      },
      style: SegmentedButton.styleFrom(
        backgroundColor: theme.colorScheme.surface,
        selectedBackgroundColor: theme.colorScheme.secondary,
        textStyle: theme.textTheme.bodyMedium?.copyWith(
          fontFamily: 'Inter',
          letterSpacing: 0.0,
        ),
      ),
      showSelectedIcon: false,
    );
  }
}
