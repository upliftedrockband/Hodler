import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';
import 'package:identity_demo/core/services/notification_service.dart';
import 'package:identity_demo/core/utils/dependency_injection.dart';
import 'package:identity_demo/features/transactions/presentation/transactions_view.dart';
import 'package:identity_demo/features/transactions/presentation/empty_transactions_view.dart';

import '../../../core/widgets/content_wrapper.dart';
import '../../../core/widgets/filter_choice_chip.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/page_wrapper.dart';
import '../application/transaction_bloc.dart';
import '../domain/transaction_info_dto.dart';
import '../domain/transaction_filter.dart';
import '../domain/transaction_type.dart';
import 'add_transaction_form.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final notificationService = getIt<NotificationService>();
  late TransactionsOverviewModel _model;
  bool _filterExpanded = false;
  final scaffoldKey = GlobalKey<ScaffoldState>();

  List<TransactionInfoDto> _transactions = [];
  bool _isLoading = false;
  bool _hasActiveFilter = false;
  String _sortBy = 'Date';

  // Filter state
  static const double _maxFiatAmountLimit = 10000;
  static const double _maxBtcAmountLimit = 1.0;
  String? _selectedTransactionType;
  double _minFiatAmount = 0;
  double _maxFiatAmount = _maxFiatAmountLimit;
  double _minBtcAmount = 0;
  double _maxBtcAmount = _maxBtcAmountLimit;
  DateTimeRange? _selectedDateRange;
  String? _selectedSource;

  @override
  void initState() {
    super.initState();
    _model = TransactionsOverviewModel();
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
        onConnectCryptoWallet: () => {},
        onConnectCryptoExchange: () => {},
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
            _sortTransactions();
          });
        } else if (state is TransactionsFiltered) {
          setState(() {
            _isLoading = false;
            _transactions = state.transactions;
            _hasActiveFilter = state.hasActiveFilter;
            _sortTransactions();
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

  // Total Balance Section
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
                Text(
                  'Total Balance',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                ),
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
            IconButton(
              onPressed: () {
                setState(() {
                  _filterExpanded = !_filterExpanded;
                });
              },
              icon: const Icon(
                Icons.filter_list,
                size: 24,
              ),
              style: IconButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(
                    width: 1,
                  ),
                ),
                padding: const EdgeInsets.all(12),
              ),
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
    if (_transactions.isEmpty) {
      return '\$0.00';
    }

    double balance = 0.0;
    for (var transaction in _transactions) {
      if (transaction.type.isReceiveOrBuy) {
        balance += transaction.fiatAmount.amount;
      } else if (transaction.type.isSendOrSell) {
        balance -= transaction.fiatAmount.amount;
      }
    }

    final currencySymbol = _transactions.first.fiatAmount.fiatCurrency.symbol;
    return '${currencySymbol}${balance.toStringAsFixed(2)}';
  }

  // Period Summary Widget
  Widget _buildPeriodSummary(BuildContext context) {
    final weekBalance = _calculateWeekBalance();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Period Summary',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                      ),
                ),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    setState(() {
                      _sortBy = value;
                      _sortTransactions();
                    });
                  },
                  itemBuilder: (context) => ['Date', 'Amount', 'Type']
                      .map((sort) => PopupMenuItem<String>(
                            value: sort,
                            child: Text(sort),
                          ))
                      .toList(),
                  child: Row(
                    children: [
                      Text(
                        'Sort by: $_sortBy',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                            ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'This Week',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontSize: 16,
                      ),
                ),
                Text(
                  weekBalance,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: weekBalance.startsWith('+')
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.error,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _calculateWeekBalance() {
    if (_transactions.isEmpty) {
      return '\$0.00';
    }

    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));

    double balance = 0.0;
    for (var transaction in _transactions) {
      if (transaction.timestamp.isAfter(weekAgo)) {
        if (transaction.type.isReceiveOrBuy) {
          balance += transaction.fiatAmount.amount;
        } else if (transaction.type.isSendOrSell) {
          balance -= transaction.fiatAmount.amount;
        }
      }
    }

    final currencySymbol = _transactions.first.fiatAmount.fiatCurrency.symbol;
    final sign = balance >= 0 ? '+' : '';
    return '$sign$currencySymbol${balance.toStringAsFixed(2)}';
  }

  void _sortTransactions() {
    setState(() {
      switch (_sortBy) {
        case 'Date':
          _transactions.sort((a, b) => b.timestamp.compareTo(a.timestamp));
          break;
        case 'Amount':
          _transactions.sort((a, b) =>
              b.fiatAmount.amount.abs().compareTo(a.fiatAmount.amount.abs()));
          break;
        case 'Type':
          _transactions.sort((a, b) => a.type.label.compareTo(b.type.label));
          break;
      }
    });
  }

  // Filter Section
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
              Text(
                'Filter Transactions',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      // color: const Color(0xFF14181B),
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              IconButton(
                onPressed: () {
                  setState(() {
                    _filterExpanded = false;
                  });
                },
                icon: const Icon(
                  Icons.close_rounded,
                  size: 24,
                ),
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

  // Transaction Type Filter
  Widget _buildTransactionTypeFilter(BuildContext context) {
    final transactionTypes = TransactionType.values
        .where((type) => type != TransactionType.unknown)
        .map((type) => type.label)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Transaction Type',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14,
              ),
        ),
        const SizedBox(height: 8),
        FilterChoiceChip(
          values: transactionTypes,
          selectedValue: _selectedTransactionType,
          onSelectionChanged: (value) {
            setState(() {
              _selectedTransactionType = value;
            });
            _applyFilters();
          },
        ),
      ],
    );
  }

  // Fiat Amount Range Filter
  Widget _buildAmountRangeFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Fiat Amount Range
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Fiat Amount Range',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                  ),
            ),
            Text(
              '\$${_minFiatAmount.toStringAsFixed(0)} - \$${_maxFiatAmount.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        RangeSlider(
          values: RangeValues(_minFiatAmount, _maxFiatAmount),
          min: 0,
          max: _maxFiatAmountLimit,
          divisions: 100,
          activeColor: Theme.of(context).colorScheme.primary,
          inactiveColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
          onChanged: (values) {
            setState(() {
              _minFiatAmount = values.start;
              _maxFiatAmount = values.end;
            });
          },
          onChangeEnd: (values) {
            _applyFilters();
          },
        ),
        const SizedBox(height: 16),
        // Bitcoin Amount Range
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Bitcoin Amount Range',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                  ),
            ),
            Text(
              '${_minBtcAmount.toStringAsFixed(4)} - ${_maxBtcAmount.toStringAsFixed(4)} BTC',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        RangeSlider(
          values: RangeValues(_minBtcAmount, _maxBtcAmount),
          min: 0,
          max: _maxBtcAmountLimit,
          divisions: 100,
          activeColor: Theme.of(context).colorScheme.primary,
          inactiveColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
          onChanged: (values) {
            setState(() {
              _minBtcAmount = values.start;
              _maxBtcAmount = values.end;
            });
          },
          onChangeEnd: (values) {
            _applyFilters();
          },
        ),
      ],
    );
  }

  // Date Range Filter
  Widget _buildDateRangeFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Date Range',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14,
              ),
        ),
        const SizedBox(height: 8),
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
      ],
    );
  }

  // Transaction Source Filter
  Widget _buildTransactionSourceFilter(BuildContext context) {
    final sources = ['All Sources', 'Wallet', 'Crypto Exchange'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Transaction Source',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14,
              ),
        ),
        const SizedBox(height: 8),
        PopupMenuButton<String>(
          onSelected: (value) {
            setState(() {
              _selectedSource = value;
            });
            _applyFilters();
          },
          itemBuilder: (context) => sources
              .map((source) => PopupMenuItem<String>(
                    value: source,
                    child: Text(source),
                  ))
              .toList(),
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
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedSource ?? 'All Sources',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 14,
                        ),
                  ),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // No Results Message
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
              color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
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

  // Filter Buttons
  Widget _buildFilterButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildButton(
          context,
          text: 'Reset Filters',
          onPressed: () {
            setState(() {
              _selectedTransactionType = null;
              _minFiatAmount = 0;
              _maxFiatAmount = _maxFiatAmountLimit;
              _minBtcAmount = 0;
              _maxBtcAmount = _maxBtcAmountLimit;
              _selectedDateRange = null;
              _selectedSource = null;
            });
            context.read<TransactionBloc>().add(
                  FilterTransactions(TransactionFilter.empty),
                );
          },
          isSecondary: true,
        ),
      ],
    );
  }

  void _applyFilters() {
    TransactionType? type;
    if (_selectedTransactionType != null) {
      type = TransactionTypeExtension.fromValue(
        _selectedTransactionType!.toLowerCase(),
      );
    }

    final filter = TransactionFilter(
      type: type,
      minFiatAmount: _minFiatAmount > 0 ? _minFiatAmount : null,
      maxFiatAmount:
          _maxFiatAmount < _maxFiatAmountLimit ? _maxFiatAmount : null,
      minBtcAmount: _minBtcAmount > 0 ? _minBtcAmount : null,
      maxBtcAmount: _maxBtcAmount < _maxBtcAmountLimit ? _maxBtcAmount : null,
      startDate: _selectedDateRange?.start,
      endDate: _selectedDateRange?.end,
      source: _selectedSource,
    );

    context.read<TransactionBloc>().add(FilterTransactions(filter));
  }

  void _onAddTransaction(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddTransactionForm()),
    );
  }

  // Reusable Button Widget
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

class TransactionsOverviewModel {
  String? choiceChipsValue;
  double? sliderValue;
}
