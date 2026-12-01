import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/extensions/transaction_type_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/add_transaction_form.dart';
import 'package:hodler/features/transactions/presentation/transaction_details_page.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class TransactionView extends StatelessWidget {
  final TransactionInfoDto transaction;
  final bool isWide;

  const TransactionView(this.transaction, {super.key, this.isWide = true});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = transaction.type.getStyle(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outline = Theme.of(context).colorScheme.outline;
    final sign = _sign(transaction.type);

    return Dismissible(
      key: Key(transaction.timestamp.toIso8601String() +
          transaction.btcAmount.toString()),
      background: Container(
          decoration: BoxDecoration(
              color: AppThemes.error, borderRadius: BorderRadius.circular(12)),
          alignment: AlignmentDirectional.centerStart,
          padding: const EdgeInsetsDirectional.only(start: 20),
          child: const Icon(Icons.delete, color: Colors.white)),
      secondaryBackground: Container(
          decoration: BoxDecoration(
              color: AppThemes.primary,
              borderRadius: BorderRadius.circular(12)),
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsetsDirectional.only(end: 20),
          child: const Icon(Icons.edit, color: Colors.white)),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          final confirmDelete = await showDialog<bool>(
              context: context,
              builder: (ctx) => AlertDialog(
                      backgroundColor: Theme.of(ctx).colorScheme.surface,
                      title: Text(l10n.confirmDeletion),
                      content: Text(l10n.confirmDeleteTransaction),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, false),
                            child: Text(l10n.cancel)),
                        TextButton(
                            onPressed: () => Navigator.pop(ctx, true),
                            style: TextButton.styleFrom(
                                foregroundColor: AppThemes.negativeColor(context)),
                            child: Text(l10n.delete))
                      ]));
          if (!context.mounted) return false;
          if (confirmDelete == true) {
            context.read<TransactionBloc>().add(DeleteTransaction(transaction));
            return true;
          }
        } else if (direction == DismissDirection.endToStart) {
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) =>
                      AddTransactionForm(transaction: transaction)));
          return false;
        }
        return false;
      },
      child: Material(
          color: Colors.transparent,
          child: InkWell(
            hoverColor: AppThemes.primary.withValues(alpha: 0.04),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) =>
                        TransactionDetailsPage(transaction: transaction))),
            child: Container(
              decoration: BoxDecoration(
                  color:
                      isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
                  border: Border(
                      bottom:
                          BorderSide(color: outline.withValues(alpha: 0.4)))),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: isWide
                  ? _wideRow(context, style, sign, l10n)
                  : _narrowRow(context, style, sign, l10n),
            ),
          )),
    );
  }

  Widget _wideRow(BuildContext context, TransactionTypeStyle style, String sign,
      AppLocalizations l10n) {
    return Row(children: [
      Expanded(
          flex: 4,
          child: Row(children: [
            Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: style.color.withValues(alpha: 0.1),
                    border:
                        Border.all(color: style.color.withValues(alpha: 0.3))),
                child: Icon(style.icon, size: 16, color: style.color)),
            const SizedBox(width: 12),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(transaction.type.label,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: style.color)),
                  const SizedBox(height: 2),
                  Text(
                      DateFormat('MMM d, yyyy HH:mm')
                          .format(transaction.timestamp),
                      style: const TextStyle(
                          fontSize: 11,
                          fontFamily: 'monospace',
                          color: Color(0xFF94A3B8))),
                ])),
          ])),
      Expanded(
          flex: 3,
          child: Text(transaction.source?.name ?? '',
              style: const TextStyle(fontSize: 13, color: Color(0xFFD4D4D8)),
              overflow: TextOverflow.ellipsis)),
      Expanded(
          flex: 2,
          child: Text(
              '$sign${transaction.btcAmount.abs().toStringAsFixed(6)} BTC',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'monospace',
                  color: style.color),
              textAlign: TextAlign.end)),
      Expanded(
          flex: 2,
          child: Text(transaction.fiatAmount.toString(),
              style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'monospace',
                  color: Color(0xFFE4E4E7)),
              textAlign: TextAlign.end)),
      Row(mainAxisSize: MainAxisSize.min, children: [
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                color: style.color.withValues(alpha: 0.1),
                border: Border.all(color: style.color.withValues(alpha: 0.3))),
            child: Text('OK',
                style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                    color: style.color))),
        const SizedBox(width: 8),
        const Icon(Icons.chevron_right, size: 16, color: Colors.white24),
      ]),
    ]);
  }

  Widget _narrowRow(BuildContext context, TransactionTypeStyle style,
      String sign, AppLocalizations l10n) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: style.color.withValues(alpha: 0.1),
              border: Border.all(color: style.color.withValues(alpha: 0.3))),
          child: Icon(style.icon, size: 16, color: style.color)),
      const SizedBox(width: 12),
      Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Text(transaction.type.label,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: style.color)),
          const SizedBox(width: 6),
          Text(DateFormat('MMM d, yyyy HH:mm').format(transaction.timestamp),
              style: const TextStyle(
                  fontSize: 11,
                  fontFamily: 'monospace',
                  color: Color(0xFF94A3B8)))
        ]),
        const SizedBox(height: 2),
        Text(l10n.fiatPriceLabel,
            style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
      ])),
      Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text('$sign${transaction.btcAmount.abs().toStringAsFixed(6)} BTC',
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: 'monospace',
                color: style.color)),
        const SizedBox(height: 2),
        Text(transaction.fiatAmount.toString(),
            style: const TextStyle(
                fontSize: 11,
                fontFamily: 'monospace',
                color: Color(0xFF94A3B8))),
      ]),
    ]);
  }

  String _sign(TransactionType type) {
    switch (type) {
      case TransactionType.buy:
      case TransactionType.received:
        return '+';
      case TransactionType.sell:
      case TransactionType.sent:
        return '\u2212';
      default:
        return '\u00B1';
    }
  }
}
