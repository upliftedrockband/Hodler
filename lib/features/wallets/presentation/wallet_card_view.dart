import 'package:flutter/material.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/wallets/presentation/wallet_avatar.dart';
import 'package:hodler/features/wallets/presentation/wallet_details_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

class WalletCardView extends StatelessWidget {
  final BitcoinWalletDto wallet;

  /// The portfolio's per-BTC fiat price. The wallet DTO only carries a BTC
  /// balance, so the row prices it here; before the summary arrives the amount
  /// is unknown rather than stale.
  final FiatAmountDto? currentBitcoinPrice;

  /// Called once the swipe is confirmed and the row has animated away. The
  /// owning section removes the row from its list before the disconnect
  /// request lands, so the widget is never rebuilt after dismissal.
  final VoidCallback onDismissed;

  const WalletCardView({
    super.key,
    required this.wallet,
    this.currentBitcoinPrice,
    required this.onDismissed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;
    final locale = Localizations.localeOf(context);
    // The card is a summary; the wallet page carries the exact sync time. A
    // full timestamp is wider than the trailing balance leaves room for.
    final lastSyncedDate = wallet.lastSynced != null
        ? FormattingService.formatDate(wallet.lastSynced!, locale)
        : null;
    final lastSynced = lastSyncedDate != null
        ? '${l10n.lastSynced}: $lastSyncedDate'
        : '${l10n.lastSynced}: ${l10n.notSyncedYet}';

    final price = currentBitcoinPrice;
    final fiatValue = price == null || price.amount <= 0
        ? null
        : FiatAmountDto(
            amount: wallet.balance * price.amount,
            fiatCurrency: price.fiatCurrency,
          );

    return Dismissible(
      key: Key(wallet.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: 20),
        decoration: BoxDecoration(
          color: AppThemes.error,
          borderRadius: BorderRadius.circular(context.radii.md),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.disconnectWallet),
            content: Text(l10n.confirmDisconnectWallet),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(
                  l10n.disconnect,
                  style: TextStyle(color: AppThemes.negativeColor(context)),
                ),
              ),
            ],
          ),
        );
      },
      onDismissed: (_) => onDismissed(),
      child: Semantics(
        button: true,
        label: '${l10n.wallet} \u00B7 ${wallet.walletName}',
        child: GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WalletDetailsPage(wallet: wallet),
            ),
          ),
          child: Container(
            padding: EdgeInsets.all(context.spacing.md),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(context.radii.md),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                WalletAvatar(
                  icon: wallet.icon,
                  color: _avatarColor(wallet.color),
                  size: 44,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        wallet.walletName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        lastSynced,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 6),
                      // The fiat value leads from the reading edge; the BTC
                      // balance is the quantity it is derived from and closes
                      // the row in mono, so the pair lines up card to card and
                      // sits clear of the chevron.
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Expanded(
                            child: Text(
                              fiatValue?.toString() ?? '\u2014',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppThemes.mono(
                                16,
                                fiatValue != null
                                    ? AppThemes.primaryTextColor(context)
                                    : cs.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            FormattingService.bitcoinAmount(
                              wallet.balance,
                              fractionDigits: 4,
                            ),
                            maxLines: 1,
                            softWrap: false,
                            style: AppThemes.mono(12, cs.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.chevron_left
                      : Icons.chevron_right,
                  size: 20,
                  color: cs.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _avatarColor(String stored) {
    try {
      return Color(int.parse(stored.replaceFirst('#', '0xff')));
    } catch (_) {
      return AppThemes.primary.withValues(alpha: 0.2);
    }
  }
}
