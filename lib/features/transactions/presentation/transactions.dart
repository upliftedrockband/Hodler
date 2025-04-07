import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/extensions/widget_extensions.dart';

import '../../../core/widgets/content_wrapper.dart';
import '../../../core/widgets/filter_choice_chip.dart';
import '../../../core/widgets/page_wrapper.dart';
import '../../../core/widgets/section_header.dart';
import '../application/transaction_bloc.dart';
import 'add_transaction_form.dart';

class TransactionsPage extends StatefulWidget {
  const TransactionsPage({super.key});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  late TransactionsOverviewModel _model;
  bool _filterExpanded = false;

  final scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _model = TransactionsOverviewModel();
    _filterExpanded = false;
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageWrapper(
      child: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
          FocusManager.instance.primaryFocus?.unfocus();
        },
        child: Scaffold(
          key: scaffoldKey,
          // backgroundColor: Colors.white,
          body: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildTotalBalanceSection(context),
                const SizedBox(height: 24),
                _buildFilterSection(context),
                const SizedBox(height: 24),
                _buildRecentTransactionsSection(context),
                const SizedBox(height: 24),
                // TODO: Add Graphics if empty
                // _buildNoTransactionsSection(context),
              ],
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

  // Recent Transactions Section
  Widget _buildRecentTransactionsSection(BuildContext context) {
    var transactions = [
      _buildTransactionItem(
        context,
        icon: Icons.arrow_upward,
        title: 'Sent Bitcoin',
        amount: '0.0234 BTC',
        fiatAmount: '-\$1,234.56',
        marketPrice: '\$52,750',
        color: const Color(0xFF19DB8A),
      ),
      _buildTransactionItem(
        context,
        icon: Icons.arrow_downward,
        title: 'Received Bitcoin',
        amount: '0.0158 BTC',
        fiatAmount: '+\$832.45',
        marketPrice: '\$52,687',
        color: const Color(0xFF36B4FF),
      ),
      _buildTransactionItem(
        context,
        icon: Icons.swap_horiz,
        title: 'Converted to ETH',
        amount: '0.0089 BTC',
        fiatAmount: '-\$469.23',
        marketPrice: '\$52,722',
        color: const Color(0xFFFFA130),
      ),
      _buildTransactionItem(
        context,
        icon: Icons.swap_horiz,
        title: 'Converted to ETH',
        amount: '0.0089 BTC',
        fiatAmount: '-\$469.23',
        marketPrice: '\$52,722',
        color: const Color(0xFFFFA130),
      ),
      _buildTransactionItem(
        context,
        icon: Icons.swap_horiz,
        title: 'Converted to ETH',
        amount: '0.0089 BTC',
        fiatAmount: '-\$469.23',
        marketPrice: '\$52,722',
        color: const Color(0xFFFFA130),
      ),
      _buildTransactionItem(
        context,
        icon: Icons.swap_horiz,
        title: 'Converted to ETH',
        amount: '0.0089 BTC',
        fiatAmount: '-\$469.23',
        marketPrice: '\$52,722',
        color: const Color(0xFFFFA130),
      ),
      _buildTransactionItem(
        context,
        icon: Icons.swap_horiz,
        title: 'Converted to ETH',
        amount: '0.0089 BTC',
        fiatAmount: '-\$469.23',
        marketPrice: '\$52,722',
        color: const Color(0xFFFFA130),
      ),
      _buildTransactionItem(
        context,
        icon: Icons.swap_horiz,
        title: 'Converted to ETH',
        amount: '0.0089 BTC',
        fiatAmount: '-\$469.23',
        marketPrice: '\$52,722',
        color: const Color(0xFFFFA130),
      ),
      _buildTransactionItem(
        context,
        icon: Icons.swap_horiz,
        title: 'Converted to ETH',
        amount: '0.0089 BTC',
        fiatAmount: '-\$469.23',
        marketPrice: '\$52,722',
        color: const Color(0xFFFFA130),
      ),
      _buildTransactionItem(
        context,
        icon: Icons.swap_horiz,
        title: 'Converted to ETH',
        amount: '0.0089 BTC',
        fiatAmount: '-\$469.23',
        marketPrice: '\$52,722',
        color: const Color(0xFFFFA130),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Recent Transactions',
            icon: Icons.monetization_on,
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 400,
            child: ListView(
              padding: EdgeInsets.zero,
              primary: false,
              shrinkWrap: true,
              children: transactions.divide(const SizedBox(height: 8)),
            ),
          ),
        ],
      ),
    );
  }

  // Transaction Item Widget
  Widget _buildTransactionItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String amount,
    required String fiatAmount,
    required String marketPrice,
    required Color color,
  }) {
    return Dismissible(
      key: Key(title + amount),
      background: Container(
        color: Theme.of(context).colorScheme.error,
        alignment: Alignment.centerLeft,
        child: const Padding(
          padding: EdgeInsets.only(left: 20),
          child: Icon(Icons.delete, color: Colors.white),
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          bool? confirmDelete = await showDialog<bool>(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Confirm Deletion'),
                content:
                    Text('Are you sure you want to delete this transaction?'),
                actions: <Widget>[
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                    child: Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(true);
                    },
                    child: Text('Delete'),
                  ),
                ],
              );
            },
          );

          if (confirmDelete == true) {
            context.read<TransactionBloc>().add(DeleteTransaction(title));
            return true;
          }
        }

        return false;
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: Theme.of(context).colorScheme.tertiary,
            width: 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      icon,
                      color: color,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              // color: const Color(0xFF14181B),
                              fontSize: 16,
                            ),
                      ),
                      Text(
                        amount,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              // color: const Color(0xFF57636C),
                              fontSize: 12,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    fiatAmount,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: fiatAmount.startsWith('-')
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.primary,
                          fontSize: 16,
                        ),
                  ),
                  Text(
                    'Market: $marketPrice',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF57636C),
                          fontSize: 12,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // No Transactions Section
  Widget _buildNoTransactionsSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                'assets/empty_states/astronaut_confused..svg',
                width: 200,
                height: 200,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 16),
              Text(
                'No Transactions Found',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: const Color(0xFF14181B),
                      fontSize: 20,
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 16),
              Text(
                'We couldn\'t find any transactions matching your current filters. Try adjusting your search criteria or date range to see more results.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: const Color(0xFF57636C),
                      fontSize: 14,
                    ),
              ),
              const SizedBox(height: 16),
              _buildButton(
                context,
                text: 'Modify Filters',
                icon: Icons.filter_list,
                onPressed: () {
                  print('Modify Filters Pressed');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddTransactionModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => BlocProvider.value(
        value: context.read<TransactionBloc>(),
        child: AddTransactionForm(),
      ),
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
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: isSecondary
            ? Theme.of(context).colorScheme.secondary
            : Theme.of(context).colorScheme.primary,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Icon(
              icon,
              size: 15,
            ),
          if (icon != null) const SizedBox(width: 8),
          Text(
            text,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontSize: 14,
                ),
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
