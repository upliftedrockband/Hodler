import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/extensions/widget_extensions.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/section_header.dart';

import '../application/transaction_bloc.dart';
import '../domain/transaction_info_dto.dart';
import '../domain/transaction_type.dart';

class TransactionsList extends StatefulWidget {
  const TransactionsList({super.key});

  @override
  State<TransactionsList> createState() => _PortfolioValueViewState();
}

class _PortfolioValueViewState extends State<TransactionsList> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) {
        return getIt<TransactionBloc>()..add(LoadTransactions());
      },
      child: BlocBuilder<TransactionBloc, TransactionState>(
        builder: _buildTransactionBloc,
      ),
    );
  }

  Widget _buildTransactionBloc(context, state) {
    if (state is TransactionLoading) {
      return LoadingIndicator();
    } else if (state is TransactionsLoaded) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildTransactionsListSection(context, state),
          ],
        ),
      );
    } else if (state is TransactionError) {
      return Center(child: Text('Error: ${state.message}'));
    } else {
      return Center(child: Text('Initial State'));
    }
  }

  Widget _buildTransactionsListSection(
    BuildContext context,
    TransactionsLoaded state,
  ) {
    var theme = Theme.of(context);
    var transactions = state.transactions
        .map(
          (transaction) => _buildTransactionItem(context, transaction),
        )
        .toList();

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Recent Transactions',
            icon: Icons.monetization_on,
          ),
          const SizedBox(height: 16),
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

  Widget _buildTransactionItem(
    BuildContext context,
    TransactionInfoDto transaction,
  ) {
    IconData icon;
    Color color;
    var theme = Theme.of(context);
    switch (transaction.type) {
      case TransactionType.sent:
        icon = Icons.arrow_upward;
        // color = const Color(0xFF19DB8A);
        color = theme.colorScheme.error;
        break;
      case TransactionType.received:
        icon = Icons.arrow_downward;
        // color = const Color(0xFF36B4FF);
        color = theme.colorScheme.primary;
        break;
      case TransactionType.buy:
        icon = Icons.arrow_upward;
        color = theme.colorScheme.primary;
        break;
      case TransactionType.sell:
        icon = Icons.arrow_downward;
        color = theme.colorScheme.error;
        break;
      case TransactionType.converted:
        icon = Icons.swap_horiz;
        color = const Color(0xFFFFA130);
        break;
      default:
        icon = Icons.help_outline;
        color = Colors.grey;
    }

    return Dismissible(
      key: Key(transaction.timestamp.toIso8601String() +
          transaction.btcAmount.toString()),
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
            context.read<TransactionBloc>().add(DeleteTransaction(transaction));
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
                        transaction.type.toString().split('.').last,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              fontSize: 16,
                            ),
                      ),
                      Text(
                        '${transaction.btcAmount} BTC',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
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
                    transaction.fiatAmount.amount.toStringAsFixed(2),
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: transaction.fiatAmount.amount < 0
                              ? Theme.of(context).colorScheme.error
                              : Theme.of(context).colorScheme.primary,
                          fontSize: 16,
                        ),
                  ),
                  Text(
                    'Market: ${transaction.marketPrice.amount.toStringAsFixed(2)}',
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
            ],
          ),
        ),
      ),
    );
  }
}
