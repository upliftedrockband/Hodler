import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/constants/ui_constants.dart';
import 'package:identity_demo/core/models/fiat_amount_dto.dart';
import 'package:identity_demo/core/models/transaction_source_dto.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/core/services/notification_service.dart';
import 'package:identity_demo/core/utils/dependency_injection.dart';
import 'package:identity_demo/core/widgets/field_label.dart';
import 'package:identity_demo/core/widgets/removable_chip.dart';
import 'package:identity_demo/core/widgets/section_header.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_bloc.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_event.dart';
import 'package:identity_demo/features/transactions/presentation/transaction_source_type_selector.dart';
import 'package:identity_demo/features/transactions/presentation/transactions_view.dart';
import 'package:identity_demo/features/transactions/presentation/empty_transactions_view.dart';
import 'package:identity_demo/features/dashboard/presentation/wallets/wallet_connection_form.dart';
import 'package:identity_demo/features/dashboard/presentation/exchange/exchange_connection_wizard.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/portfolio_bloc.dart';
import 'package:identity_demo/features/dashboard/application/portfolio/portfolio_event.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/content_wrapper.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/page_wrapper.dart';
import '../application/transaction_bloc.dart';
import '../domain/transaction_info_dto.dart';
import '../domain/transaction_filter.dart';
import '../domain/transaction_type.dart';
import '../domain/sort_option.dart';
import '../domain/time_period.dart';
import 'add_transaction_form.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final notificationService = getIt<NotificationService>();
  bool _filterExpanded = false;
  bool _sortExpanded = false;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  List<TransactionInfoDto> _transactions = [];
  bool _isLoading = false;
  bool _hasActiveFilter = false;

  TransactionFilter _currentFilter = TransactionFilter.empty;
  SortOption _sortOption = SortOption.date;
  SortOrder _sortOrder = SortOrder.descending;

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
    _filterExpanded = false;
    context.read<TransactionBloc>().add(LoadTransactions());
  }

  @override
  Widget build(BuildContext context) {
    Widget viewContent;

    if (_isLoading) {
      viewContent = const LoadingIndicator();
    } else if (_transactions.isEmpty && !_hasActiveFilter) {
      viewContent = EmptyTransactionsView(
        onConnectCryptoWallet: _navigateToConnectWallet,
        onConnectCryptoExchange: _navigateToConnectExchange,
      );
    } else {
      viewContent = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildTotalBalanceSection(context),
          if (_filterExpanded || _sortExpanded) Gaps.gap24,
          _buildSortSection(context),
          if (_sortExpanded) Gaps.gap24,
          _buildFilterSection(context),
          if (_transactions.isEmpty && _hasActiveFilter) Gaps.gap24,
          if (_transactions.isEmpty && _hasActiveFilter)
            _buildNoResultsMessage(context)
          else
            TransactionsView(transactions: _transactions),
          Gaps.gap24,
        ],
      );
    }

    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is TransactionError) {
          notificationService.error(context, state.message);
        } else if (state is TransactionsLoaded) {
          setState(() {
            _isLoading = false;
            _transactions = state.transactions;
            _hasActiveFilter = false;
            _currentFilter = state.filter;
            _sortOption = state.sortOption;
            _sortOrder = state.sortOrder;
            _syncFilterControlsFromFilter(state.filter);
          });
        } else if (state is TransactionsFiltered) {
          setState(() {
            _isLoading = false;
            _transactions = state.transactions;
            _hasActiveFilter = state.hasActiveFilter;
            _currentFilter = state.filter;
            _sortOption = state.sortOption;
            _sortOrder = state.sortOrder;
            _syncFilterControlsFromFilter(state.filter);
          });
        } else if (state is TransactionAdded) {
          notificationService.success(
              context, 'Transactions added successfully');
          setState(() {
            _isLoading = false;
          });
        } else if (state is TransactionUpdated) {
          notificationService.success(
              context, 'Transaction updated successfully');
          setState(() {
            _isLoading = false;
          });
        } else if (state is TransactionDeleted) {
          notificationService.success(
              context, 'Transaction deleted successfully');
          setState(() {
            _isLoading = false;
          });
        }
      },
      child: PageWrapper(
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: Scaffold(
            key: scaffoldKey,
            body: RefreshIndicator(
              onRefresh: () async {
                context.read<TransactionBloc>().add(LoadTransactions());
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: viewContent,
              ),
            ),
            floatingActionButton: FloatingActionButton(
              backgroundColor: Theme.of(context).colorScheme.secondary,
              child: const Icon(Icons.add, size: 30),
              onPressed: () => _onAddTransaction(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTotalBalanceSection(BuildContext context) {
    final netFiatSpent = _calculateNetFiatSpent();
    // TODO: USE CURRENT BTC PRICE TO CALCULATE CURRENT FIAT VALUE
    // final currentFiatValue = _transactions.isNotEmpty
    //     ? _transactions
    //         .map((t) => t.fiatAmount.amount)
    //         .reduce((a, b) => a + b)
    //         .toStringAsFixed(2)
    //     : '-';

    var content = Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Net Fiat Spent',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text(
                  netFiatSpent,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                // Text(
                //   'Current Fiat Value',
                //   style: Theme.of(context).textTheme.labelLarge,
                // ),
                // Text(
                //   currentFiatValue,
                //   style: Theme.of(context).textTheme.headlineSmall,
                // ),
              ],
            ),
            Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.onSurface,
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(UiConstants.radiusMd),
                  ),
                  child: IconButton(
                    onPressed: () => setState(
                      () => _sortExpanded = !_sortExpanded,
                    ),
                    icon: const Icon(Icons.swap_vert_outlined),
                  ),
                ),
                Gaps.gapW8,
                DecoratedBox(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.onSurface,
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(UiConstants.radiusMd),
                  ),
                  child: IconButton(
                    onPressed: () => setState(
                      () => _filterExpanded = !_filterExpanded,
                    ),
                    icon: const Icon(Icons.filter_alt),
                  ),
                ),
              ],
            ),
          ],
        ),
        // Active filter chips
        if (!_currentFilter.isEmpty) ...[
          Gaps.gap12,
          Align(
            alignment: Alignment.centerLeft,
            child: _buildActiveFilterChips(context, _currentFilter),
          ),
        ],
      ],
    );
    return ContentWrapper(child: content);
  }

  // Build chips for active filters with ability to clear each filter independently
  Widget _buildActiveFilterChips(
      BuildContext context, TransactionFilter filter) {
    final chips = <Widget>[];

    // Transaction types - one chip per type
    if (filter.type != null && filter.type!.isNotEmpty) {
      for (final t in filter.type!) {
        chips.add(RemovableChip(
          label: t.label,
          onDeleted: () {
            final newSet = {...filter.type!}..remove(t);
            setState(() {
              // sync local UI selection
              if (_selectedTransactionType != null) {
                _selectedTransactionType = {..._selectedTransactionType!}
                  ..remove(t);
                if (_selectedTransactionType!.isEmpty) {
                  _selectedTransactionType = null;
                }
              }
            });
            final updated = filter.copyWith(
              type: newSet.isEmpty ? null : newSet,
              clearType: newSet.isEmpty,
            );
            context.read<TransactionBloc>().add(FilterTransactions(updated));
          },
        ));
      }
    }

    // Fiat amount min/max
    if (filter.minFiatAmount != null) {
      chips.add(RemovableChip(
        label: 'Fiat ≥ ${filter.minFiatAmount!.toStringAsFixed(0)}',
        onDeleted: () {
          setState(() {
            _minFiatAmount = 0;
          });
          final updated = filter.copyWith(clearMinFiatAmount: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }
    if (filter.maxFiatAmount != null) {
      chips.add(RemovableChip(
        label: 'Fiat ≤ ${filter.maxFiatAmount!.toStringAsFixed(0)}',
        onDeleted: () {
          setState(() {
            _maxFiatAmount = _maxFiatAmountLimit;
          });
          final updated = filter.copyWith(clearMaxFiatAmount: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }

    // BTC amount min/max
    if (filter.minBtcAmount != null) {
      chips.add(RemovableChip(
        label: 'BTC ≥ ${FormattingService.bitcoinAmount(filter.minBtcAmount!)}',
        onDeleted: () {
          setState(() {
            _minBtcAmount = 0;
          });
          final updated = filter.copyWith(clearMinBtcAmount: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }
    if (filter.maxBtcAmount != null) {
      chips.add(RemovableChip(
        label: 'BTC ≤ ${FormattingService.bitcoinAmount(filter.maxBtcAmount!)}',
        onDeleted: () {
          setState(() {
            _maxBtcAmount = _maxBtcAmountLimit;
          });
          final updated = filter.copyWith(clearMaxBtcAmount: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }

    // Date range (single chip clears both start and end)
    if (filter.startDate != null || filter.endDate != null) {
      final df = DateFormat.Md().add_y();
      final start =
          filter.startDate != null ? df.format(filter.startDate!) : '';
      final end = filter.endDate != null ? df.format(filter.endDate!) : '';
      final label = (start.isNotEmpty && end.isNotEmpty)
          ? 'Date: $start - $end'
          : (start.isNotEmpty)
              ? 'Date: since $start'
              : 'Date: until $end';
      chips.add(RemovableChip(
        label: label,
        onDeleted: () {
          setState(() {
            _selectedDateRange = null;
            _selectedPeriod = null;
          });
          final updated = filter.copyWith(
            clearStartDate: true,
            clearEndDate: true,
          );
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }

    // Source type
    if (filter.sourceType != null) {
      final label = 'Source: ${filter.sourceType!.name}';
      chips.add(RemovableChip(
        label: label,
        onDeleted: () {
          setState(() {
            _selectedSourceType = null;
          });
          final updated = filter.copyWith(clearSourceType: true);
          context.read<TransactionBloc>().add(FilterTransactions(updated));
        },
      ));
    }

    if (chips.isEmpty) return const SizedBox.shrink();

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: chips,
    );
  }

  String _calculateNetFiatSpent() {
    double balance = 0.0;
    if (_transactions.isEmpty) {
      return '-';
    }

    for (var transaction in _transactions) {
      if (transaction.type.isReceiveOrBuy) {
        balance += transaction.fiatAmount.amount;
      } else if (transaction.type.isSendOrSell) {
        balance -= transaction.fiatAmount.amount;
      }
    }

    final currency = _transactions.first.fiatAmount.fiatCurrency;
    return FiatAmountDto(amount: balance, fiatCurrency: currency).toString();
  }

  Widget _buildSortSection(BuildContext context) {
    if (!_sortExpanded) {
      return const SizedBox.shrink();
    }

    return ContentWrapper(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SectionHeader(
                title: 'Sort Transactions',
                icon: Icons.swap_vert,
              ),
              IconButton(
                onPressed: () => setState(() => _sortExpanded = false),
                icon: const Icon(Icons.close_rounded,
                    size: UiConstants.iconSizeLg),
              ),
            ],
          ),
          Gaps.gap16,
          _buildSortingButton(context),
        ],
      ),
    );
  }

  Widget _buildSortingButton(BuildContext context) {
    var theme = Theme.of(context);
    final options = SortOption.values;
    final isSelected = options.map((o) => o == _sortOption).toList();
    var optionTextStyle = theme.textTheme.bodyMedium?.copyWith(
      fontFamily: 'Inter',
      color: theme.colorScheme.onPrimary,
      letterSpacing: 0.0,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // Make each toggle the same width by dividing available width
        final int count = options.length;
        final double totalWidth = constraints.maxWidth;
        const double borderW = 1.0; // matches ToggleButtons.borderWidth
        // Account for outer borders (left+right) and internal separators between buttons
        final double reservedForBorders =
            count > 0 ? borderW * (count + 1) : 0.0;
        const double safety = 2.0; // prevent fractional rounding overflow
        final double contentWidth =
            (totalWidth - reservedForBorders - safety).clamp(0.0, totalWidth);
        final double buttonWidth =
            count > 0 ? (contentWidth / count).floorToDouble() : 0.0;

        return ToggleButtons(
          isSelected: isSelected,
          onPressed: (index) {
            final selectedOption = options[index];
            setState(() {
              if (_sortOption == selectedOption) {
                _sortOrder = _sortOrder.toggle();
              } else {
                _sortOption = selectedOption;
                _sortOrder = SortOrder.descending;
              }
            });
            context
                .read<TransactionBloc>()
                .add(SortTransactions(_sortOption, _sortOrder));
          },
          borderRadius: BorderRadius.circular(UiConstants.radiusLg),
          borderWidth: borderW,
          // Tight width ensures children cannot grow beyond available space
          constraints: BoxConstraints.tightFor(
            width: buttonWidth,
            height: 40,
          ),
          children: options.map((option) {
            final selected = option == _sortOption;
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
                  if (selected) Gaps.gapW8,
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
    );
  }

  Widget _buildFilterSection(BuildContext context) {
    if (!_filterExpanded) {
      return const SizedBox.shrink();
    }

    return ContentWrapper(
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SectionHeader(
                title: 'Filter Transactions',
                icon: Icons.filter_alt_rounded,
              ),
              IconButton(
                onPressed: () => setState(() => _filterExpanded = false),
                icon: const Icon(Icons.close_rounded,
                    size: UiConstants.iconSizeLg),
              ),
            ],
          ),
          Gaps.gap16,
          _buildTransactionTypeFilter(context),
          Gaps.gap16,
          _buildAmountRangeFilter(context),
          Gaps.gap16,
          _buildDateRangeFilter(context),
          Gaps.gap16,
          _buildTransactionSourceFilter(context),
          Gaps.gap16,
          _buildFilterButtons(context),
        ],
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
        Gaps.gap16,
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
        Gaps.gap8,
        RangeSlider(
          values: RangeValues(minValue, maxValue),
          min: 0,
          max: maxLimit,
          divisions: UiConstants.sliderDivisions,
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
            height: UiConstants.inputHeight,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(UiConstants.radiusSm),
              border: Border.all(width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.date_range,
                    size: UiConstants.iconSizeMd,
                  ),
                  Gaps.gapW8,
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

  // Recreate the period filter control (choice chips) used elsewhere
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
            borderRadius: BorderRadius.circular(UiConstants.radiusLg),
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

  Widget _buildNoResultsMessage(BuildContext context) {
    return ContentWrapper(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.filter_alt_off,
              size: 64,
              color: Theme.of(context)
                  .colorScheme
                  .primary
                  .withAlpha((0.5 * 255).round()),
            ),
            Gaps.gap16,
            Text(
              'No transactions match your filters',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              textAlign: TextAlign.center,
            ),
            Gaps.gap8,
            Text(
              'Try adjusting your filter criteria',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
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
    context.read<TransactionBloc>().add(
          FilterTransactions(TransactionFilter.empty),
        );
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

    context.read<TransactionBloc>().add(FilterTransactions(filter));
  }

  void _navigateToConnectWallet() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ConnectWalletForm(
          onSubmit: (address, name, emoji, color) {
            context.read<PortfolioBloc>().add(
                  ConnectWallet(
                    address,
                    name,
                    emoji,
                    FormattingService.colorToHex(color),
                  ),
                );
            Navigator.pop(context);
            context.read<TransactionBloc>().add(LoadTransactions());
          },
        ),
      ),
    );
  }

  void _navigateToConnectExchange() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => ExchangeConnectionWizard(
        onConnect: (exchangeType, apiKey, secret) {
          context.read<ExchangeBloc>().add(
                ConnectExchange(
                  cryptoExchangeId: exchangeType,
                  apiKey: apiKey,
                  secret: secret,
                ),
              );
          Navigator.pop(context);
          context.read<TransactionBloc>().add(LoadTransactions());
        },
      ),
    );
  }

  void _onAddTransaction(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddTransactionForm()),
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
          borderRadius: BorderRadius.circular(UiConstants.radiusLg),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, size: 15),
          if (icon != null) Gaps.gapW8,
          Text(
            text,
            style: theme.textTheme.labelMedium?.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }

  // Keep filter UI in sync with Bloc filter state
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
      _selectedPeriod = null; // custom selection overrides quick periods
    } else {
      _selectedDateRange = null;
      // don't force a period automatically
    }
  }
}
