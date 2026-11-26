import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_app_bar.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/exchange/application/exchange_event.dart';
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
    return BlocListener<TransactionBloc, TransactionState>(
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
                      t.source!.type == TransactionSourceType.cryptoExchange &&
                      t.source!.identifier == _srcId,
                )
                .toList();
            if (filter.isEmpty) {
              _allExchangeTransactions = ex;
            }
            final nf = _netFiat(ex);
            final btc = _totalBtc(ex);
            final isDark = Theme.of(context).brightness == Brightness.dark;
            final outline = Theme.of(context).colorScheme.outline;

            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIdentity(isDark, outline),
                  const SizedBox(height: 16),
                  _buildMetrics(isDark, outline, nf, btc),
                  const SizedBox(height: 32),
                  _buildTransactions(state, ex, filter),
                  const SizedBox(height: 32),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildIdentity(bool isDark, Color outline) {
    final ex = widget.exchange;
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: isDark ? Colors.white : Colors.black87,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: outline),
            ),
            alignment: Alignment.center,
            child: Text(
              (ex.name ?? 'EX').substring(0, 2).toUpperCase(),
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.black : Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.connectedExchange.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.44,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  ex.name ?? '',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.sync, size: 11, color: AppThemes.success),
                    Gaps.gapW4,
                    Text(
                      ex.lastSynced != null
                          ? '${l10n.lastSynced} ${DateFormat('MMM d, yyyy HH:mm').format(ex.lastSynced!)}'
                          : '',
                      style: const TextStyle(
                        fontSize: 11,
                        fontFamily: 'JetBrains Mono, monospace',
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        color: AppThemes.success.withValues(alpha: 0.1),
                        border: Border.all(
                          color: AppThemes.success.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.verified_user,
                            size: 12,
                            color: AppThemes.success,
                          ),
                          SizedBox(width: 4),
                          Text(
                            l10n.active.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              color: AppThemes.success,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetrics(bool isDark, Color outline, double nf, double btc) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return MetricsGrid(
      columnsForWidth: (_) => MediaQueryService.isCompact(context) ? 1 : 3,
      metrics: [
        MetricEntry(
          l10n.netFiatSpent,
          subtitle: Padding(
            padding: const EdgeInsets.all(5.0),
            child: Text('All currency'),
          ),
          // todo: use FiatCurrency and right symbol
          '\u20AC${NumberFormat.currency(symbol: '\u20AC', decimalDigits: 2).format(nf.abs()).replaceAll('\u20AC', '')}',
          color: Theme.of(context).colorScheme.onSurface,
        ),
        MetricEntry(
          l10n.totalBitcoin,
          '\u20BF ${btc.toStringAsFixed(4)}',
          color: AppThemes.primary,
          subtitle: Padding(
            padding: const EdgeInsets.all(5.0),
            child: Text('Net of buys & transfers'),
          ),
        ),
        MetricEntry(
          l10n.apiKey,
          'kr........51d',
          color: Theme.of(context).colorScheme.onSurface,
          // todo: placeholder till it's implemented in api
          subtitle: Row(
            children: [
              Icon(Icons.verified_user_outlined),
              Text('AES-256 encrypted'),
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
  ) {
    return TransactionsSection(
      transactions: transactions,
      allTransactions: _allExchangeTransactions.isEmpty
          ? transactions
          : _allExchangeTransactions,
      filter: filter,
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
      } else if (t.type.isSendOrSell)
        n -= t.fiatAmount.amount.abs();
    }
    return n;
  }

  double _totalBtc(List<TransactionInfoDto> transactions) {
    double b = 0;
    for (final t in transactions) {
      if (t.type.isReceiveOrBuy) {
        b += t.btcAmount.abs();
      } else if (t.type.isSendOrSell)
        b -= t.btcAmount.abs();
    }
    return b;
  }
}
