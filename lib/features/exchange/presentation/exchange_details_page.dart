import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';
import 'package:hodler/core/widgets/removable_chip.dart';
import 'package:hodler/core/widgets/sort_bottom_sheet.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/exchange/application/exchange_event.dart';
import 'package:hodler/features/exchange/domain/exchange_dto.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/domain/sort_option.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/transaction_details_page.dart';
import 'package:hodler/features/transactions/presentation/transactions_filter_bottom_sheet.dart';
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
  final _searchController = TextEditingController();

  String get _srcId => widget.exchange.cryptoExchangeId.index.toString();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearch);
    context.read<TransactionBloc>().add(LoadTransactions());
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearch);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch() {
    final state = context.read<TransactionBloc>().state;
    final f = state is TransactionsLoaded
        ? state.filter
        : state is TransactionsFiltered
            ? state.filter
            : TransactionFilter.empty;
    context.read<TransactionBloc>().add(FilterTransactions(f.copyWith(
        searchQuery:
            _searchController.text.isEmpty ? null : _searchController.text)));
  }

  void _showFilterSheet(TransactionFilter f) {
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black54,
        builder: (_) => TransactionsFilterBottomSheet(
            currentFilter: f,
            onFilterApplied: (flt) {
              context.read<TransactionBloc>().add(FilterTransactions(flt));
            },
            onFilterReset: () {
              context.read<TransactionBloc>().add(
                    FilterTransactions(TransactionFilter.empty),
                  );
            }));
  }

  void _showSortSheet() {
    final state = context.read<TransactionBloc>().state;
    final sortOption = state is TransactionsLoaded
        ? state.sortOption
        : state is TransactionsFiltered
            ? state.sortOption
            : SortOption.date;
    final sortOrder = state is TransactionsLoaded
        ? state.sortOrder
        : state is TransactionsFiltered
            ? state.sortOrder
            : SortOrder.descending;
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black54,
        builder: (_) => SortBottomSheet(
            currentSortOption: sortOption,
            currentSortOrder: sortOrder,
            onSortChanged: (o, d) {
              context.read<TransactionBloc>().add(SortTransactions(o, d));
            }));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<TransactionBloc, TransactionState>(
      listener: (context, state) {
        if (state is TransactionAdded)
          _notificationService.success(context, l10n.transactionAdded);
        if (state is TransactionUpdated)
          _notificationService.success(context, l10n.transactionUpdated);
        if (state is TransactionDeleted)
          _notificationService.success(context, l10n.transactionDeleted);
      },
      child: Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        appBar: AppBar(
          leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context)),
          title: Text(
              '${l10n.exchange}} \u00B7 ${widget.exchange.cryptoExchangeId.name}',
              style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 1.44,
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          centerTitle: true,
          actions: [
            IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  context
                      .read<ExchangeBloc>()
                      .add(SyncExchange(widget.exchange.cryptoExchangeId));
                  context.read<TransactionBloc>().add(LoadTransactions());
                }),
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
                .where((t) =>
                    t.source != null &&
                    t.source!.type == TransactionSourceType.cryptoExchange &&
                    t.source!.identifier == _srcId)
                .toList();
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
                    _buildtransactions(context, outline, isDark, ex, filter),
                    const SizedBox(height: 32),
                  ]),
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
      child: Row(children: [
        Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
                color: isDark ? Colors.white : Colors.black87,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: outline)),
            alignment: Alignment.center,
            child: Text((ex.name ?? 'EX').substring(0, 2).toUpperCase(),
                style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.black : Colors.white))),
        const SizedBox(width: 16),
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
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
          Row(children: [
            Icon(Icons.sync, size: 11, color: AppThemes.success),
            Gaps.gapW4,
            Text(
                ex.lastSynced != null
                    ? '${l10n.lastSynced} ${DateFormat('MMM d, yyyy HH:mm').format(ex.lastSynced!)}'
                    : '',
                style: const TextStyle(
                    fontSize: 11, fontFamily: 'JetBrains Mono, monospace')),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: AppThemes.success.withValues(alpha: 0.1),
                  border: Border.all(
                      color: AppThemes.success.withValues(alpha: 0.3))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.verified_user, size: 12, color: AppThemes.success),
                SizedBox(width: 4),
                Text(l10n.active.toUpperCase(),
                    style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.8,
                        color: AppThemes.success)),
              ]),
            ),
          ]),
        ])),
      ]),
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
          subtitle: Text('All currency'),
          // todo: use FiatCurrency and right symbol
          '\u20AC${NumberFormat.currency(symbol: '\u20AC', decimalDigits: 2).format(nf.abs()).replaceAll('\u20AC', '')}',
          // color: theme.textTheme.headlineMedium!.color,
        ),
        MetricEntry(l10n.totalBitcoin, '\u20BF ${btc.toStringAsFixed(4)}',
            color: AppThemes.primary,
            subtitle: Text('Net of buys & transfers')),
        MetricEntry(
          l10n.apiKey, 'kr........51d',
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

  Widget _buildtransactions(
    BuildContext context,
    Color outline,
    bool isDark,
    List<TransactionInfoDto> transactions,
    TransactionFilter filter,
  ) {
    final sel = filter.type?.firstOrNull;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        Icon(Icons.swap_horiz, size: 16, color: AppThemes.primary),
        const SizedBox(width: 8),
        Text('Recent Transactions',
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(0xFFF1F5F9))),
        const Spacer(),
        Text('${transactions.length} of ${transactions.length}',
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: Color(0xFF94A3B8))),
      ]),
      const SizedBox(height: 4),
      Text('${transactions.length} on this exchange',
          style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
      const SizedBox(height: 12),
      // Search + filter pills
      Row(children: [
        Expanded(
            child: SizedBox(
                height: 40,
                child: TextField(
                  controller: _searchController,
                  style:
                      const TextStyle(fontSize: 13, color: Color(0xFFF1F5F9)),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search,
                        size: 18, color: Color(0xFF94A3B8)),
                    hintText: 'Search id or date\u2026',
                    hintStyle:
                        const TextStyle(fontSize: 13, color: Color(0xFF71717A)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: outline)),
                    enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(color: outline)),
                    filled: true,
                    fillColor:
                        isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
                  ),
                ))),
        const SizedBox(width: 12),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: outline)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            for (final t in [
              (null, 'All', transactions.length),
              (
                TransactionType.buy,
                'Buy',
                transactions.where((x) => x.type.isReceiveOrBuy).length
              ),
              (
                TransactionType.sell,
                'Sell',
                transactions.where((x) => x.type.isSendOrSell).length
              ),
              (
                TransactionType.sent,
                'Transfer',
                transactions
                    .where(
                        (x) => !x.type.isReceiveOrBuy && !x.type.isSendOrSell)
                    .length
              )
            ])
              Padding(
                  padding: const EdgeInsets.only(right: 2),
                  child: GestureDetector(
                    onTap: () {
                      Set<TransactionType>? nt;
                      if (t.$1 == null)
                        nt = null;
                      else if (t.$1 == TransactionType.sent)
                        nt = {TransactionType.sent, TransactionType.received};
                      else
                        nt = {t.$1!};
                      context.read<TransactionBloc>().add(FilterTransactions(
                          filter.copyWith(type: nt, clearType: nt == null)));
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color: (t.$1 == sel ||
                                  (t.$1 == null && filter.type == null))
                              ? AppThemes.primary
                              : Colors.transparent),
                      child: Text('${t.$2} ${t.$3}',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              color: (t.$1 == sel ||
                                      (t.$1 == null && filter.type == null))
                                  ? Colors.white
                                  : const Color(0xFF94A3B8))),
                    ),
                  )),
          ]),
        ),
      ]),
      const SizedBox(height: 12),
      Row(children: [
        const Spacer(),
        IconButton(
            icon: const Icon(Icons.filter_list, size: 18),
            onPressed: () => _showFilterSheet(filter),
            visualDensity: VisualDensity.compact),
        IconButton(
            icon: const Icon(Icons.swap_vert, size: 18),
            onPressed: _showSortSheet,
            visualDensity: VisualDensity.compact),
      ]),
      if (filter.type != null && filter.type!.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(
            spacing: 8,
            runSpacing: 8,
            children: filter.type!
                .map((t) => RemovableChip(
                    label: t.label,
                    onDeleted: () {
                      final ns = {...filter.type!}..remove(t);
                      context.read<TransactionBloc>().add(FilterTransactions(
                          filter.copyWith(
                              type: ns.isEmpty ? null : ns,
                              clearType: ns.isEmpty)));
                    }))
                .toList()),
      ],
      const SizedBox(height: 12),
      if (transactions.isEmpty)
        const Center(
            child: Padding(
                padding: EdgeInsets.all(32),
                child: Text('No transactions',
                    style: TextStyle(color: Color(0xFF94A3B8)))))
      else
        Container(
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: outline)),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            for (int i = 0; i < transactions.length; i++)
              _transactionRow(
                  context, transactions[i], i < transactions.length - 1),
          ]),
        ),
    ]);
  }

  Widget _transactionRow(
    BuildContext context,
    TransactionInfoDto transaction,
    bool divider,
  ) {
    final isB = transaction.type.isReceiveOrBuy;
    final isS = transaction.type.isSendOrSell;
    final c = isB
        ? AppThemes.primary
        : isS
            ? AppThemes.error
            : const Color(0xFF94A3B8);
    final ic = isB
        ? Icons.arrow_downward
        : isS
            ? Icons.arrow_upward
            : Icons.swap_horiz;
    final sign = isB
        ? '+'
        : isS
            ? '\u2212'
            : '\u00B1';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) =>
                  TransactionDetailsPage(transaction: transaction))),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          hoverColor: AppThemes.primary.withValues(alpha: 0.04),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
              border: Border(
                  bottom: divider
                      ? BorderSide(
                          color: Theme.of(context)
                              .colorScheme
                              .outline
                              .withValues(alpha: 0.4))
                      : BorderSide.none),
            ),
            child: Row(children: [
              Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: c.withValues(alpha: 0.1),
                      border: Border.all(color: c.withValues(alpha: 0.3))),
                  child: Icon(ic, size: 16, color: c)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      Text(
                          isB
                              ? 'Buy'
                              : isS
                                  ? 'Sell'
                                  : 'Transfer',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: c)),
                      const SizedBox(width: 6),
                      Text(
                          DateFormat('MMM d, yyyy HH:mm')
                              .format(transaction.timestamp),
                          style: const TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              color: Color(0xFF94A3B8))),
                    ]),
                    const SizedBox(height: 2),
                    Text('Fiat price: ${transaction.fiatAmount.toString()}',
                        style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            color: Color(0xFF94A3B8))),
                  ])),
              Text(
                  '$sign${transaction.btcAmount.abs().toStringAsFixed(6)} \u20BF',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                      color: c)),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, size: 16, color: Colors.white24),
            ]),
          ),
        ),
      ),
    );
  }

  double _netFiat(List<TransactionInfoDto> transactions) {
    double n = 0;
    for (final t in transactions) {
      if (t.type.isReceiveOrBuy)
        n += t.fiatAmount.amount.abs();
      else if (t.type.isSendOrSell) n -= t.fiatAmount.amount.abs();
    }
    return n;
  }

  double _totalBtc(List<TransactionInfoDto> transactions) {
    double b = 0;
    for (final t in transactions) {
      if (t.type.isReceiveOrBuy)
        b += t.btcAmount.abs();
      else if (t.type.isSendOrSell) b -= t.btcAmount.abs();
    }
    return b;
  }
}
