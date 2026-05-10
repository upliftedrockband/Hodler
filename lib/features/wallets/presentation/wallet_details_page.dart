import 'package:flutter/material.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/section_header.dart';
import 'package:hodler/features/transactions/presentation/blockchain_transaction_card_view.dart';
import 'package:hodler/features/transactions/presentation/transaction_detail_view.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../../dashboard/domain/portfolio/bitcoin_wallet_dto.dart';

class WalletDetailsPage extends StatelessWidget {
  final BitcoinWalletDto wallet;

  const WalletDetailsPage({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    Color avatarColor;
    try {
      avatarColor = Color(int.parse(wallet.color.replaceFirst('#', '0xff')));
    } catch (_) {
      avatarColor = AppThemes.primary.withValues(alpha: 0.2);
    }
    return Scaffold(
      appBar: AppBar(title: Text(wallet.walletName)),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWalletSummary(context, avatarColor),
            const SizedBox(height: 24),
            SectionHeader(
              title: l10n.recentTransactions,
              icon: Icons.receipt_long,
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
                                onEdit: null,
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
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: context.theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: avatarColor,
                child: Text(wallet.icon, style: const TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text('${l10n.name}: ${wallet.walletName}',
                    style: context.theme.textTheme.titleMedium),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${l10n.address}: ${FormattingService.shorten(wallet.address)}',
                  style: context.theme.textTheme.bodyMedium,
                ),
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
          const SizedBox(height: 8),
          Text(
            '${l10n.balance}: ${FormattingService.bitcoinAmount(wallet.balance)}',
            style: context.theme.textTheme.bodyLarge?.copyWith(
              color: AppThemes.success,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (wallet.lastSynced != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                '${l10n.lastSynced}: ${FormattingService.formatDateTime(wallet.lastSynced!, Localizations.localeOf(context))}',
                style: context.theme.textTheme.bodySmall,
              ),
            ),
        ],
      ),
    );
  }
}