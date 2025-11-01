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
                  // TODO: Add total balance section
                  // _buildTotalBalanceSection(context),
                  // const SizedBox(height: 24),
                  // _buildFilterSection(context),
                  // const SizedBox(height: 24),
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
    var transactionTypes = ['Sent', 'Received', 'Failed', 'Pending'];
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
        FilterChoiceChip(values: transactionTypes),
      ],
    );
  }

  // Amount Range Filter
  Widget _buildAmountRangeFilter(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Amount Range',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                // color: const Color(0xFF14181B),
                fontSize: 14,
              ),
        ),
        const SizedBox(height: 8),
        Slider(
          value: _model.sliderValue ?? 500,
          min: 0,
          max: 1000,
          activeColor: const Color(0xFF19DB8A),
          inactiveColor: const Color(0x1A4B39EF),
          onChanged: (value) {
            setState(() {
              // _model.sliderValue = value;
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
                // color: const Color(0xFF14181B),
                fontSize: 14,
              ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _buildDatePicker(context, label: 'Start Date'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildDatePicker(context, label: 'End Date'),
            ),
          ],
        ),
      ],
    );
  }

  // Date Picker Widget
  Widget _buildDatePicker(BuildContext context, {required String label}) {
    return Container(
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
            Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 14,
                  ),
            ),
          ],
        ),
      ),
    );
  }

  // Transaction Source Filter
  Widget _buildTransactionSourceFilter(BuildContext context) {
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
        Container(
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
                  'All Sources',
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
            print('Reset Filters Pressed');
          },
          isSecondary: true,
        ),
        const SizedBox(width: 12),
        _buildButton(
          context,
          text: 'Apply Filters',
          onPressed: () {
            print('Apply Filters Pressed');
          },
        ),
      ],
    );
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
