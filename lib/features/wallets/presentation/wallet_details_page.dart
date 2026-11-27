import 'package:flutter/material.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_app_bar.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';
import 'package:hodler/features/transactions/domain/sort_option.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/presentation/widgets/transactions_section.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/transaction_source_dto.dart';
import '../../dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import '../../transactions/domain/blockchain_transaction_dto.dart';

class WalletDetailsPage extends StatefulWidget {
  final BitcoinWalletDto wallet;

  const WalletDetailsPage({super.key, required this.wallet});

  @override
  State<WalletDetailsPage> createState() => _WalletDetailsPageState();
}

class _WalletDetailsPageState extends State<WalletDetailsPage> {
  TransactionFilter _filter = TransactionFilter.empty;
  SortOption _sortOption = SortOption.date;
  SortOrder _sortOrder = SortOrder.descending;

  BitcoinWalletDto get wallet => widget.wallet;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outline = Theme.of(context).colorScheme.outline;
    final short = _short(wallet.primaryAddress);
    final ntw = _network(wallet.primaryAddress);
    final allTransactions = wallet.transactions
        .map(_toTransactionInfoDto)
        .toList();
    final transactions = _applySort(
      _applyFilter(allTransactions, _filter),
      _sortOption,
      _sortOrder,
    );

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: HodlerAppBar(title: '${l10n.wallet} \u00B7 ${wallet.walletName}'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _identity(
              l10n,
              short,
              Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            _balance(l10n, isDark, outline),
            const SizedBox(height: 16),
            _meta(context, l10n, ntw),
            const SizedBox(height: 16),
            _addressMetrics(context, l10n),
            const SizedBox(height: 24),
            _txSection(allTransactions, transactions),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _identity(AppLocalizations l10n, String short, Color muted) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.wallet.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.44,
            color: muted,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          wallet.walletName,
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
          short,
          style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _badge(AppThemes.success, Icons.circle, l10n.synced),
            const SizedBox(width: 8),
            _badge(muted, Icons.visibility, l10n.watchOnly),
          ],
        ),
      ],
    );
  }

  Widget _badge(Color c, IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: c.withValues(alpha: 0.1),
        border: Border.all(color: c.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: c == AppThemes.success ? 6 : 12, color: c),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: c,
            ),
          ),
        ],
      ),
    );
  }

  Widget _balance(AppLocalizations l10n, bool isDark, Color outline) {
    final btc = NumberFormat.currency(
      symbol: '\u20BF',
      decimalDigits: 8,
    ).format(wallet.balance);
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppThemes.primary.withValues(alpha: 0.1),
            isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: outline),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.balance,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.44,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  btc,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w600,
                    letterSpacing: -1,
                    fontFamily: 'monospace',
                    color: AppThemes.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${l10n.lastSynced} \u00B7 ${wallet.lastSynced != null ? DateFormat('MMM d, yyyy HH:mm').format(wallet.lastSynced!) : 'N/A'}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontFamily: 'monospace',
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: isDark ? Colors.white : Colors.black87,
            ),
            alignment: Alignment.center,
            child: const Icon(
              Icons.qr_code,
              size: 48,
              color: Color(0xFF0F172A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _meta(BuildContext context, AppLocalizations l10n, String ntw) {
    final theme = Theme.of(context);
    return MetricsGrid(
      columnsForWidth: (_) => MediaQueryService.isCompact(context) ? 1 : 2,
      metrics: [
        MetricEntry(
          l10n.network_label,
          'Bitcoin Mainnet',
          color: theme.colorScheme.onSurface,
        ),
        MetricEntry(l10n.derivation, ntw, color: theme.colorScheme.onSurface),
        MetricEntry(
          l10n.connected,
          DateFormat('MMM d, yyyy').format(wallet.connectedDate),
          color: theme.colorScheme.onSurface,
        ),
        MetricEntry(
          l10n.transactions,
          '${wallet.totalTransactionCount}',
          color: theme.colorScheme.onSurface,
        ),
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
          FormattingService.shorten(wallet.primaryAddress),
          icon: Icons.copy,
          color: theme.colorScheme.onSurface,
          onTap: () async {
            await FormattingService.copyToClipboard(wallet.primaryAddress);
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
              _actionChip(outline, Icons.copy, l10n.copy, () async {
                await FormattingService.copyToClipboard(wallet.primaryAddress);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(l10n.addressCopied),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                }
              }),
              const SizedBox(width: 8),
              _actionChip(outline, Icons.open_in_new, l10n.explore, () {
                final url = Uri.parse(
                  'https://mempool.space/address/${wallet.primaryAddress}',
                );
                launchUrl(url, mode: LaunchMode.externalApplication);
              }),
            ],
          ),
        ),
      ],
    );
  }

  Widget _actionChip(
    Color outline,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    final labelColor = Theme.of(context).colorScheme.onSurfaceVariant;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: outline),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: labelColor),
              const SizedBox(width: 4),
              Text(label, style: TextStyle(fontSize: 11, color: labelColor)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _txSection(
    List<TransactionInfoDto> allTransactions,
    List<TransactionInfoDto> transactions,
  ) {
    return TransactionsSection(
      transactions: transactions,
      allTransactions: allTransactions,
      filter: _filter,
      sortOption: _sortOption,
      sortOrder: _sortOrder,
      onFilterChanged: (next) => setState(() => _filter = next),
      onSortChanged: (option, order) => setState(() {
        _sortOption = option;
        _sortOrder = order;
      }),
    );
  }

  List<TransactionInfoDto> _applyFilter(
    List<TransactionInfoDto> transactions,
    TransactionFilter filter,
  ) {
    if (filter.isEmpty) return transactions;
    return transactions.where((transaction) {
      if (filter.type != null && !filter.type!.contains(transaction.type)) {
        return false;
      }
      final fiatAmount = transaction.fiatAmount.amount.abs();
      if (filter.minFiatAmount != null && fiatAmount < filter.minFiatAmount!) {
        return false;
      }
      if (filter.maxFiatAmount != null && fiatAmount > filter.maxFiatAmount!) {
        return false;
      }
      final btcAmount = transaction.btcAmount.abs();
      if (filter.minBtcAmount != null && btcAmount < filter.minBtcAmount!) {
        return false;
      }
      if (filter.maxBtcAmount != null && btcAmount > filter.maxBtcAmount!) {
        return false;
      }
      if (filter.startDate != null) {
        final startOfDay = DateTime(
          filter.startDate!.year,
          filter.startDate!.month,
          filter.startDate!.day,
        );
        if (transaction.timestamp.isBefore(startOfDay)) return false;
      }
      if (filter.endDate != null) {
        final endOfDay = DateTime(
          filter.endDate!.year,
          filter.endDate!.month,
          filter.endDate!.day,
          23,
          59,
          59,
        );
        if (transaction.timestamp.isAfter(endOfDay)) return false;
      }
      if (filter.sourceType != null &&
          transaction.source?.type != filter.sourceType) {
        return false;
      }
      if (filter.sourceIdentifier != null &&
          transaction.source?.identifier != filter.sourceIdentifier) {
        return false;
      }
      final query = filter.searchQuery?.toLowerCase();
      if (query != null && query.isNotEmpty) {
        final matches =
            transaction.id.toLowerCase().contains(query) ||
            transaction.btcAmount.toString().toLowerCase().contains(query) ||
            transaction.fiatAmount.toString().toLowerCase().contains(query) ||
            transaction.fiatAmount.fiatCurrency.longName.toLowerCase().contains(
              query,
            ) ||
            (transaction.source?.name?.toLowerCase().contains(query) ??
                false) ||
            (transaction.source?.identifier?.toLowerCase().contains(query) ??
                false);
        if (!matches) return false;
      }
      return true;
    }).toList();
  }

  List<TransactionInfoDto> _applySort(
    List<TransactionInfoDto> transactions,
    SortOption option,
    SortOrder order,
  ) {
    final list = List<TransactionInfoDto>.of(transactions);
    list.sort((a, b) {
      final comparison = switch (option) {
        SortOption.date => a.timestamp.compareTo(b.timestamp),
        SortOption.fiatAmount => a.fiatAmount.amount.abs().compareTo(
          b.fiatAmount.amount.abs(),
        ),
        SortOption.btcAmount => a.btcAmount.abs().compareTo(b.btcAmount.abs()),
        SortOption.marketPrice => a.marketPrice.amount.compareTo(
          b.marketPrice.amount,
        ),
      };
      return order == SortOrder.descending ? -comparison : comparison;
    });
    return list;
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
