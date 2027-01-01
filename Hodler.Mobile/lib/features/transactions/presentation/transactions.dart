import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/application/privacy_cubit.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/file_saver.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_app_bar.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/exchange/application/exchange_event.dart';
import 'package:hodler/features/exchange/presentation/exchange_connection_wizard.dart';
import 'package:hodler/features/settings/presentation/pages/restore_portfolio_page.dart';
import 'package:hodler/features/transactions/presentation/empty_transactions_view.dart';
import 'package:hodler/features/transactions/presentation/widgets/transactions_section.dart';
import 'package:hodler/features/wallets/presentation/wallet_connection_form.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/loading_indicator.dart';
import '../application/transaction_bloc.dart';
import '../domain/sort_option.dart';
import '../domain/transaction_error_messages.dart';
import '../domain/transaction_filter.dart';
import '../domain/transaction_info_dto.dart';
import 'add_transaction_form.dart';

class TransactionsPage extends StatefulWidget {
  /// Wallet ids the dashboard currently has loaded. Wallet rows outside this
  /// set are orphaned imports and stay deletable; null keeps every wallet row
  /// read-only because connectivity is unknown.
  final Set<String>? connectedWalletIds;

  const TransactionsPage({super.key, this.connectedWalletIds});

  @override
  State<TransactionsPage> createState() => _TransactionsPageState();
}

class _TransactionsPageState extends State<TransactionsPage> {
  final notificationService = getIt<NotificationService>();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  List<TransactionInfoDto> _transactions = [];
  List<TransactionInfoDto> _allTransactions = [];
  bool _isLoading = false;
  bool _isExporting = false;
  bool _hasActiveFilter = false;
  TransactionFilter _currentFilter = TransactionFilter.empty;
  SortOption _sortOption = SortOption.date;
  SortOrder _sortOrder = SortOrder.descending;

  double _apiNetBtc = 0;
  double? _apiNetFiat;
  int _sectionKey = 0;

  @override
  void initState() {
    super.initState();
    _isLoading = true;
    context.read<TransactionBloc>().add(LoadTransactions());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    return PrivacyBuilder(
      builder: (context, valuesHidden) =>
          BlocListener<TransactionBloc, TransactionState>(
            listener: (context, state) {
              final l10n = AppLocalizations.of(context)!;
              if (state is TransactionError) {
                // The add/edit form shows save failures inline and keeps the entered
                // values, so do not stack a snackbar on top of it.
                final hasFormOnTop =
                    !(ModalRoute.of(context)?.isCurrent ?? true);
                if (!hasFormOnTop) {
                  notificationService.error(
                    context,
                    localizedTransactionError(l10n, state.message),
                  );
                }
                setState(() {
                  _isLoading = false;
                  _isExporting = false;
                });
              } else if (state is TransactionsExported) {
                setState(() => _isExporting = false);
                _handleExportCompleted(context, state.bytes, l10n);
              } else if (state is TransactionsLoaded) {
                setState(() {
                  _isLoading = false;
                  _transactions = state.transactions;
                  if (state.filter.isEmpty) {
                    _allTransactions = state.transactions;
                  }
                  _hasActiveFilter = !state.filter.isEmpty;
                  _currentFilter = state.filter;
                  _sortOption = state.sortOption;
                  _sortOrder = state.sortOrder;
                  _apiNetBtc = state.netBtc;
                  _apiNetFiat = state.netFiatAmount;
                });
              } else if (state is TransactionsFiltered) {
                setState(() {
                  _isLoading = false;
                  _transactions = state.transactions;
                  _hasActiveFilter = state.hasActiveFilter;
                  _currentFilter = state.filter;
                  _sortOption = state.sortOption;
                  _sortOrder = state.sortOrder;
                });
              } else if (state is TransactionAdded) {
                notificationService.success(context, l10n.transactionAdded);
              } else if (state is TransactionUpdated) {
                notificationService.success(context, l10n.transactionUpdated);
              } else if (state is TransactionDeleted) {
                notificationService.success(context, l10n.transactionDeleted);
              }
            },
            child: Scaffold(
              key: scaffoldKey,
              appBar: HodlerAppBar(
                title: l10n.transactions,
                actions: [
                  IconButton(
                    tooltip: l10n.exportTransactions,
                    onPressed: _isExporting ? null : _exportTransactions,
                    icon: const Icon(Icons.download_rounded),
                  ),
                  const PrivacyToggleButton(),
                ],
              ),
              body: SafeArea(
                child: RefreshIndicator(
                  onRefresh: () async {
                    setState(() {
                      _isLoading = true;
                      _sectionKey++;
                    });
                    context.read<TransactionBloc>().add(
                      LoadTransactions(forceReload: true),
                    );
                  },
                  child: _isLoading
                      ? const Center(child: LoadingIndicator())
                      : _transactions.isEmpty && !_hasActiveFilter
                      ? _buildEmptyState()
                      : _buildSliverContent(l10n, cs, valuesHidden),
                ),
              ),
              floatingActionButton: FloatingActionButton(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => AddTransactionForm()),
                ),
                child: const Icon(Icons.add_rounded),
              ),
            ),
          ),
    );
  }

  Widget _buildEmptyState() {
    return NoTransactionsView(
      onConnectCryptoWallet: _navigateToConnectWallet,
      onConnectCryptoExchange: _navigateToConnectExchange,
      onRestoreFromBackup: _navigateToRestoreBackup,
    );
  }

  Widget _buildSliverContent(
    AppLocalizations l10n,
    ColorScheme cs,
    bool valuesHidden,
  ) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: SizedBox(
                width: 1440,
                child: _buildHeader(l10n, cs, valuesHidden),
              ),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: TransactionsSectionSliver(
            key: ValueKey(_sectionKey),
            transactions: _transactions,
            allTransactions: _allTransactions,
            filter: _currentFilter,
            sortOption: _sortOption,
            sortOrder: _sortOrder,
            onFilterChanged: (filter) =>
                context.read<TransactionBloc>().add(FilterTransactions(filter)),
            onSortChanged: (option, order) => context
                .read<TransactionBloc>()
                .add(SortTransactions(option, order)),
            showEmptyMessage: _hasActiveFilter,
            valuesHidden: valuesHidden,
            connectedWalletIds: widget.connectedWalletIds,
            pageHorizontalInset: 32,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 24)),
      ],
    );
  }

  Widget _buildHeader(
    AppLocalizations l10n,
    ColorScheme cs,
    bool valuesHidden,
  ) {
    final btc = _formatNetBtc(_apiNetBtc);
    final fiat = _apiNetFiat != null ? _formatAmount(_apiNetFiat!) : '-';
    final muted = cs.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.only(top: 12, bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.ledger.toUpperCase(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: cs.onSurfaceVariant,
              letterSpacing: 2.16,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.transactions,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            l10n.transactionLedgerDescription,
            style: TextStyle(
              fontSize: 13,
              color: cs.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 18),
          MetricsGrid(
            metrics: [
              MetricEntry(
                l10n.netBtc,
                valuesHidden ? privacyMask : btc,
                description: l10n.netBtcTooltip,
                color: valuesHidden
                    ? muted
                    : !btc.startsWith('-') && btc != '-'
                    ? AppThemes.positiveColor(context)
                    : AppThemes.negativeColor(context),
              ),
              MetricEntry(
                l10n.netFiat,
                valuesHidden ? privacyMask : fiat,
                description: l10n.netFiatTooltip,
                color: valuesHidden
                    ? muted
                    : !fiat.startsWith('-') && fiat != '-'
                    ? AppThemes.positiveColor(context)
                    : AppThemes.negativeColor(context),
              ),
            ],
            columnsForWidth: (_) => 2,
          ),
        ],
      ),
    );
  }

  void _exportTransactions() {
    if (_isExporting) return;
    setState(() => _isExporting = true);
    context.read<TransactionBloc>().add(const ExportTransactions());
  }

  Future<void> _handleExportCompleted(
    BuildContext context,
    Uint8List bytes,
    AppLocalizations l10n,
  ) async {
    final timestamp = DateFormat('yyyyMMdd-HHmmss').format(DateTime.now());
    final fileName = 'portfolio-export-$timestamp.csv';
    final saved = await saveFileBytes(
      bytes: bytes,
      fileName: fileName,
      dialogTitle: l10n.exportTransactions,
    );
    if (!context.mounted) return;
    if (saved == true) {
      notificationService.success(context, l10n.transactionsExportSuccess);
    } else if (saved == false) {
      notificationService.error(context, l10n.transactionsExportError);
    }
  }

  String _formatNetBtc(double value) {
    final sign = value >= 0 ? '+' : '';
    return '$sign\u20BF ${value.abs().toStringAsFixed(6)}';
  }

  String _formatAmount(double amount) {
    final sign = amount >= 0 ? '+' : '';
    final currency = _transactions.isNotEmpty
        ? _transactions.first.fiatAmount.fiatCurrency
        : FiatCurrency.usDollar;
    return '$sign${FiatAmountDto(amount: amount.abs(), fiatCurrency: currency)}';
  }

  void _navigateToConnectWallet() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ConnectWalletForm()),
    );
  }

  void _navigateToConnectExchange() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => ExchangeConnectionWizard(
        onConnect: (exchangeType, apiKey, secret, passphrase) {
          context.read<ExchangeBloc>().add(
            ConnectExchange(
              cryptoExchangeId: exchangeType,
              apiKey: apiKey,
              secret: secret,
              passphrase: passphrase,
            ),
          );
          Navigator.pop(context);
          context.read<TransactionBloc>().add(LoadTransactions());
        },
      ),
    );
  }

  void _navigateToRestoreBackup() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RestorePortfolioPage()),
    );
  }
}
