import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/utils/wallet_icons.dart';
import 'package:hodler/features/dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:hodler/features/wallets/presentation/wallet_details_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../dashboard/application/portfolio/portfolio_bloc.dart';
import '../../dashboard/application/portfolio/portfolio_event.dart';

class WalletCardView extends StatelessWidget {
  final BitcoinWalletDto wallet;

  const WalletCardView({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context);
    final lastSyncedFormatted =
        FormattingService.formatLastSyncedLocalized(wallet.lastSynced, locale);
    final lastSynced = lastSyncedFormatted != null
        ? '${l10n.lastSynced}: $lastSyncedFormatted'
        : '${l10n.lastSynced}: ${l10n.notSyncedYet}';
    Color avatarColor;
    try {
      avatarColor = Color(int.parse(wallet.color.replaceFirst('#', '0xff')));
    } catch (_) {
      avatarColor = AppThemes.primary.withValues(alpha: 0.2);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Dismissible(
        key: Key(wallet.id),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsetsDirectional.only(end: 20),
          decoration: BoxDecoration(
            color: AppThemes.error,
            borderRadius: BorderRadius.circular(12),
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
                    child: Text(l10n.cancel)),
                TextButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(l10n.disconnect,
                        style: const TextStyle(color: Colors.red))),
              ],
            ),
          );
        },
        onDismissed: (_) {
          context.read<PortfolioBloc>().add(DisconnectWallet(wallet.id));
        },
        child: Semantics(
            button: true,
            label: '${l10n.wallet} · ${wallet.walletName}',
            child: GestureDetector(
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => WalletDetailsPage(wallet: wallet)),
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: context.theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: avatarColor,
                      child: Icon(
                        WalletIcons.fromCodePoint(wallet.icon),
                        size: 20,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            wallet.walletName,
                            style: context.theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            FormattingService.shorten(wallet.primaryAddress),
                            style: context.theme.textTheme.bodySmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            lastSynced,
                            style: context.theme.textTheme.bodySmall?.copyWith(
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          FormattingService.bitcoinAmount(wallet.balance,
                              fractionDigits: 4),
                          style: context.theme.textTheme.titleSmall?.copyWith(
                            color: AppThemes.success,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text('\$--', style: context.theme.textTheme.bodySmall),
                      ],
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      Icons.chevron_right,
                      size: 20,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),
            )),
      ),
    );
  }
}
