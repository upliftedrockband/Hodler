import 'package:flutter/material.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/core/widgets/section_header.dart';
import 'package:identity_demo/features/transactions/presentation/blockchain_transaction_card_view.dart';
import '../../domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:intl/intl.dart';
import 'package:identity_demo/features/transactions/presentation/transaction_detail_view.dart';

class WalletDetailsPage extends StatelessWidget {
  final BitcoinWalletDto wallet;

  const WalletDetailsPage({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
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
              title: 'Wallet Details',
              icon: Icons.monetization_on,
            ),
            _buildWalletSummary(context, avatarColor),
            const SizedBox(height: 24),
            SectionHeader(
              title: 'Recent Transactions',
              icon: Icons.monetization_on,
            ),
            const SizedBox(height: 8),
            Expanded(
              child: wallet.transactions.isEmpty
                  ? const Center(child: Text('No transactions'))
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
                  child: Text('Name: ${wallet.walletName}',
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
                        'Address: ${FormattingService.shorten(wallet.address)}',
                        style: theme.textTheme.bodyMedium,
                      ),
                      IconButton(
                        icon: const Icon(Icons.copy, size: 18),
                        tooltip: 'Copy Address',
                        onPressed: () {
                          FormattingService.copyToClipboard(wallet.address);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Address copied!')),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Balance: ${FormattingService.bitcoinAmount(wallet.balance)}',
                style: theme.textTheme.bodyLarge),
            if (wallet.lastSynced != null)
              Text(
                  'Last synced: ${DateFormat.yMMMd().add_Hm().format(wallet.lastSynced!)}',
                  style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
