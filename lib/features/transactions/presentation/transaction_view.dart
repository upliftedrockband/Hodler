import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/extensions/transaction_type_extensions.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/transaction_type_icon.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/add_transaction_form.dart';
import 'package:hodler/features/transactions/presentation/transaction_details_page.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class TransactionView extends StatelessWidget {
  final TransactionInfoDto transaction;

  const TransactionView(this.transaction, {super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final typeStyle = transaction.type.getStyle(context);
    return Dismissible(
      key: Key(transaction.timestamp.toIso8601String() +
          transaction.btcAmount.toString()),
      background: Container(
        decoration: BoxDecoration(
          color: AppThemes.error,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      secondaryBackground: Container(
        decoration: BoxDecoration(
          color: AppThemes.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.edit, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          bool? confirmDelete = await showDialog<bool>(
            context: context,
            builder: (context) => _buildDeleteDialog(context),
          );
          if (confirmDelete == true) {
            context.read<TransactionBloc>().add(DeleteTransaction(transaction));
            return true;
          }
        } else if (direction == DismissDirection.endToStart) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => AddTransactionForm(transaction: transaction),
            ),
          );
          return false;
        }
        return false;
      },
      child: GestureDetector(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TransactionDetailsPage(transaction: transaction),
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: context.theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: context.brightness == Brightness.dark
                  ? const Color(0x1AFFFFFF)
                  : const Color(0x1A000000),
            ),
          ),
          child: Row(
            children: [
              TransactionTypeIcon(type: transaction.type),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      transaction.type.label,
                      style: context.theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text('${l10n.fiatPrice}: ${transaction.marketPrice}',
                        style: context.theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${transaction.btcAmount} ₿',
                    style: context.theme.textTheme.titleSmall
                        ?.copyWith(color: typeStyle.color, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    DateFormat('yyyy-MM-dd HH:mm').format(transaction.timestamp),
                    style: context.theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  AlertDialog _buildDeleteDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      backgroundColor: context.theme.colorScheme.surface,
      title: Text(l10n.confirmDeletion),
      content: Text(l10n.confirmDeleteTransaction),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l10n.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          style: TextButton.styleFrom(foregroundColor: AppThemes.error),
          child: Text(l10n.delete),
        ),
      ],
    );
  }
}
