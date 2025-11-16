import 'package:flutter/material.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/widgets/section_header.dart';
import 'package:hodler/features/transactions/presentation/blockchain_transaction_card_view.dart';
import '../../domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:intl/intl.dart';
import 'package:hodler/features/transactions/presentation/transaction_detail_view.dart';

class WalletDetailsPage extends StatelessWidget {
  final BitcoinWalletDto wallet;

  const WalletDetailsPage({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    Color avatarColor;

    try {
      avatarColor = Color(int.parse(wallet.color.replaceFirst('#', '0xff')));
    } catch (_) {
      avatarColor = theme.colorScheme.primary.withValues(alpha: 0.15);
    }
    return Scaffold(
      appBar: AppBar(title: Text(wallet.walletName)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: l10n.walletDetails,
              icon: Icons.monetization_on,
            ),
            _buildWalletSummary(context, avatarColor),
            const SizedBox(height: 24),
            SectionHeader(
              title: l10n.recentTransactions,
              icon: Icons.monetization_on,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: wallet.transactions.isEmpty
                  ? Center(child: Text(l10n.noTransactions))
                  : ListView.separated(
                      itemCount: wallet.transactions.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) {
                        final tx = wallet.transactions[i];
                        return BlockchainTransactionCardView(
                          tx,
                          onTap: () {
                            showModalBottomSheet(
                              context: context,
                              isScrollControlled: true,
                              backgroundColor: Colors.transparent,
                              builder: (context) => TransactionDetailView(
                                transaction: tx,
                                onEdit: null, // Blockchain tx, no edit
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWalletSummary(BuildContext context, Color avatarColor) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: avatarColor,
                  child: const Icon(Icons.account_balance_wallet,
                      size: 18, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text('${l10n.name}: ${wallet.walletName}',
                      style: theme.textTheme.titleLarge),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Text(
                        '${l10n.address}: ${FormattingService.shorten(wallet.address)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy, size: 18),
                        tooltip: l10n.copyAddress,
                        onPressed: () {
                          FormattingService.copyToClipboard(wallet.address);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(l10n.addressCopied)),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
                '${l10n.balance}: ${FormattingService.bitcoinAmount(wallet.balance)}',
                style: theme.textTheme.bodyLarge),
            if (wallet.lastSynced != null)
              Text(
                  '${l10n.lastSynced}: ${FormattingService.formatDateTime(wallet.lastSynced!, Localizations.localeOf(context))}',
                  style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
