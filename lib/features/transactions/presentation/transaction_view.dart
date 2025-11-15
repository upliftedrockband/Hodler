import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:identity_demo/core/extensions/transaction_type_extensions.dart';
import 'package:identity_demo/core/widgets/transaction_type_icon.dart';
import 'package:identity_demo/features/transactions/application/transaction_bloc.dart';
import 'package:identity_demo/features/transactions/domain/transaction_info_dto.dart';
import 'package:identity_demo/features/transactions/domain/transaction_type.dart';
import 'package:identity_demo/features/transactions/presentation/add_transaction_form.dart';
import 'package:identity_demo/features/transactions/presentation/transaction_details_page.dart';
import 'package:intl/intl.dart';

class TransactionView extends StatelessWidget {
  final TransactionInfoDto transaction;

  const TransactionView(this.transaction, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final typeStyle = transaction.type.getStyle(context);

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
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => TransactionDetailsPage(transaction: transaction),
            ),
          );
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
                    TransactionTypeIcon(type: transaction.type),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.type.label,
                          style: textTheme.bodyLarge,
                        ),
                        Text(
                          '${l10n.fiatPrice}: ${transaction.marketPrice}',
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
                        color: typeStyle.color,
                      ),
                    ),
                    Text(
                      DateFormat('yyyy-MM-dd HH:mm')
                          .format(transaction.timestamp),
                      style: textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  AlertDialog _buildDeleteTransactionConfirmationDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.confirmDeletion),
      content: Text(l10n.confirmDeleteTransaction),
      actions: <Widget>[
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(false);
          },
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop(true);
          },
          style: TextButton.styleFrom(foregroundColor: Colors.red),
          child: Text(l10n.delete),
        ),
      ],
    );
  }
}
