import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/application/privacy_cubit.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/bottom_sheet_header.dart';
import 'package:hodler/core/widgets/hodler_app_bar.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/transactions/domain/sort_option.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/presentation/widgets/transactions_section.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/models/transaction_source_dto.dart';
import '../../dashboard/application/portfolio/portfolio_bloc.dart';
import '../../dashboard/application/portfolio/portfolio_event.dart';
import '../../dashboard/application/portfolio/portfolio_state.dart';
import '../../dashboard/data/portfolio_service.dart';
import '../../dashboard/domain/portfolio/bitcoin_wallet_dto.dart';
import '../../dashboard/domain/portfolio/bitcoin_wallet_sync_status.dart';
import '../domain/wallet_sync_message.dart';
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
  late BitcoinWalletDto _wallet;
  bool _retryingSync = false;
  StreamSubscription<PortfolioState>? _portfolioSubscription;

  BitcoinWalletDto get wallet => _wallet;
  BitcoinWalletSyncStatus get _syncStatus => wallet.syncStatus;

  @override
  void initState() {
    super.initState();
    _wallet = widget.wallet;
    if (getIt.isRegistered<PortfolioBloc>()) {
      _portfolioSubscription = getIt<PortfolioBloc>().stream.listen((state) {
        if (state is! WalletsLoaded) return;
        for (final candidate in state.wallets) {
          if (candidate.id == _wallet.id) {
            if (!mounted) return;
            setState(() => _wallet = candidate);
            return;
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _portfolioSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PrivacyBuilder(
      builder: (context, valuesHidden) => _buildPage(valuesHidden),
    );
  }

  Widget _buildPage(bool valuesHidden) {
    final l10n = AppLocalizations.of(context)!;
    final primaryAddress = wallet.addresses.isEmpty
        ? null
        : wallet.addresses.first;
    final ntw = primaryAddress == null
        ? '\u2014'
        : _derivationFor(primaryAddress);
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
      extendBodyBehindAppBar: true,
      appBar: HodlerAppBar(
        title: '${l10n.wallet} \u00B7 ${wallet.walletName}',
        actions: const [PrivacyToggleButton()],
      ),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: glassAppBarInset(
              context,
            ).add(const EdgeInsets.symmetric(horizontal: 24, vertical: 16)),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _identity(l10n),
                      const SizedBox(height: 16),
                      _balance(l10n, valuesHidden),
                      const SizedBox(height: 16),
                      _meta(context, l10n, ntw),
                      const SizedBox(height: 16),
                      _addressesSection(context, l10n),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
                _txSection(allTransactions, transactions, valuesHidden),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _identity(AppLocalizations l10n) {
    final theme = context.theme;
    final cs = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.wallet.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            letterSpacing: 1.44,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          wallet.walletName,
          style: AppThemes.mono(
            28,
            cs.onSurface,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _statusBadge(l10n),
            if (_syncStatus == BitcoinWalletSyncStatus.failed)
              _retryAction(l10n),
            _badge(cs.onSurfaceVariant, Icons.visibility, l10n.watchOnly),
          ],
        ),
        if (_syncStatus == BitcoinWalletSyncStatus.failed) ...[
          const SizedBox(height: 10),
          _failureBanner(l10n),
        ],
      ],
    );
  }

  Widget _retryAction(AppLocalizations l10n) {
    final color = AppThemes.primaryTextColor(context);
    return Tooltip(
      message: l10n.retrySync,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _retryingSync ? null : _retrySync,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: color.withValues(alpha: 0.35)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_retryingSync)
                  SizedBox(
                    width: 11,
                    height: 11,
                    child: CircularProgressIndicator(strokeWidth: 1.5, color: color),
                  )
                else
                  Icon(Icons.refresh, size: 12, color: color),
                const SizedBox(width: 4),
                Text(
                  l10n.retry,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _failureBanner(AppLocalizations l10n) {
    final errorColor = AppThemes.errorColor(context);
    final cs = context.theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: errorColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: errorColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.error_outline, size: 16, color: errorColor),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              walletSyncFailureMessage(l10n, wallet.syncFailureCode),
              style: context.theme.textTheme.bodySmall?.copyWith(
                height: 1.4,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(AppLocalizations l10n) {
    switch (_syncStatus) {
      case BitcoinWalletSyncStatus.syncing:
        return _badge(
          AppThemes.warningColor(context),
          Icons.sync,
          l10n.syncing,
          iconSize: 12,
        );
      case BitcoinWalletSyncStatus.failed:
        return _badge(
          AppThemes.errorColor(context),
          Icons.error_outline,
          wallet.syncFailureCode == 'invalid_address'
              ? l10n.invalidWalletAddress
              : l10n.syncFailed,
          iconSize: 12,
        );
      case BitcoinWalletSyncStatus.synced:
        return _badge(
          AppThemes.positiveColor(context),
          Icons.circle,
          l10n.synced,
          iconSize: 6,
        );
    }
  }

  Future<void> _retrySync() async {
    setState(() => _retryingSync = true);
    final result = await getIt<PortfolioService>().retryWalletSync(wallet.id);
    if (!mounted) return;
    result.fold(
      (_) {
        setState(() => _retryingSync = false);
        // The retry endpoint persisted Syncing before returning. Reload the wallet list so this
        // screen renders the backend state instead of synthesizing a local status override.
        if (getIt.isRegistered<PortfolioBloc>()) {
          getIt<PortfolioBloc>().add(const LoadConnectedWallets());
        }
      },
      (_) {
        setState(() => _retryingSync = false);
        getIt<NotificationService>().error(
          context,
          AppLocalizations.of(context)!.retryRequestFailed,
        );
      },
    );
  }

  /// Hairline status chip. The fill is left out on purpose: a 10% tint of the
  /// label colour lifts the surface towards the text and drops a 10px label
  /// under 4.5:1 in the light theme.
  Widget _badge(
    Color color,
    IconData icon,
    String text, {
    double iconSize = 12,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _balance(AppLocalizations l10n, bool valuesHidden) {
    final theme = context.theme;
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final btc = NumberFormat.currency(
      symbol: '\u20BF',
      decimalDigits: 8,
    ).format(wallet.balance);
    return Container(
      padding: const EdgeInsets.all(24),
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
        border: Border.all(color: cs.outline),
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
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.44,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 12),
                // A satoshi-precise balance is wider than a phone card; scale
                // it down instead of wrapping the amount mid-number.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: PrivacyText(
                    btc,
                    hidden: valuesHidden,
                    maxLines: 1,
                    style: AppThemes.mono(
                      40,
                      AppThemes.primaryTextColor(context),
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1,
                    ),
                    hiddenStyle: AppThemes.mono(
                      40,
                      cs.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${l10n.lastSynced} \u00B7 ${wallet.lastSynced != null ? DateFormat('MMM d, yyyy HH:mm').format(wallet.lastSynced!) : 'N/A'}',
                  style: AppThemes.mono(11, cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          // The address itself on a white plate, dark modules and a quiet
          // zone, so a phone camera can read it in either theme. Without a
          // known address there is nothing to encode.
          if (wallet.addresses.isNotEmpty) ...[
            const SizedBox(width: 16),
            Semantics(
              button: true,
              label: l10n.showQrCode,
              excludeSemantics: true,
              child: Tooltip(
                message: l10n.showQrCode,
                child: _qrPlate(
                  size: 96,
                  padding: 8,
                  onTap: () => _showAddressQr(l10n),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  /// White plate with near-black modules: QR ink must stay dark and the
  /// margin must stay light, in both themes.
  Widget _qrPlate({
    required double size,
    required double padding,
    VoidCallback? onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: cs.outline),
      ),
      child: Material(
        color: AppThemes.surfaceLight,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.all(padding),
            child: QrImageView(
              data: wallet.primaryAddress,
              padding: EdgeInsets.zero,
              backgroundColor: AppThemes.surfaceLight,
              errorCorrectionLevel: QrErrorCorrectLevel.M,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppThemes.textLight,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AppThemes.textLight,
              ),
              semanticsLabel: AppLocalizations.of(context)!.publicAddress,
              errorStateBuilder: (_, _) => const Icon(
                Icons.qr_code,
                size: 48,
                color: AppThemes.textLight,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showAddressQr(AppLocalizations l10n) {
    return showDialog<void>(
      context: context,
      builder: (ctx) {
        final cs = Theme.of(ctx).colorScheme;
        // 240dp keeps a 29-module address well above 6dp per module, where
        // the 96dp plate is only good for a camera held up close.
        final plateSize = math.min(260.0, MediaQuery.sizeOf(ctx).width - 96);
        return AlertDialog(
          backgroundColor: cs.surface,
          title: Text(l10n.publicAddress),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _qrPlate(size: plateSize, padding: 16),
              const SizedBox(height: 16),
              SelectableText(
                wallet.primaryAddress,
                textAlign: TextAlign.center,
                style: AppThemes.mono(12, cs.onSurfaceVariant),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.close),
            ),
            FilledButton.tonalIcon(
              onPressed: () async {
                await FormattingService.copyToClipboard(wallet.primaryAddress);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(l10n.addressCopied),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              icon: const Icon(Icons.copy, size: 16),
              label: Text(l10n.copy),
            ),
          ],
        );
      },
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

  /// Every address the wallet knows, not just the primary one. Hardware wallet
  /// imports derive a receive and a change address per used index, so the
  /// list is capped inline and the rest live in a sheet.
  static const int _maxInlineAddresses = 4;

  Widget _addressesSection(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final addresses = wallet.addresses;
    final visible = addresses.take(_maxInlineAddresses).toList();
    final hidden = addresses.length - visible.length;

    return Container(
      decoration: BoxDecoration(
        color: theme.brightness == Brightness.dark
            ? AppThemes.surfaceDark
            : AppThemes.surfaceLight,
        borderRadius: BorderRadius.circular(context.radii.md),
        border: Border.all(color: cs.outline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.publicAddresses.toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.12,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
                if (addresses.isNotEmpty)
                  Text(
                    l10n.addressesCount(addresses.length),
                    style: AppThemes.mono(11, cs.onSurfaceVariant),
                  ),
              ],
            ),
          ),
          if (addresses.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                l10n.noAddresses,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
              ),
            )
          else ...[
            for (var i = 0; i < visible.length; i++)
              _AddressRow(address: visible[i], isPrimary: i == 0),
            if (hidden > 0) _showAllAddressesRow(context, l10n),
          ],
        ],
      ),
    );
  }

  Widget _showAllAddressesRow(BuildContext context, AppLocalizations l10n) {
    final cs = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showAddressesSheet(l10n),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 12, 0),
          decoration: BoxDecoration(
            border: Border(top: BorderSide(color: cs.outline)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.showAllAddresses,
                  style: context.theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(Icons.expand_more, size: 18, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddressesSheet(AppLocalizations l10n) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => _AddressesSheet(addresses: wallet.addresses),
    );
  }

  Widget _txSection(
    List<TransactionInfoDto> allTransactions,
    List<TransactionInfoDto> transactions,
    bool valuesHidden,
  ) {
    return TransactionsSectionSliver(
      transactions: transactions,
      allTransactions: allTransactions,
      valuesHidden: valuesHidden,
      filter: _filter,
      pageHorizontalInset: 48,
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
}

String _derivationFor(String addr) {
  if (addr.startsWith('bc1p')) return 'Taproot \u00B7 P2TR';
  if (addr.startsWith('bc1q')) return 'Native SegWit \u00B7 P2WPKH';
  if (addr.startsWith('3')) return 'SegWit \u00B7 P2SH-P2WPKH';
  if (addr.startsWith('1')) return 'Legacy \u00B7 P2PKH';
  return '\u2014';
}

/// One known address: identifier, script type, and the two actions a holder
/// needs (copy and open in an explorer). Copy confirms in place so it works
/// both on the page and inside the sheet.
class _AddressRow extends StatefulWidget {
  const _AddressRow({required this.address, required this.isPrimary});

  final String address;
  final bool isPrimary;

  @override
  State<_AddressRow> createState() => _AddressRowState();
}

class _AddressRowState extends State<_AddressRow> {
  Timer? _copiedTimer;
  bool _copied = false;

  @override
  void dispose() {
    _copiedTimer?.cancel();
    super.dispose();
  }

  Future<void> _copy() async {
    await FormattingService.copyToClipboard(widget.address);
    if (!mounted) return;
    setState(() => _copied = true);
    _copiedTimer?.cancel();
    _copiedTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _explore() {
    final url = Uri.parse('https://mempool.space/address/${widget.address}');
    launchUrl(url, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Container(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: cs.outline)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Tooltip(
                    message: widget.address,
                    child: Text(
                      FormattingService.shorten(widget.address),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppThemes.mono(13, cs.onSurface),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          _derivationFor(widget.address),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppThemes.mono(11, cs.onSurfaceVariant),
                        ),
                      ),
                      if (widget.isPrimary) ...[
                        const SizedBox(width: 8),
                        _PrimaryTag(label: l10n.primaryAddress),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: _copied ? l10n.addressCopied : l10n.copyAddress,
            onPressed: _copy,
            color: _copied
                ? AppThemes.positiveColor(context)
                : cs.onSurfaceVariant,
            icon: Icon(
              _copied ? Icons.check_rounded : Icons.copy_rounded,
              size: 18,
            ),
          ),
          IconButton(
            tooltip: l10n.explore,
            onPressed: _explore,
            color: cs.onSurfaceVariant,
            icon: const Icon(Icons.open_in_new, size: 18),
          ),
          const SizedBox(width: 4),
        ],
      ),
    );
  }
}

class _PrimaryTag extends StatelessWidget {
  const _PrimaryTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: cs.onSurfaceVariant.withValues(alpha: 0.35)),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.6,
          color: cs.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Full address list. A bottom sheet keeps a descriptor import with many
/// derived addresses out of the page flow and builds rows lazily.
class _AddressesSheet extends StatelessWidget {
  const _AddressesSheet({required this.addresses});

  final List<String> addresses;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final height = MediaQuery.sizeOf(context).height;
    final initialSize = ((addresses.length * 84 + 140) / height).clamp(
      0.35,
      0.9,
    );

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Container(
          decoration: context.glassBottomSheet,
          child: SafeArea(
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: initialSize,
              minChildSize: 0.35,
              maxChildSize: 0.95,
              builder: (context, scrollController) {
                return Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: BottomSheetHeader(
                        title: l10n.publicAddresses,
                        closeTooltip: l10n.close,
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        padding: EdgeInsets.zero,
                        itemCount: addresses.length,
                        itemBuilder: (context, index) => _AddressRow(
                          address: addresses[index],
                          isPrimary: index == 0,
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
