import 'package:flutter/material.dart';
import 'package:hodler/core/extensions/widget_extensions.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/presentation/transaction_row.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/transaction_source_dto.dart';
import '../../dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import '../../transactions/domain/blockchain_transaction_dto.dart';

class WalletDetailsPage extends StatelessWidget {
  final BitcoinWalletDto wallet;

  const WalletDetailsPage({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outline = Theme.of(context).colorScheme.outline;
    final short = _short(wallet.address);
    final ntw = _network(wallet.address);

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context)),
        title: Text(l10n.walletDetails,
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.44)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _identity(
              l10n, short, Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(height: 16),
          _balance(l10n, isDark, outline),
          const SizedBox(height: 16),
          _meta(context, l10n, ntw),
          const SizedBox(height: 16),
          _addressMetrics(context, l10n),
          const SizedBox(height: 24),
          _txSection(context, l10n, outline),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _identity(AppLocalizations l10n, String short, Color muted) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l10n.wallet.toUpperCase(),
          style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 1.44,
              color: muted)),
      const SizedBox(height: 4),
      Text(
        short,
        style: const TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.5,
          fontFamily: 'monospace',
          color: Color(0xFFF1F5F9),
        ),
      ),
      const SizedBox(height: 4),
      Text(
        wallet.walletName,
        style: const TextStyle(
          fontSize: 12,
          color: Color(0xFF94A3B8),
        ),
      ),
      const SizedBox(height: 10),
      Row(children: [
        _badge(AppThemes.success, Icons.circle, l10n.synced),
        const SizedBox(width: 8),
        _badge(muted, Icons.visibility, l10n.watchOnly),
      ]),
    ]);
  }

  Widget _badge(Color c, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          color: c.withValues(alpha: 0.1),
          border: Border.all(color: c.withValues(alpha: 0.3))),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, size: c == AppThemes.success ? 6 : 12, color: c),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: c)),
      ]),
    );
  }

  Widget _balance(AppLocalizations l10n, bool isDark, Color outline) {
    final btc = NumberFormat.currency(symbol: '\u20BF', decimalDigits: 8)
        .format(wallet.balance);
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
          gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppThemes.primary.withValues(alpha: 0.1),
                isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight
              ]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: outline)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l10n.balance,
              style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.44,
                  color: Color(0xFF94A3B8))),
          const SizedBox(height: 12),
          Text(btc,
              style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -1,
                  fontFamily: 'monospace',
                  color: AppThemes.primary)),
          const SizedBox(height: 8),
          Text(
              '${l10n.lastSynced} \u00B7 ${wallet.lastSynced != null ? DateFormat('MMM d, yyyy HH:mm').format(wallet.lastSynced!) : 'N/A'}',
              style: const TextStyle(
                  fontSize: 11,
                  fontFamily: 'monospace',
                  color: Color(0xFF94A3B8))),
        ])),
        Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                color: isDark ? Colors.white : Colors.black87),
            alignment: Alignment.center,
            child:
                const Icon(Icons.qr_code, size: 48, color: Color(0xFF0F172A))),
      ]),
    );
  }

  Widget _meta(BuildContext context, AppLocalizations l10n, String ntw) {
    final theme = Theme.of(context);
    return MetricsGrid(
      columnsForWidth: (_) => MediaQueryService.isCompact(context) ? 1 : 2,
      metrics: [
        MetricEntry(l10n.network_label, 'Bitcoin Mainnet',
            color: theme.colorScheme.onSurface),
        MetricEntry(
          l10n.derivation,
          ntw,
          color: theme.colorScheme.onSurface,
        ),
        MetricEntry(
          l10n.connected,
          DateFormat('MMM d, yyyy').format(wallet.connectedDate),
          color: theme.colorScheme.onSurface,
        ),
        MetricEntry(l10n.transactions, '${wallet.transactions.length}',
            color: theme.colorScheme.onSurface),
      ],
    );
  }

  Widget _addressMetrics(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final outline = theme.colorScheme.outline;
    return MetricsGrid(
      columnsForWidth: (_) => 1,
      metrics: [
        MetricEntry(
          l10n.publicAddress,
          FormattingService.shorten(wallet.address),
          icon: Icons.copy,
          color: theme.colorScheme.onSurface,
          onTap: () async {
            await FormattingService.copyToClipboard(wallet.address);
            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(l10n.addressCopied),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          },
          subtitle: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _actionChip(
                outline,
                Icons.copy,
                l10n.copy,
                () async {
                  await FormattingService.copyToClipboard(wallet.address);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(l10n.addressCopied),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(width: 8),
              _actionChip(
                outline,
                Icons.open_in_new,
                l10n.explore,
                () {
                  final url = Uri.parse(
                      'https://mempool.space/address/${wallet.address}');
                  launchUrl(url, mode: LaunchMode.externalApplication);
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionChip(
      Color outline, IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: outline)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 14, color: const Color(0xFF94A3B8)),
          const SizedBox(width: 4),
          Text(label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8))),
        ]),
      ),
    );
  }

  Widget _txSection(
      BuildContext context, AppLocalizations l10n, Color outline) {
    final txs =
        wallet.transactions.map((btx) => _toTransactionInfoDto(btx)).toList();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.receipt_long, size: 16, color: Color(0xFF94A3B8)),
        const SizedBox(width: 8),
        Text(l10n.recentActivity,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFFF1F5F9))),
        const SizedBox(width: 8),
        Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(4),
                border: Border.all(color: outline)),
            child: Text('${txs.length}',
                style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Color(0xFF94A3B8)))),
      ]),
      const SizedBox(height: 12),
      if (txs.isEmpty)
        Padding(
            padding: const EdgeInsets.all(32),
            child: Center(child: Text(l10n.noTransactions)))
      else
        ListView(
          padding: EdgeInsets.zero,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: txs
              .map((transaction) => TransactionRow(transaction))
              .toList()
              .divide(const SizedBox(height: 8)),
        ),
    ]);
  }

  TransactionInfoDto _toTransactionInfoDto(BlockchainTransactionDto btx) {
    return TransactionInfoDto(
      id: btx.transactionHash,
      timestamp: btx.timestamp,
      btcAmount: btx.amount,
      fiatAmount: btx.fiatValue,
      marketPrice: btx.marketPrice,
      type: btx.transactionType,
      source: TransactionSourceDto(
        identifier: wallet.id,
        name: wallet.walletName,
        type: TransactionSourceType.wallet,
      ),
    );
  }

  String _short(String addr) => addr.length < 10
      ? addr
      : '${addr.substring(0, 6)}\u2026${addr.substring(addr.length - 4)}';

  String _network(String addr) {
    if (addr.startsWith('bc1p')) return 'Taproot \u00B7 P2TR';
    if (addr.startsWith('bc1q')) return 'Native SegWit \u00B7 P2WPKH';
    if (addr.startsWith('3')) return 'SegWit \u00B7 P2SH-P2WPKH';
    return 'Legacy \u00B7 P2PKH';
  }
}
