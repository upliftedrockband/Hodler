import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';
import 'package:identity_demo/features/transactions/application/transaction_bloc.dart';
import 'package:identity_demo/features/transactions/domain/transaction_info_dto.dart';
import 'package:identity_demo/features/transactions/domain/transaction_type.dart';
import 'package:intl/intl.dart';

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
        }

        return false;
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: theme.colorScheme.tertiary,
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
                      color: color.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(icon, color: color, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transaction.type.value,
                        style: textTheme.bodyLarge?.copyWith(fontSize: 16),
                      ),
                      Text(
                        '${transaction.btcAmount} BTC',
                        style: textTheme.bodySmall?.copyWith(fontSize: 12),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    currencyFormat.format(transaction.fiatAmount.amount),
                    style: textTheme.bodyLarge?.copyWith(
                      color: transaction.fiatAmount.amount < 0
                          ? theme.colorScheme.error
                          : theme.colorScheme.primary,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    'Market: ${currencyFormat.format(transaction.marketPrice.amount)}',
                    style: textTheme.bodySmall?.copyWith(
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

  AlertDialog _buildDeleteTransactionConfirmationDialog(BuildContext context) {
    return AlertDialog(
      title: Text('Confirm Deletion'),
      content: Text('Are you sure you want to delete this transaction?'),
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
  }
}
