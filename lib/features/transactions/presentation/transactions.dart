import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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

  // Filter state
  static const double _maxAmountLimit = 10000;
  String? _selectedTransactionType;
  double _minAmount = 0;
  double _maxAmount = _maxAmountLimit;
  DateTime? _startDate;
  DateTime? _endDate;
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
    var viewContent = _isLoading
        ? const LoadingIndicator()
        : _transactions.isEmpty
            ? EmptyTransactionsView(
                onConnectCryptoWallet: () => {},
                onConnectCryptoExchange: () => {},
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildTotalBalanceSection(context),
                  const SizedBox(height: 24),
                  _buildFilterSection(context),
                  const SizedBox(height: 24),
                  TransactionsView(transactions: _transactions),
                  const SizedBox(height: 24),
                ],
              );

    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is TransactionError) {
          notificationService.error(context, state.message);
        } else if (state is TransactionsLoaded) {
          setState(() {
            _isLoading = false;
            _transactions = state.transactions;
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
                        // color: const Color(0xFF57636C),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$12,458.00',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        // color: const Color(0xFF14181B),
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
                // color: Color(0xFF14181B),
                size: 24,
              ),
              style: IconButton.styleFrom(
                // backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: const BorderSide(
                    // color: Color(0xFFE0E3E7),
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

  // Period Summary Widget
  Widget _buildPeriodSummary(BuildContext context) {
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
                        // color: const Color(0xFF14181B),
                        fontSize: 14,
                      ),
                ),
                Row(
                  children: [
                    Text(
                      'Sort by: Date',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            // color: const Color(0xFF57636C),
                            fontSize: 12,
                          ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      // color: Color(0xFF57636C),
                      size: 20,
                    ),
                  ],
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
                        // color: const Color(0xFF14181B),
                        fontSize: 16,
                      ),
                ),
                Text(
                  '+\$2,145.00',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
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
    var transactionTypes = ['Buy', 'Sell', 'Sent', 'Received'];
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
          },
        ),
      ],
    );
  }

  // Amount Range Filter
  Widget _buildAmountRangeFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Amount Range',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                  ),
            ),
            Text(
              '\$${_minAmount.toStringAsFixed(0)} - \$${_maxAmount.toStringAsFixed(0)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        RangeSlider(
          values: RangeValues(_minAmount, _maxAmount),
          min: 0,
          max: _maxAmountLimit,
          divisions: 100,
          activeColor: Theme.of(context).colorScheme.primary,
          inactiveColor: Theme.of(context).colorScheme.primary.withOpacity(0.3),
          onChanged: (values) {
            setState(() {
              _minAmount = values.start;
              _maxAmount = values.end;
            });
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
        Row(
          children: [
            Expanded(
              child: _buildDatePicker(
                context,
                label: 'Start Date',
                selectedDate: _startDate,
                onDateSelected: (date) {
                  setState(() {
                    _startDate = date;
                  });
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDatePicker(
                context,
                label: 'End Date',
                selectedDate: _endDate,
                onDateSelected: (date) {
                  setState(() {
                    _endDate = date;
                  });
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // Date Picker Widget
  Widget _buildDatePicker(BuildContext context,
      {required String label, DateTime? selectedDate, Function(DateTime)? onDateSelected}) {
    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: selectedDate ?? DateTime.now(),
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (picked != null && onDateSelected != null) {
          onDateSelected(picked);
        }
      },
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  selectedDate != null
                      ? '${selectedDate.month}/${selectedDate.day}/${selectedDate.year}'
                      : label,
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

  // Filter Buttons
  Widget _buildFilterButtons(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        _buildButton(
          context,
          text: 'Reset',
          onPressed: () {
            setState(() {
              _selectedTransactionType = null;
              _minAmount = 0;
              _maxAmount = _maxAmountLimit;
              _startDate = null;
              _endDate = null;
              _selectedSource = null;
            });
            context.read<TransactionBloc>().add(
                  FilterTransactions(TransactionFilter.empty),
                );
          },
          isSecondary: true,
        ),
        const SizedBox(width: 12),
        _buildButton(
          context,
          text: 'Apply Filters',
          onPressed: () {
            _applyFilters();
          },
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
      minAmount: _minAmount > 0 ? _minAmount : null,
      maxAmount: _maxAmount < _maxAmountLimit ? _maxAmount : null,
      startDate: _startDate,
      endDate: _endDate,
      source: _selectedSource,
    );

    context.read<TransactionBloc>().add(FilterTransactions(filter));

    setState(() {
      _filterExpanded = false;
    });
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
