import 'package:flutter/material.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/transactions/presentation/transaction_detail_view.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import '../../transactions/domain/blockchain_transaction_dto.dart';
import '../../transactions/domain/transaction_type.dart';

class WalletDetailsPage extends StatelessWidget {
  final BitcoinWalletDto wallet;

  const WalletDetailsPage({super.key, required this.wallet});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outline = Theme.of(context).colorScheme.outline;
    final short = _short(wallet.address);
    Color avColor;
    try {
      avColor = Color(int.parse(wallet.color.replaceFirst('#', '0xff')));
    } catch (_) {
      avColor = AppThemes.primary.withValues(alpha: 0.2);
    }
    final ntw = _network(wallet.address);

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context)),
        title: const Text('Wallet',
            style: TextStyle(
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
          _balance(isDark, outline),
          const SizedBox(height: 16),
          _meta(isDark, outline, ntw),
          const SizedBox(height: 16),
          _address(context, isDark, outline),
          const SizedBox(height: 24),
          _txSection(context, l10n, isDark, avColor, outline),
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
        _badge(AppThemes.success, Icons.circle, 'Synced'),
        const SizedBox(width: 8),
        _badge(muted, Icons.visibility, 'Watch-only'),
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

  Widget _balance(bool isDark, Color outline) {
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
          const Text('Balance',
              style: TextStyle(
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
              'Last synced \u00B7 ${wallet.lastSynced != null ? DateFormat('MMM d, yyyy HH:mm').format(wallet.lastSynced!) : 'N/A'}',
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

  Widget _meta(bool isDark, Color outline, String ntw) {
    final items = [
      ('Network', 'Bitcoin Mainnet'),
      ('Derivation', ntw),
      (
        'Connected',
        wallet.connectedDate != null
            ? DateFormat('MMM d, yyyy').format(wallet.connectedDate)
            : 'N/A'
      ),
      ('Transactions', '${wallet.transactions.length}')
    ];
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: outline)),
      clipBehavior: Clip.antiAlias,
      child: Column(children: [
        Row(children: [
          _cell(isDark, outline, items[0].$1, items[0].$2, true, true),
          _cell(isDark, outline, items[1].$1, items[1].$2, false, true),
        ]),
        Row(children: [
          _cell(isDark, outline, items[2].$1, items[2].$2, true, false),
          _cell(isDark, outline, items[3].$1, items[3].$2, false, false),
        ]),
      ]),
    );
  }

  Widget _cell(bool isDark, Color outline, String label, String value,
      bool right, bool bottom) {
    return Expanded(
        child: Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            decoration: BoxDecoration(
                color: isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
                border: Border(
                    right: right ? BorderSide(color: outline) : BorderSide.none,
                    bottom:
                        bottom ? BorderSide(color: outline) : BorderSide.none)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.12,
                      color: Color(0xFF94A3B8))),
              const SizedBox(height: 6),
              Text(value,
                  style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'monospace',
                      color: Color(0xFFF1F5F9))),
            ])));
  }

  Widget _address(BuildContext context, bool isDark, Color outline) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: context.institutionalZincCard,
      child: Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Public address',
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.12,
                  color: Color(0xFF94A3B8))),
          const SizedBox(height: 4),
          Text(wallet.address,
              style: const TextStyle(
                  fontSize: 14,
                  fontFamily: 'monospace',
                  color: Color(0xFFF1F5F9)),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ])),
        const SizedBox(width: 12),
        _btn(outline, Icons.copy, l10n.copy),
        const SizedBox(width: 8),
        _btn(outline, Icons.open_in_new, l10n.explore),
      ]),
    );
  }

  Widget _btn(Color outline, IconData icon, String label) {
    return GestureDetector(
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

  Widget _txSection(BuildContext context, AppLocalizations l10n, bool isDark,
      Color avColor, Color outline) {
    final txs = wallet.transactions;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        const Icon(Icons.receipt_long, size: 16, color: Color(0xFF94A3B8)),
        const SizedBox(width: 8),
        const Text('Recent Activity',
            style: TextStyle(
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
      Container(
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: outline)),
        clipBehavior: Clip.antiAlias,
        child: Column(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
                color: isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight),
            child: const Row(children: [
              SizedBox(
                  width: 44,
                  child: Text('Type',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: Color(0xFF94A3B8)))),
              Expanded(
                  flex: 4,
                  child: Text('Hash',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: Color(0xFF94A3B8)))),
              Expanded(
                  flex: 3,
                  child: Text('Date',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: Color(0xFF94A3B8)))),
              SizedBox(
                  width: 50,
                  child: Text('Status',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: Color(0xFF94A3B8)))),
              Expanded(
                  child: Text('Amount',
                      style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: Color(0xFF94A3B8)))),
            ]),
          ),
          if (txs.isEmpty)
            Padding(
                padding: const EdgeInsets.all(32),
                child: Center(child: Text(l10n.noTransactions))),
          for (int i = 0; i < txs.length; i++)
            _txRow(context, txs[i], i < txs.length - 1, outline),
        ]),
      ),
    ]);
  }

  Widget _txRow(BuildContext context, dynamic tx, bool divider, Color outline) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (tx is! BlockchainTransactionDto) return const SizedBox.shrink();
    final hash = tx.transactionHash;
    final shortHash = hash.length > 8 ? '${hash.substring(0, 8)}\u2026' : hash;
    final date = tx.timestamp;
    final amount = tx.amount;
    final status = tx.status.label;
    final isReceived = tx.transactionType == TransactionType.received ||
        tx.transactionType == TransactionType.buy;
    final c = isReceived ? AppThemes.success : AppThemes.error;
    final icn = isReceived ? Icons.arrow_downward : Icons.arrow_upward;
    final sign = isReceived ? '+' : '\u2212';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        hoverColor: AppThemes.primary.withValues(alpha: 0.04),
        onTap: () => showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            barrierColor: Colors.black54,
            builder: (_) =>
                TransactionDetailView(transaction: tx, onEdit: null)),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
              color: isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
              border: Border(
                  bottom: divider
                      ? BorderSide(color: outline.withValues(alpha: 0.4))
                      : BorderSide.none)),
          child: Row(children: [
            Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: c.withValues(alpha: 0.1),
                    border: Border.all(color: c.withValues(alpha: 0.3))),
                child: Icon(icn, size: 14, color: c)),
            const SizedBox(width: 12),
            Expanded(
                flex: 4,
                child: Text(shortHash,
                    style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: Color(0xFFD4D4D8)),
                    overflow: TextOverflow.ellipsis)),
            Expanded(
                flex: 3,
                child: Text(DateFormat('MMM d, yyyy').format(date),
                    style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'monospace',
                        color: Color(0xFF94A3B8)))),
            SizedBox(
                width: 50,
                child: Text(status,
                    style: const TextStyle(
                        fontSize: 11,
                        fontFamily: 'monospace',
                        color: Color(0xFF94A3B8)))),
            Expanded(
                child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                        '$sign${FormattingService.bitcoinAmount(amount.abs())} \u20BF',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'monospace',
                            color: c)))),
          ]),
        ),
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
