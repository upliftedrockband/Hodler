import 'package:flutter/material.dart';
import 'package:identity_demo/core/services/formatting_service.dart';
import 'package:identity_demo/features/transactions/domain/transaction_type.dart';
import '../../domain/portfolio/bitcoin_wallet_dto.dart';
import 'package:intl/intl.dart';

class WalletDetailsPage extends StatelessWidget {
  final BitcoinWalletDto wallet;

  const WalletDetailsPage({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(wallet.walletName),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildWalletSummary(context),
            const SizedBox(height: 24),
            Text('Transactions', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Expanded(
              child: wallet.transactions.isEmpty
                  ? const Center(child: Text('No transactions'))
                  : ListView.separated(
                      itemCount: wallet.transactions.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, i) {
                        final tx = wallet.transactions[i];
                        return ListTile(
                          title: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  tx.transactionType.name,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.copy, size: 18),
                                tooltip: 'Copy Tx Hash',
                                onPressed: () {
                                  FormattingService.copyToClipboard(
                                      tx.transactionHash);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content:
                                            Text('Transaction hash copied!')),
                                  );
                                },
                              ),
                            ],
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(DateFormat.yMMMd()
                                  .add_Hm()
                                  .format(tx.timestamp)),
                              Row(
                                children: [
                                  Text(
                                    FormattingService.shorten(tx.fromAddress),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.copy, size: 16),
                                    tooltip: 'Copy From Address',
                                    onPressed: () {
                                      FormattingService.copyToClipboard(
                                          tx.fromAddress);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text('Address copied!')),
                                      );
                                    },
                                  ),
                                  const Text(' → '),
                                  Text(
                                    FormattingService.shorten(tx.toAddress),
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.copy, size: 16),
                                    tooltip: 'Copy To Address',
                                    onPressed: () {
                                      FormattingService.copyToClipboard(
                                          tx.toAddress);
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                            content: Text('Address copied!')),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ],
                          ),
                          trailing: Text(
                            '₿ ${tx.amount.toStringAsFixed(8)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: tx.transactionType.isReceive
                                  ? Colors.green
                                  : Colors.red,
                            ),
                          ),
                          onTap: () {
                            // Optionally show transaction details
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

  Widget _buildWalletSummary(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(wallet.walletName, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    FormattingService.shorten(wallet.address),
                    style: theme.textTheme.bodyMedium,
                  ),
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
            const SizedBox(height: 8),
            Text('Balance: ₿ ${wallet.balance.toStringAsFixed(8)}',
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

extension on TransactionType {
  bool get isReceive => this.toString().toLowerCase().contains('receive');
}
