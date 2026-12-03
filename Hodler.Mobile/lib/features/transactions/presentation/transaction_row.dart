import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/extensions/transaction_type_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/add_transaction_form.dart';
import 'package:hodler/features/transactions/presentation/transaction_details_page.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class TransactionRow extends StatelessWidget {
  final TransactionInfoDto transaction;
  final bool isLast;

  // Built once: constructing a DateFormat parses locale date patterns, and a
  // ledger row rebuilds on every scroll tick. Allocating one per row per build
  // made long lists crawl.
  static final DateFormat _wideDateFormat = DateFormat('dd MMM yyyy, HH:mm');
  static final DateFormat _compactDateFormat = DateFormat(
    'MMM d, yyyy, hh:mm a',
  );

  /// Masks the amount columns for screens that inherit the dashboard privacy
  /// mode.
  final bool valuesHidden;

  /// Wallet ids the app currently knows to be connected. A wallet row is only
  /// read-only when its wallet is in this set; rows from an unknown or
  /// disconnected wallet stay deletable.
  final Set<String>? connectedWalletIds;

  const TransactionRow(
    this.transaction, {
    super.key,
    this.isLast = false,
    this.valuesHidden = false,
    this.connectedWalletIds,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final style = transaction.type.getStyle(context);
    final cs = Theme.of(context).colorScheme;
    final sign = transaction.type.sign;
    // On-chain wallet transactions are imported from the blockchain. While the
    // wallet is connected they are shown and annotated in the details page but
    // cannot be edited or deleted as manual ledger entries. A wallet row whose
    // wallet is unknown or no longer connected is an orphaned import and can
    // still be deleted.
    final isReadOnlyWallet = transaction.isReadOnlyWalletSource(
      connectedWalletIds,
    );
    final isWalletTransaction = transaction.hasWalletSource;

    return Dismissible(
      key: Key(
        'tx-${transaction.id}-${transaction.timestamp.toIso8601String()}',
      ),
      // Connected wallet rows do not move at all. Orphaned wallet rows can
      // only be deleted (start-to-end); everything else also opens the editor.
      direction: isReadOnlyWallet
          ? DismissDirection.none
          : isWalletTransaction
          ? DismissDirection.startToEnd
          : DismissDirection.horizontal,
      background: Container(
        decoration: BoxDecoration(
          color: AppThemes.error,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: AlignmentDirectional.centerStart,
        padding: const EdgeInsetsDirectional.only(start: 20),
        child: const Icon(Icons.delete_rounded, color: Colors.white, size: 22),
      ),
      secondaryBackground: Container(
        decoration: BoxDecoration(
          color: AppThemes.primary,
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 20),
        child: const Icon(Icons.edit_rounded, color: Colors.white, size: 22),
      ),
      confirmDismiss: (direction) async {
        final bloc = context.read<TransactionBloc>();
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
                  child: Text(l10n.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: TextButton.styleFrom(
                    foregroundColor: AppThemes.negativeColor(context),
                  ),
                  child: Text(l10n.delete),
                ),
              ],
            ),
          );
          if (confirmDelete == true) {
            bloc.add(DeleteTransaction(transaction));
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
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => TransactionDetailsPage.show(
            context,
            transaction,
            connectedWalletIds: connectedWalletIds,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 600;
              return Container(
                decoration: BoxDecoration(
                  border: isLast
                      ? null
                      : Border(
                          bottom: BorderSide(
                            color: cs.outline.withValues(alpha: 0.10),
                          ),
                        ),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                child: isWide
                    ? _wideRow(context, style, sign, cs, l10n)
                    : _compactRow(context, style, sign, cs, l10n),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _wideRow(
    BuildContext context,
    TransactionTypeStyle style,
    String sign,
    ColorScheme cs,
    AppLocalizations l10n,
  ) {
    final dateStr = _wideDateFormat.format(transaction.timestamp);
    final fiatStr = transaction.fiatAmount.toString();

    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Row(
            children: [
              _buildTypeIcon(style),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      transaction.type.label,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: cs.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      dateStr,
                      style: AppThemes.mono(11, cs.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 2,
          child: Text(
            transaction.source?.name ?? '\u2014',
            style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Expanded(
          flex: 2,
          child: PrivacyText(
            '$sign${transaction.btcAmount.abs().toStringAsFixed(6)} BTC',
            hidden: valuesHidden,
            style: AppThemes.mono(13, style.color, fontWeight: FontWeight.w500),
            hiddenStyle: AppThemes.mono(
              13,
              cs.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.end,
          ),
        ),
        Expanded(
          flex: 2,
          child: PrivacyText(
            fiatStr,
            hidden: valuesHidden,
            style: AppThemes.mono(13, cs.onSurface),
            hiddenStyle: AppThemes.mono(13, cs.onSurfaceVariant),
            textAlign: TextAlign.end,
          ),
        ),
        SizedBox(
          width: 56,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _buildStatusBadge(context, l10n),
              const SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: cs.onSurface.withValues(alpha: 0.2),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _compactRow(
    BuildContext context,
    TransactionTypeStyle style,
    String sign,
    ColorScheme cs,
    AppLocalizations l10n,
  ) {
    final dateStr = _compactDateFormat.format(transaction.timestamp);
    final fiatStr = transaction.fiatAmount.toString();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildTypeIcon(style),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: DefaultTextStyle.of(context).style,
                        children: [
                          TextSpan(
                            text: transaction.type.label,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: cs.onSurface,
                            ),
                          ),
                          TextSpan(
                            text: ' \u00b7 ',
                            style: TextStyle(
                              fontSize: 14,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                          TextSpan(
                            text: transaction.source?.name ?? '\u2014',
                            style: TextStyle(
                              fontSize: 14,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  PrivacyText(
                    '$sign${transaction.btcAmount.abs().toStringAsFixed(4)}',
                    hidden: valuesHidden,
                    style: AppThemes.mono(
                      14,
                      style.color,
                      fontWeight: FontWeight.w500,
                    ),
                    hiddenStyle: AppThemes.mono(
                      14,
                      cs.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          dateStr,
                          style: AppThemes.mono(11, cs.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  PrivacyText(
                    fiatStr,
                    hidden: valuesHidden,
                    style: AppThemes.mono(11, cs.onSurfaceVariant),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTypeIcon(TransactionTypeStyle style) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: style.bgColor,
        border: Border.all(color: style.ringColor, width: 1),
      ),
      child: Icon(style.icon, size: 16, color: style.color),
    );
  }

  /// Status is a property of the transaction, not of its direction: a confirmed
  /// send or sell is as healthy as a confirmed receive, so the chip takes the
  /// positive hue instead of the row's gain/loss colour. Hairline outline, no
  /// fill, per the status-chip rule in DESIGN.md.
  Widget _buildStatusBadge(BuildContext context, AppLocalizations l10n) {
    final color = AppThemes.positiveColor(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.35), width: 1),
      ),
      child: Text(
        l10n.statusOK,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
