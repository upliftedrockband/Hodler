import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/application/privacy_cubit.dart';
import 'package:hodler/core/extensions/transaction_type_extensions.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_app_bar.dart';
import 'package:hodler/core/widgets/hodler_buttons.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/add_transaction_form.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

class TransactionDetailsPage extends StatelessWidget {
  final TransactionInfoDto transaction;
  final Set<String>? connectedWalletIds;

  const TransactionDetailsPage({
    super.key,
    required this.transaction,
    this.connectedWalletIds,
  });

  static void show(
    BuildContext context,
    TransactionInfoDto transaction, {
    Set<String>? connectedWalletIds,
  }) {
    final isWide = MediaQuery.of(context).size.width >= 768;
    if (isWide) {
      showGeneralDialog(
        context: context,
        barrierDismissible: true,
        barrierLabel: MaterialLocalizations.of(
          context,
        ).modalBarrierDismissLabel,
        barrierColor: Colors.transparent,
        transitionDuration: const Duration(milliseconds: 300),
        pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
        transitionBuilder: (context, anim, secondaryAnim, child) {
          final panelWidth = MediaQuery.of(
            context,
          ).size.width.clamp(0.0, 480.0);
          return Stack(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: Container(color: Colors.black54),
              ),
              PositionedDirectional(
                end: 0,
                top: 0,
                bottom: 0,
                width: panelWidth,
                child: SlideTransition(
                  position:
                      Tween<Offset>(
                        begin: const Offset(1, 0),
                        end: Offset.zero,
                      ).animate(
                        CurvedAnimation(parent: anim, curve: Curves.easeOut),
                      ),
                  child: Material(
                    child: _TransactionDetailDrawer(
                      transaction: transaction,
                      connectedWalletIds: connectedWalletIds,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => TransactionDetailsPage(
            transaction: transaction,
            connectedWalletIds: connectedWalletIds,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PrivacyBuilder(
      builder: (context, valuesHidden) => Scaffold(
        backgroundColor: context.theme.colorScheme.surface,
        appBar: HodlerAppBar(
          title: context.l10n.transactionDetails,
          actions: const [PrivacyToggleButton()],
        ),
        body: Column(
          children: [
            Gaps.gap24,
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _HeaderRow(transaction),
                  if (!MediaQueryService.isCompact(context)) Gaps.gap24,
                  if (!MediaQueryService.isCompact(context))
                    SizedBox(
                      width: 44,
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () => Navigator.of(context).pop(),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: context.theme.colorScheme.outline
                                    .withValues(alpha: 0.12),
                              ),
                            ),
                            child: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: context.theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Gaps.gap24,
            Divider(
              thickness: 2,
              height: 5,
              // color: Colors.white,
            ),
            Gaps.gap24,
            Expanded(
              child: _DetailBody(
                transaction: transaction,
                connectedWalletIds: connectedWalletIds,
                valuesHidden: valuesHidden,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransactionDetailDrawer extends StatelessWidget {
  final TransactionInfoDto transaction;
  final Set<String>? connectedWalletIds;

  const _TransactionDetailDrawer({
    required this.transaction,
    this.connectedWalletIds,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      color: cs.surface,
      child: SafeArea(
        child: Column(
          children: [
            Gaps.gap24,
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _HeaderRow(transaction),
                  Gaps.gap24,
                  SizedBox(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: IconButton(
                        tooltip: AppLocalizations.of(context)!.close,
                        onPressed: () => Navigator.of(context).pop(),
                        icon: Icon(
                          Icons.close_rounded,
                          size: 18,
                          color: cs.onSurface,
                        ),
                        style: IconButton.styleFrom(
                          side: BorderSide(
                            color: cs.outline.withValues(alpha: 0.12),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Gaps.gap24,
            Divider(
              thickness: 2,
              height: 5,
              // color: Colors.white,
            ),
            Gaps.gap24,
            Expanded(
              child: PrivacyBuilder(
                builder: (context, valuesHidden) => _DetailBody(
                  transaction: transaction,
                  connectedWalletIds: connectedWalletIds,
                  valuesHidden: valuesHidden,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  final TransactionInfoDto transaction;
  final Set<String>? connectedWalletIds;
  final bool valuesHidden;

  const _DetailBody({
    required this.transaction,
    this.connectedWalletIds,
    this.valuesHidden = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = transaction.type.getStyle(context);
    final sign = transaction.type.sign;
    final dateStr = DateFormat(
      'dd MMM yyyy, HH:mm',
    ).format(transaction.timestamp);
    final marketPriceStr = transaction.marketPrice.toString();
    final totalValue = transaction.totalFiatAmount ?? transaction.fiatAmount;
    final totalStr = totalValue.toString();
    final totalLabel = transaction.type.isSendOrSell
        ? l10n.totalProceeds
        : transaction.type.isReceiveOrBuy
        ? l10n.totalCost
        : l10n.netMoved;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionLabel(context, l10n.amountSection),
          Gaps.gap8,
          _buildAmountValue(context, style, sign),
          Gaps.gap24,
          _buildDetailRows(
            l10n,
            cs,
            isDark,
            dateStr,
            marketPriceStr,
            totalLabel,
            totalStr,
          ),
          if (transaction.hasWalletSource) ...[
            Gaps.gap24,
            _buildSectionLabel(context, l10n.onChain),
            Gaps.gap8,
            _buildOnChainSection(context, l10n, cs, isDark),
          ],
          if (transaction.notes != null && transaction.notes!.isNotEmpty) ...[
            Gaps.gap24,
            _buildSectionLabel(context, l10n.notes),
            Gaps.gap8,
            _buildNotesSection(context, cs, isDark),
          ],
          if (transaction.hasWalletSource) ...[
            Gaps.gap24,
            _buildVerificationBadge(context, l10n, cs),
          ],
          const SizedBox(height: 32),
          _buildFooter(context, l10n, cs),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(BuildContext context, String label) {
    return Text(label.toUpperCase(), style: TextStyle(letterSpacing: 1.2));
  }

  Widget _buildAmountValue(
    BuildContext context,
    TransactionTypeStyle style,
    String sign,
  ) {
    final cs = Theme.of(context).colorScheme;
    final fiatStr = transaction.fiatAmount.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (valuesHidden)
          PrivacyText(
            '$sign${FormattingService.bitcoinAmount(transaction.btcAmount.abs(), showSymbol: false)}',
            hidden: true,
            style: AppThemes.mono(
              28,
              cs.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              height: 1.1,
            ),
          )
        else
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text:
                      '$sign${FormattingService.bitcoinAmount(transaction.btcAmount.abs(), showSymbol: false)} ',
                  style: AppThemes.mono(
                    28,
                    style.color,
                    fontWeight: FontWeight.w600,
                    height: 1.1,
                  ),
                ),
                TextSpan(
                  text: 'BTC',
                  style: AppThemes.mono(
                    20,
                    cs.onSurfaceVariant,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),
        PrivacyText(
          '\u2248 $fiatStr',
          hidden: valuesHidden,
          style: AppThemes.mono(
            16,
            cs.onSurface.withAlpha(150),
            fontWeight: FontWeight.normal,
          ),
          hiddenStyle: AppThemes.mono(
            16,
            cs.onSurfaceVariant,
            fontWeight: FontWeight.normal,
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRows(
    AppLocalizations l10n,
    ColorScheme cs,
    bool isDark,
    String dateStr,
    String marketPriceStr,
    String totalLabel,
    String total,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerLow : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outline.withValues(alpha: 0.12)),
      ),
      child: Column(
        children: [
          _DetailRow(
            icon: Icons.calendar_today_rounded,
            label: l10n.date,
            value: dateStr,
            isMono: true,
          ),
          _DetailRow(
            icon: Icons.layers_rounded,
            label: l10n.source,
            value: transaction.source?.name ?? '\u2014',
          ),
          _DetailRow(
            label: l10n.unitPrice,
            value: marketPriceStr,
            isMono: true,
            hidden: valuesHidden,
          ),
          _DetailRow(label: l10n.fee, value: '\u2014', isMono: true),
          _DetailRow(
            label: totalLabel,
            value: total,
            isMono: true,
            isBold: true,
            hidden: valuesHidden,
          ),
        ],
      ),
    );
  }

  Widget _buildOnChainSection(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme cs,
    bool isDark,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerLow : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outline.withValues(alpha: 0.12)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.tag_rounded,
                          size: 14,
                          color: cs.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          l10n.txHash,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: cs.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      FormattingService.shorten(transaction.id),
                      style: AppThemes.mono(13, cs.onSurface),
                    ),
                  ],
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(6),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: transaction.id));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.copiedToClipboard),
                      duration: const Duration(seconds: 1),
                    ),
                  );
                },
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: cs.outline.withValues(alpha: 0.12),
                    ),
                  ),
                  child: Icon(
                    Icons.copy_rounded,
                    size: 14,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          if (transaction.source?.type !=
              TransactionSourceType.cryptoExchange) ...[
            const SizedBox(height: 12),
            InkWell(
              onTap: () {
                final url = Uri.parse(
                  'https://mempool.space/tx/${transaction.id}',
                );
                launchUrl(url, mode: LaunchMode.externalApplication);
              },
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.viewOnExplorer,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppThemes.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.open_in_new_rounded,
                    size: 13,
                    color: AppThemes.primary,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVerificationBadge(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme cs,
  ) {
    return Row(
      children: [
        Icon(Icons.verified_user_rounded, size: 14, color: AppThemes.success),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            l10n.verifiedAgainstSourceLedger,
            style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(
    BuildContext context,
    AppLocalizations l10n,
    ColorScheme cs,
  ) {
    final isWalletTransaction = transaction.hasWalletSource;
    final isReadOnlyWallet = transaction.isReadOnlyWalletSource(
      connectedWalletIds,
    );

    return Row(
      children: [
        Expanded(
          child: SecondaryButton(
            label: l10n.closeAction,
            onPressed: () => Navigator.pop(context),
          ),
        ),
        const SizedBox(width: 10),
        if (isReadOnlyWallet)
          // On-chain rows from a connected wallet are read-only except for
          // their note: the API imports the financial data and updates the
          // note in place.
          Expanded(
            child: PrimaryButton(
              label: l10n.editNote,
              onPressed: () => _editNote(context),
            ),
          )
        else if (isWalletTransaction)
          // Orphaned on-chain rows have no wallet left to sync or edit, so
          // deletion is the only ledger action that remains meaningful.
          Expanded(
            child: DangerButton(
              label: l10n.delete,
              onPressed: () => _confirmDelete(context),
            ),
          )
        else ...[
          Expanded(
            child: PrimaryButton(
              label: l10n.edit,
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) =>
                        AddTransactionForm(transaction: transaction),
                  ),
                );
              },
            ),
          ),
          const SizedBox(width: 10),
          // Accessible equivalent of the list's swipe-to-delete gesture.
          IconButton(
            tooltip: l10n.delete,
            onPressed: () => _confirmDelete(context),
            icon: Icon(
              Icons.delete_outline_rounded,
              color: AppThemes.negativeColor(context),
            ),
            style: IconButton.styleFrom(
              minimumSize: const Size(48, 48),
              side: BorderSide(color: cs.outline.withValues(alpha: 0.2)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Future<void> _editNote(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(text: transaction.notes ?? '');
    final note = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.editNote),
        content: TextField(
          controller: controller,
          autofocus: true,
          minLines: 2,
          maxLines: 5,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(hintText: l10n.notes),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    controller.dispose();
    if (note == null || !context.mounted) return;

    final trimmed = note.trim();
    context.read<TransactionBloc>().add(
      UpdateTransactionNote(transaction.id, trimmed.isEmpty ? null : trimmed),
    );
    Navigator.of(context).pop();
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteTransaction),
        content: Text(l10n.deleteTransactionConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: AppThemes.negativeColor(context),
            ),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      context.read<TransactionBloc>().add(DeleteTransaction(transaction));
      Navigator.of(context).pop();
    }
  }

  Widget _buildNotesSection(BuildContext context, ColorScheme cs, bool isDark) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? cs.surfaceContainerLow : cs.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: cs.outline.withValues(alpha: 0.12)),
      ),
      child: Text(
        transaction.notes!,
        style: TextStyle(fontSize: 13, color: cs.onSurface, height: 1.5),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData? icon;
  final String label;
  final String value;
  final bool isMono;
  final bool isBold;
  final bool hidden;

  const _DetailRow({
    this.icon,
    required this.label,
    required this.value,
    this.isMono = false,
    this.isBold = false,
    this.hidden = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: cs.outline.withValues(alpha: 0.12)),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 14, color: cs.onSurfaceVariant),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ],
          ),
          Flexible(
            child: PrivacyText(
              value,
              hidden: hidden,
              style: isMono
                  ? AppThemes.mono(
                      14,
                      cs.onSurface,
                      fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                    )
                  : TextStyle(
                      fontSize: 14,
                      fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                      color: cs.onSurface,
                    ),
              textAlign: TextAlign.end,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  final TransactionInfoDto transaction;

  const _HeaderRow(this.transaction);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final style = transaction.type.getStyle(context);

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: style.bgColor,
            border: Border.all(color: style.ringColor, width: 1),
          ),
          child: Icon(style.icon, size: 20, color: style.color),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              transaction.type.label.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: cs.onSurfaceVariant,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              FormattingService.shorten(transaction.id).toUpperCase(),
              style: AppThemes.mono(
                16,
                cs.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
