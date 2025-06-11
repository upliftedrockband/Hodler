import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';
import 'package:identity_demo/features/transactions/application/transaction_bloc.dart';
import 'package:identity_demo/features/transactions/domain/transaction_info_dto.dart';
import 'package:identity_demo/features/transactions/domain/transaction_type.dart';
import 'package:identity_demo/features/transactions/presentation/add_transaction_form.dart';
import 'package:identity_demo/features/transactions/presentation/transaction_detail_view.dart';
import 'package:intl/intl.dart';

import '../domain/blockchain_transaction_dto.dart';

class TransactionView extends StatelessWidget {
  final TransactionInfoDto transaction;

  const TransactionView(this.transaction, {super.key});

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    IconData icon;
    Color color;
    switch (transaction.type) {
      case TransactionType.sent:
        icon = Icons.arrow_upward;
        color = theme.colorScheme.error;
        break;
      case TransactionType.received:
        icon = Icons.arrow_downward;
        color = theme.colorScheme.primary;
        break;
      case TransactionType.buy:
        icon = Icons.add;
        color = theme.colorScheme.primary;
        break;
      case TransactionType.sell:
        icon = Icons.remove;
        color = theme.colorScheme.error;
        break;
      default:
        icon = Icons.help_outline;
        color = Colors.grey;
    }

    var currencyFormat = NumberFormat.currency(
      symbol: transaction.fiatAmount.fiatCurrency.symbol,
      decimalDigits: 2,
    );

    var textTheme = theme.textTheme;

    return Dismissible(
      key: Key(transaction.timestamp.toIso8601String() +
          transaction.btcAmount.toString()),
      background: Container(
        color: theme.colorScheme.error,
        alignment: Alignment.centerLeft,
        child: const Padding(
          padding: EdgeInsets.only(left: 20),
          child: Icon(Icons.delete, color: Colors.white),
        ),
      ),
      secondaryBackground: Container(
        color: theme.colorScheme.primary,
        alignment: Alignment.centerRight,
        child: const Padding(
          padding: EdgeInsets.only(right: 20),
          child: Icon(Icons.edit, color: Colors.white),
        ),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          bool? confirmDelete = await showDialog<bool>(
            context: context,
            builder: (BuildContext context) =>
                _buildDeleteTransactionConfirmationDialog(context),
          );

          if (confirmDelete == true) {
            context.read<TransactionBloc>().add(DeleteTransaction(transaction));
            return true;
          }
        } else if (direction == DismissDirection.endToStart) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  AddTransactionForm(transaction: transaction),
            ),
          );
          return false;
        }

        return false;
      },
      child: Container(
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: theme.colorScheme.surface, width: 2),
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
                      color: color.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.type.label,
                        style: textTheme.bodyLarge,
                      ),
                      Text(
                        'Fiat Price: ${currencyFormat.format(transaction.marketPrice.amount)}',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${transaction.btcAmount} ₿',
                    style: textTheme.bodyLarge?.copyWith(
                      color: transaction.type == TransactionType.sell
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                    ),
                  ),
                  Text(
                    DateFormat('yyyy-MM-dd HH:mm')
                        .format(transaction.timestamp),
                    style: textTheme.bodySmall?.copyWith(
                      color: const Color(0xFF8AAABF),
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

  AlertDialog _buildDeleteTransactionConfirmationDialog(BuildContext context) {
    return AlertDialog(
      title: const Text('Confirm Deletion'),
      content: const Text('Are you sure you want to delete this transaction?'),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(true);
          },
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: const Text('Delete'),
        ),
      ],
    );
  }

  void _showBlockchainTransactionDetails(
    BuildContext context,
    BlockchainTransactionDto transaction,
    String walletAddress,
  ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TransactionDetailView(
          transaction: transaction,
          walletAddress: walletAddress,
        ),
      ),
    );
  }
}
