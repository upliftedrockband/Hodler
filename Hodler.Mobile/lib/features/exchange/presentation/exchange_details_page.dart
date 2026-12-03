import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/application/privacy_cubit.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_app_bar.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/exchange/application/exchange_event.dart';
import 'package:hodler/features/exchange/domain/exchange_data.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/domain/sort_option.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/widgets/transactions_section.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class ExchangeDetailsPage extends StatefulWidget {
  final ExchangeDto exchange;

  const ExchangeDetailsPage({super.key, required this.exchange});

  @override
  State<ExchangeDetailsPage> createState() => _ExchangeDetailsPageState();
}

class _ExchangeDetailsPageState extends State<ExchangeDetailsPage> {
  final _notificationService = getIt<NotificationService>();
  List<TransactionInfoDto> _allExchangeTransactions = [];

  String get _srcId => widget.exchange.cryptoExchangeId.index.toString();

  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(LoadTransactions());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return PrivacyBuilder(
      builder: (context, valuesHidden) =>
          BlocListener<TransactionBloc, TransactionState>(
            listener: (context, state) {
              if (state is TransactionAdded) {
                _notificationService.success(context, l10n.transactionAdded);
              }
              if (state is TransactionUpdated) {
                _notificationService.success(context, l10n.transactionUpdated);
              }
              if (state is TransactionDeleted) {
                _notificationService.success(context, l10n.transactionDeleted);
              }
            },
            child: Scaffold(
              backgroundColor: context.theme.scaffoldBackgroundColor,
              appBar: HodlerAppBar(
                title:
                    '${l10n.exchange} \u00B7 ${widget.exchange.cryptoExchangeId.name}',
                actions: [
                  IconButton(
                    tooltip: l10n.refresh,
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      context.read<ExchangeBloc>().add(
                        SyncExchange(widget.exchange.cryptoExchangeId),
                      );
                      context.read<TransactionBloc>().add(LoadTransactions());
                    },
                  ),
                  const PrivacyToggleButton(),
                ],
              ),
              body: BlocBuilder<TransactionBloc, TransactionState>(
                buildWhen: (p, c) =>
                    c is TransactionsLoaded || c is TransactionsFiltered,
                builder: (context, state) {
                  final transactions = state is TransactionsLoaded
                      ? state.transactions
                      : state is TransactionsFiltered
                      ? state.transactions
                      : <TransactionInfoDto>[];
                  final filter = state is TransactionsLoaded
                      ? state.filter
                      : state is TransactionsFiltered
                      ? state.filter
                      : TransactionFilter.empty;
                  final ex = transactions
                      .where(
                        (t) =>
                            t.source != null &&
                            t.source!.type ==
                                TransactionSourceType.cryptoExchange &&
                            t.source!.identifier == _srcId,
                      )
                      .toList();
                  if (filter.isEmpty) {
                    _allExchangeTransactions = ex;
                  }
                  final spacing = context.spacing;

                  return CustomScrollView(
                    slivers: [
                      SliverPadding(
                        padding: EdgeInsets.symmetric(
                          horizontal: spacing.xl,
                          vertical: spacing.lg,
                        ),
                        sliver: SliverMainAxisGroup(
                          slivers: [
                            SliverToBoxAdapter(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildIdentity(),
                                  spacing.gapLg,
                                  _buildMetrics(ex, valuesHidden),
                                  spacing.gapXl,
                                ],
                              ),
                            ),
                            _buildTransactions(state, ex, filter, valuesHidden),
                            SliverToBoxAdapter(child: spacing.gapXl),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
    );
  }

  Widget _buildIdentity() {
    final ex = widget.exchange;
    final l10n = context.l10n;
    final theme = context.theme;
    final cs = theme.colorScheme;
    final spacing = context.spacing;
    final positive = AppThemes.positiveColor(context);
    return Container(
      padding: EdgeInsets.all(spacing.xl),
      child: Row(
        children: [
          _buildExchangeMark(ex),
          spacing.gapWLg,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.connectedExchange.toUpperCase(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.44,
                    color: cs.onSurfaceVariant,
                  ),
                ),
                spacing.gapXs,
                Text(ex.name, style: theme.textTheme.headlineLarge),
                spacing.gapXs,
                Row(
                  children: [
                    Icon(Icons.sync, size: 12, color: positive),
                    spacing.gapWXs,
                    Text(
                      ex.lastSynced != null
                          ? '${l10n.lastSynced} ${DateFormat('MMM d, yyyy HH:mm').format(ex.lastSynced!)}'
                          : '',
                      style: AppThemes.mono(11, cs.onSurfaceVariant),
                    ),
                  ],
                ),
                spacing.gapXs,
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: spacing.sm,
                    vertical: spacing.xs,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(context.radii.sm),
                    border: Border.all(color: positive.withValues(alpha: 0.35)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.verified_user, size: 12, color: positive),
                      spacing.gapWXs,
                      Text(
                        l10n.active.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.8,
                          color: positive,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The exchange's official brand mark on a white plate, matching the
  /// connection wizard. Unknown exchanges fall back to a monogram tile.
  Widget _buildExchangeMark(ExchangeDto exchange) {
    final theme = context.theme;
    final exchangeInfo = ExchangeData.getExchangeById(
      exchange.cryptoExchangeId,
    );
    final monogram = _monogram(exchange.name);
    final plate = BoxDecoration(
      color: AppThemes.surfaceLight,
      borderRadius: BorderRadius.circular(context.radii.md),
      border: Border.all(color: theme.colorScheme.outline),
    );

    final monogramTile = Container(
      width: 64,
      height: 64,
      decoration: plate,
      alignment: Alignment.center,
      child: Text(
        monogram,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: AppThemes.textLight,
        ),
      ),
    );

    if (exchangeInfo == null) return monogramTile;

    return Container(
      width: 64,
      height: 64,
      padding: EdgeInsets.all(context.spacing.sm),
      decoration: plate,
      child: Image.asset(
        exchangeInfo.logoPath,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => Center(
          child: Text(
            monogram,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppThemes.textLight,
            ),
          ),
        ),
      ),
    );
  }

  String _monogram(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed.substring(0, trimmed.length < 2 ? 1 : 2).toUpperCase();
  }

  Widget _buildMetrics(
    List<TransactionInfoDto> transactions,
    bool valuesHidden,
  ) {
    final l10n = context.l10n;
    final theme = context.theme;
    final cs = theme.colorScheme;
    final spacing = context.spacing;
    // Transactions carry their own fiat currency; net them in that currency
    // instead of assuming euro.
    final currency = transactions.isNotEmpty
        ? transactions.first.fiatAmount.fiatCurrency
        : FiatCurrency.euro;
    final netFiat = NumberFormat.currency(
      symbol: currency.symbol,
      decimalDigits: 2,
    ).format(_netFiat(transactions).abs());
    final totalBtc = NumberFormat.currency(
      symbol: '\u20BF',
      decimalDigits: 4,
    ).format(_totalBtc(transactions));

    final muted = cs.onSurfaceVariant;

    return MetricsGrid(
      columnsForWidth: (_) => MediaQueryService.isCompact(context) ? 1 : 3,
      metrics: [
        MetricEntry(
          l10n.netFiatSpent,
          valuesHidden ? privacyMask : netFiat,
          description: l10n.netFiatTooltip,
          color: valuesHidden ? muted : cs.onSurface,
          subtitle: Text(currency.shortName),
        ),
        MetricEntry(
          l10n.totalBitcoin,
          valuesHidden ? privacyMask : totalBtc,
          description: l10n.totalBitcoinTooltip,
          color: valuesHidden ? muted : AppThemes.primaryTextColor(context),
          subtitle: Text(l10n.netOfBuysAndTransfers),
        ),
        MetricEntry(
          l10n.apiKey,
          widget.exchange.maskedApiKey ?? l10n.noData,
          color: cs.onSurface,
          subtitle: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.verified_user_outlined,
                size: 14,
                color: cs.onSurfaceVariant,
              ),
              spacing.gapWXs,
              Text(l10n.aes256Encrypted),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTransactions(
    TransactionState state,
    List<TransactionInfoDto> transactions,
    TransactionFilter filter,
    bool valuesHidden,
  ) {
    return TransactionsSectionSliver(
      transactions: transactions,
      allTransactions: _allExchangeTransactions.isEmpty
          ? transactions
          : _allExchangeTransactions,
      valuesHidden: valuesHidden,
      filter: filter,
      pageHorizontalInset: context.spacing.xl * 2,
      sortOption: state is TransactionsLoaded
          ? state.sortOption
          : state is TransactionsFiltered
          ? state.sortOption
          : SortOption.date,
      sortOrder: state is TransactionsLoaded
          ? state.sortOrder
          : state is TransactionsFiltered
          ? state.sortOrder
          : SortOrder.descending,
      onFilterChanged: (next) =>
          context.read<TransactionBloc>().add(FilterTransactions(next)),
      onSortChanged: (option, order) =>
          context.read<TransactionBloc>().add(SortTransactions(option, order)),
    );
  }

  double _netFiat(List<TransactionInfoDto> transactions) {
    double n = 0;
    for (final t in transactions) {
      if (t.type.isReceiveOrBuy) {
        n += t.fiatAmount.amount.abs();
      } else if (t.type.isSendOrSell) {
        n -= t.fiatAmount.amount.abs();
      }
    }
    return n;
  }

  double _totalBtc(List<TransactionInfoDto> transactions) {
    double b = 0;
    for (final t in transactions) {
      if (t.type.isReceiveOrBuy) {
        b += t.btcAmount.abs();
      } else if (t.type.isSendOrSell) {
        b -= t.btcAmount.abs();
      }
    }
    return b;
  }
}
