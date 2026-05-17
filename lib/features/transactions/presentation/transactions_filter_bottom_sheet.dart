import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/widgets/field_label.dart';
import 'package:hodler/core/widgets/responsive_max_width.dart';
import 'package:hodler/features/transactions/presentation/transaction_source_type_selector.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/time_period.dart';
import '../domain/transaction_filter.dart';
import '../domain/transaction_type.dart';

class TransactionsFilterBottomSheet extends StatefulWidget {
  final TransactionFilter currentFilter;
  final Function(TransactionFilter) onFilterApplied;
  final VoidCallback onFilterReset;

  const TransactionsFilterBottomSheet({
    super.key,
    required this.currentFilter,
    required this.onFilterApplied,
    required this.onFilterReset,
  });

  @override
  State<TransactionsFilterBottomSheet> createState() =>
      _TransactionsFilterBottomSheetState();
}

class _TransactionsFilterBottomSheetState
    extends State<TransactionsFilterBottomSheet> {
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
      ),
    );
  }

  Widget _buildTransactionTypeFilter(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(l10n.transactionType),
        _buildTransactionTypeSegmentedControl(),
      ],
    );
  }

  Widget _buildTransactionTypeSegmentedControl() {
    var theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(10.0),
      child: SizedBox(
        width: double.infinity,
        child: SegmentedButton<TransactionType>(
          multiSelectionEnabled: true,
          emptySelectionAllowed: true,
          showSelectedIcon: false,
          segments: TransactionType.values
              .where((type) => type != TransactionType.unknown)
              .map(
                (type) => ButtonSegment(
                  value: type,
                  label: Text(
                    type.label,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: (_selectedTransactionType?.contains(type) ?? false)
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurface,
                      letterSpacing: 0.0,
                    ),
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
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRangeSlider(
          context: context,
          label: l10n.fiatAmountRange,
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
          label: l10n.bitcoinAmountRange,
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
          labels:
              RangeLabels(valueFormatter(minValue), valueFormatter(maxValue)),
          divisions: context.sizes.sliderDivisions,
          activeColor: Theme.of(context).colorScheme.secondary,
          onChanged: onChanged,
          onChangeEnd: (_) => _applyFilters(),
        ),
      ],
    );
  }

  Widget _buildDateRangeFilter(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(l10n.timePeriod),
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
                          : l10n.selectDateRange,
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
                color: _selectedPeriod == period
                    ? Theme.of(context).colorScheme.onPrimary
                    : Theme.of(context).colorScheme.onSurface,
                fontSize: 12,
                letterSpacing: 0.0,
              ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(context.radii.lg),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTransactionSourceFilter(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(l10n.transactionSource),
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
    final l10n = AppLocalizations.of(context)!;
    return _buildButton(
      context,
      text: l10n.resetFilters,
      onPressed: _resetFilters,
      isSecondary: true,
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
    return ResponsiveMaxWidth(
      child: ElevatedButton(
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
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.onPrimary,
              ),
            ),
          ],
        ),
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
