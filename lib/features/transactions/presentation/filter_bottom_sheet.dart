import 'package:flutter/material.dart';
import 'package:identity_demo/core/models/transaction_source_dto.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/core/theme/app_theme_extensions.dart';
import 'package:identity_demo/core/widgets/field_label.dart';
import 'package:identity_demo/features/transactions/presentation/transaction_source_type_selector.dart';
import 'package:intl/intl.dart';
import '../../../core/widgets/section_header.dart';
import '../domain/transaction_filter.dart';
import '../domain/transaction_type.dart';
import '../domain/time_period.dart';

class FilterBottomSheet extends StatefulWidget {
  final TransactionFilter currentFilter;
  final Function(TransactionFilter) onFilterApplied;
  final VoidCallback onFilterReset;

  const FilterBottomSheet({
    super.key,
    required this.currentFilter,
    required this.onFilterApplied,
    required this.onFilterReset,
  });

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  static const double _maxFiatAmountLimit = 10000;
  static const double _maxBtcAmountLimit = 1.0;

  Set<TransactionType>? _selectedTransactionType;
  double _minFiatAmount = 0;
  double _maxFiatAmount = _maxFiatAmountLimit;
  double _minBtcAmount = 0;
  double _maxBtcAmount = _maxBtcAmountLimit;
  TimePeriod? _selectedPeriod;
  DateTimeRange? _selectedDateRange;
  TransactionSourceType? _selectedSourceType;

  @override
  void initState() {
    super.initState();
    _syncFilterControlsFromFilter(widget.currentFilter);
  }

  void _syncFilterControlsFromFilter(TransactionFilter filter) {
    _selectedTransactionType = filter.type;
    _minFiatAmount = filter.minFiatAmount ?? 0;
    _maxFiatAmount = filter.maxFiatAmount ?? _maxFiatAmountLimit;
    _minBtcAmount = filter.minBtcAmount ?? 0;
    _maxBtcAmount = filter.maxBtcAmount ?? _maxBtcAmountLimit;
    _selectedSourceType = filter.sourceType;
    if (filter.startDate != null || filter.endDate != null) {
      final start = filter.startDate ?? filter.endDate!;
      final end = filter.endDate ?? filter.startDate!;
      _selectedDateRange = DateTimeRange(start: start, end: end);
      _selectedPeriod = null;
    } else {
      _selectedDateRange = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.radii.lg),
        ),
      ),
      child: SafeArea(
        child: DraggableScrollableSheet(
          initialChildSize: 0.9,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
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
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    context.spacing.gapLg,
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SectionHeader(
                          title: 'Filter Transactions',
                          icon: Icons.filter_alt_rounded,
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close_rounded,
                              size: context.sizes.iconLg),
                        ),
                      ],
                    ),
                    context.spacing.gapLg,
                    _buildTransactionTypeFilter(context),
                    context.spacing.gapLg,
                    _buildAmountRangeFilter(context),
                    context.spacing.gapLg,
                    _buildDateRangeFilter(context),
                    context.spacing.gapLg,
                    _buildTransactionSourceFilter(context),
                    context.spacing.gapLg,
                    _buildFilterButtons(context),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTransactionTypeFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('Transaction Type'),
        _buildTransactionTypeSegmentedControl(),
      ],
    );
  }

  Widget _buildTransactionTypeSegmentedControl() {
    var theme = Theme.of(context);
    var optionTextStyle = theme.textTheme.bodyMedium?.copyWith(
      fontFamily: 'Inter',
      color: theme.colorScheme.onPrimary,
      letterSpacing: 0.0,
    );

    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<TransactionType>(
          multiSelectionEnabled: true,
          emptySelectionAllowed: true,
          style: SegmentedButton.styleFrom(
            backgroundColor: theme.colorScheme.surface,
            selectedBackgroundColor: theme.colorScheme.secondary,
          ),
          showSelectedIcon: false,
          segments: TransactionType.values
              .where((type) => type != TransactionType.unknown)
              .map(
                (type) => ButtonSegment(
                  value: type,
                  label: Text(
                    type.label,
                    style: optionTextStyle,
                  ),
                ),
              )
              .toList(),
          selected:
              _selectedTransactionType != null ? _selectedTransactionType! : {},
          onSelectionChanged: (Set<TransactionType> selectedTypes) {
            setState(() {
              _selectedTransactionType =
                  selectedTypes.isNotEmpty ? selectedTypes : null;
            });
            _applyFilters();
          },
        ),
      ),
    );
  }

  Widget _buildAmountRangeFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRangeSlider(
          context: context,
          label: 'Fiat Amount Range',
          minValue: _minFiatAmount,
          maxValue: _maxFiatAmount,
          maxLimit: _maxFiatAmountLimit,
          onChanged: (values) {
            setState(() {
              _minFiatAmount = values.start;
              _maxFiatAmount = values.end;
            });
          },
          valueFormatter: (value) => value.toStringAsFixed(0),
        ),
        context.spacing.gapLg,
        _buildRangeSlider(
          context: context,
          label: 'Bitcoin Amount Range',
          minValue: _minBtcAmount,
          maxValue: _maxBtcAmount,
          maxLimit: _maxBtcAmountLimit,
          onChanged: (values) {
            setState(() {
              _minBtcAmount = values.start;
              _maxBtcAmount = values.end;
            });
          },
          valueFormatter: (value) => FormattingService.bitcoinAmount(value),
        ),
      ],
    );
  }

  Widget _buildRangeSlider({
    required BuildContext context,
    required String label,
    required double minValue,
    required double maxValue,
    required double maxLimit,
    required Function(RangeValues) onChanged,
    required String Function(double) valueFormatter,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            FieldLabel(label),
            Text(
              '${valueFormatter(minValue)} - ${valueFormatter(maxValue)}',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontSize: 12,
                  ),
            ),
          ],
        ),
        context.spacing.gapSm,
        RangeSlider(
          values: RangeValues(minValue, maxValue),
          min: 0,
          max: maxLimit,
          divisions: context.sizes.sliderDivisions,
          activeColor: Theme.of(context).colorScheme.primary,
          inactiveColor: Theme.of(context)
              .colorScheme
              .primary
              .withAlpha((0.3 * 255).round()),
          onChanged: onChanged,
          onChangeEnd: (_) => _applyFilters(),
        ),
      ],
    );
  }

  Widget _buildDateRangeFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('Time Period'),
        InkWell(
          onTap: () async {
            final picked = await showDateRangePicker(
              context: context,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
              initialDateRange: _selectedDateRange,
              builder: (context, child) {
                return child ?? const SizedBox();
              },
            );
            if (picked != null) {
              setState(() {
                _selectedDateRange = picked;
              });
              _applyFilters();
            }
          },
          child: Container(
            width: double.infinity,
            height: context.sizes.inputHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(context.radii.sm),
              border: Border.all(width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  Icon(
                    Icons.date_range,
                    size: context.sizes.iconMd,
                  ),
                  context.spacing.gapWSm,
                  Expanded(
                    child: Text(
                      _selectedDateRange != null
                          ? '${_selectedDateRange!.start.month}/${_selectedDateRange!.start.day}/${_selectedDateRange!.start.year} - ${_selectedDateRange!.end.month}/${_selectedDateRange!.end.day}/${_selectedDateRange!.end.year}'
                          : 'Select Date Range',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        _buildPeriodFilter(context)
      ],
    );
  }

  Widget _buildPeriodFilter(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: TimePeriod.values.map((period) {
        return ChoiceChip(
          showCheckmark: false,
          label: Text(period.label),
          selected: _selectedPeriod == period,
          onSelected: (selected) {
            setState(() {
              _selectedPeriod = selected ? period : null;
              _selectedDateRange = _selectedPeriod?.getDateRange();
            });
            _applyFilters();
          },
          selectedColor: Theme.of(context).colorScheme.secondary,
          labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontFamily: 'Inter',
                color: Theme.of(context).colorScheme.onPrimary,
                fontSize: 12,
                letterSpacing: 0.0,
              ),
          backgroundColor: const Color(0x1A4CAF50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.radii.lg),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTransactionSourceFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const FieldLabel('Transaction Source'),
        TransactionSourceTypeSelector(
          selectedType: _selectedSourceType,
          onTypeSelected: (selected) {
            setState(() {
              _selectedSourceType = selected;
            });
            _applyFilters();
          },
        ),
      ],
    );
  }

  Widget _buildFilterButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildButton(
          context,
          text: 'Reset Filters',
          onPressed: _resetFilters,
          isSecondary: true,
        ),
      ],
    );
  }

  Widget _buildButton(
    BuildContext context, {
    required String text,
    IconData? icon,
    required VoidCallback onPressed,
    bool isSecondary = false,
  }) {
    var theme = Theme.of(context);

    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isSecondary
            ? theme.colorScheme.secondary
            : theme.colorScheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(context.radii.lg),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, size: 15),
          if (icon != null) context.spacing.gapWSm,
          Text(
            text,
            style: theme.textTheme.labelMedium?.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }

  void _resetFilters() {
    setState(() {
      _selectedTransactionType = null;
      _minFiatAmount = 0;
      _maxFiatAmount = _maxFiatAmountLimit;
      _minBtcAmount = 0;
      _maxBtcAmount = _maxBtcAmountLimit;
      _selectedPeriod = null;
      _selectedDateRange = null;
      _selectedSourceType = null;
    });
    widget.onFilterReset();
    Navigator.pop(context);
  }

  void _applyFilters() {
    final filter = TransactionFilter(
      type: _selectedTransactionType,
      minFiatAmount: _minFiatAmount > 0 ? _minFiatAmount : null,
      maxFiatAmount:
          _maxFiatAmount < _maxFiatAmountLimit ? _maxFiatAmount : null,
      minBtcAmount: _minBtcAmount > 0 ? _minBtcAmount : null,
      maxBtcAmount: _maxBtcAmount < _maxBtcAmountLimit ? _maxBtcAmount : null,
      startDate: _selectedDateRange?.start,
      endDate: _selectedDateRange?.end,
      sourceType: _selectedSourceType,
    );

    widget.onFilterApplied(filter);
  }
}
