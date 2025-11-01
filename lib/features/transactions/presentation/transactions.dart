import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/models/fiat_amount_dto.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';
import 'package:identity_demo/core/models/transaction_source_dto.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/core/services/notification_service.dart';
import 'package:identity_demo/core/utils/dependency_injection.dart';
import 'package:identity_demo/core/widgets/field_label.dart';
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
  final scaffoldKey = GlobalKey<ScaffoldState>();

  List<TransactionInfoDto> _transactions = [];
  bool _isLoading = false;
  bool _hasActiveFilter = false;

  // Sorting state
  SortOption _sortOption = SortOption.date;
  SortOrder _sortOrder = SortOrder.descending;

  // Filter state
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
          const SizedBox(height: 24),
          _buildFilterSection(context),
          const SizedBox(height: 24),
          if (_transactions.isEmpty && _hasActiveFilter)
            _buildNoResultsMessage(context)
          else
            TransactionsView(transactions: _transactions),
          const SizedBox(height: 24),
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
          });
        } else if (state is TransactionsFiltered) {
          setState(() {
            _isLoading = false;
            _transactions = state.transactions;
            _hasActiveFilter = state.hasActiveFilter;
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
    final totalBalance = _calculateTotalBalance();

    var content = Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FieldLabel('Net Fiat Value'),
                const SizedBox(height: 4),
                Text(
                  totalBalance,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        _buildPeriodSummary(context),
      ],
    );
    return ContentWrapper(child: content);
  }

  String _calculateTotalBalance() {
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

  Widget _buildPeriodSummary(BuildContext context) {
    var theme = Theme.of(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top label aligned with other FieldLabel usages in the page
            Row(
              children: [
                Expanded(
                  child: FieldLabel('Sort by'),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Row containing segmented sort buttons and the expand-filters button
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Stack(
                    children: [
                      // visual segmented control
                      SegmentedButton<SortOption>(
                        segments: SortOption.values.map((option) {
                          return ButtonSegment<SortOption>(
                            value: option,
                            label: Text(option.label,
                                style: const TextStyle(fontSize: 12)),
                          );
                        }).toList(),
                        selected: {_sortOption},
                        showSelectedIcon: false,
                        onSelectionChanged: (newSelection) {
                          // keep behavior for selection changes (user selecting a different option)
                          final sel = newSelection.isNotEmpty
                              ? newSelection.first
                              : _sortOption;
                          if (sel != _sortOption) {
                            setState(() {
                              _sortOption = sel;
                              _sortOrder = SortOrder.descending;
                            });
                            context
                                .read<TransactionBloc>()
                                .add(SortTransactions(_sortOption, _sortOrder));
                          }
                        },
                        style: SegmentedButton.styleFrom(
                          backgroundColor: theme.colorScheme.surface,
                          selectedBackgroundColor: theme.colorScheme.secondary,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                      ),

                      // transparent tap overlay per-segment so tapping the already-selected segment toggles order
                      Positioned.fill(
                        child: Row(
                          children: SortOption.values.map((option) {
                            return Expanded(
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  highlightColor: Colors.transparent,
                                  splashColor: Colors.transparent,
                                  onTap: () {
                                    setState(() {
                                      if (_sortOption == option) {
                                        _sortOrder = _sortOrder.toggle();
                                      } else {
                                        _sortOption = option;
                                        _sortOrder = SortOrder.descending;
                                      }
                                    });
                                    context.read<TransactionBloc>().add(
                                        SortTransactions(
                                            _sortOption, _sortOrder));
                                  },
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 1,
                  child: SizedBox(
                    height: 40,
                    child: ElevatedButton(
                      onPressed: () =>
                          setState(() => _filterExpanded = !_filterExpanded),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _filterExpanded
                            ? theme.colorScheme.secondary
                            : theme.colorScheme.surface,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Icon(
                        _filterExpanded ? Icons.expand_less : Icons.filter_list,
                        color: _filterExpanded
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.primary,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection(BuildContext context) {
    const sizedBox = SizedBox(height: 16);

    if (!_filterExpanded) {
      return const SizedBox.shrink();
    }

    return ContentWrapper(
      child: Column(
        children: [
          sizedBox,
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SectionHeader(
                title: 'Filter Transactions',
                icon: Icons.filter_alt_rounded,
              ),
              IconButton(
                onPressed: () => setState(() => _filterExpanded = false),
                icon: const Icon(Icons.close_rounded, size: 24),
              ),
            ],
          ),
          sizedBox,
          _buildTransactionTypeFilter(context),
          sizedBox,
          _buildAmountRangeFilter(context),
          sizedBox,
          _buildDateRangeFilter(context),
          sizedBox,
          _buildTransactionSourceFilter(context),
          sizedBox,
          _buildFilterButtons(context),
        ],
      ),
    );
  }

  Widget _buildTransactionTypeFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel('Transaction Type'),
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
        const SizedBox(height: 16),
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
        const SizedBox(height: 8),
        RangeSlider(
          values: RangeValues(minValue, maxValue),
          min: 0,
          max: maxLimit,
          divisions: 100,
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
        FieldLabel('Time Period'),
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
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(width: 1),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.date_range,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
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
        SizedBox(height: 16),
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
            borderRadius: BorderRadius.circular(20),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTransactionSourceFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel('Transaction Source'),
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
            const SizedBox(height: 16),
            Text(
              'No transactions match your filters',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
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
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) Icon(icon, size: 15),
          if (icon != null) const SizedBox(width: 8),
          Text(
            text,
            style: theme.textTheme.labelMedium?.copyWith(fontSize: 14),
          ),
        ],
      ),
    );
  }
}
