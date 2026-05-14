import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/models/transaction_source_dto.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/theme.dart';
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
  final _ns = getIt<NotificationService>();
  final _sc = TextEditingController();

  String get _srcId => widget.exchange.cryptoExchangeId.index.toString();

  @override
  void initState() {
    super.initState();
    _sc.addListener(_onSearch);
    context.read<TransactionBloc>().add(LoadTransactions());
  }

  @override
  void dispose() {
    _sc.removeListener(_onSearch);
    _sc.dispose();
    super.dispose();
  }

  void _onSearch() {
    final s = context.read<TransactionBloc>().state;
    final f = s is TransactionsLoaded
        ? s.filter
        : s is TransactionsFiltered
            ? s.filter
            : TransactionFilter.empty;
    context.read<TransactionBloc>().add(FilterTransactions(
        f.copyWith(searchQuery: _sc.text.isEmpty ? null : _sc.text)));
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
              context
                  .read<TransactionBloc>()
                  .add(FilterTransactions(TransactionFilter.empty));
            }));
  }

  void _showSortSheet() {
    final s = context.read<TransactionBloc>().state;
    final so = s is TransactionsLoaded
        ? s.sortOption
        : s is TransactionsFiltered
            ? s.sortOption
            : SortOption.date;
    final sord = s is TransactionsLoaded
        ? s.sortOrder
        : s is TransactionsFiltered
            ? s.sortOrder
            : SortOrder.descending;
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: Colors.black54,
        builder: (_) => SortBottomSheet(
            currentSortOption: so,
            currentSortOrder: sord,
            onSortChanged: (o, d) {
              context.read<TransactionBloc>().add(SortTransactions(o, d));
            }));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return BlocListener<TransactionBloc, TransactionState>(
      listener: (c, s) {
        if (s is TransactionAdded) _ns.success(c, l10n.transactionAdded);
        if (s is TransactionUpdated) _ns.success(c, l10n.transactionUpdated);
        if (s is TransactionDeleted) _ns.success(c, l10n.transactionDeleted);
      },
      child: Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        appBar: AppBar(
          leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context)),
          title: Text(
              'Exchange \u00B7 ${widget.exchange.cryptoExchangeId.name}',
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
          builder: (context, s) {
            final txs = s is TransactionsLoaded
                ? s.transactions
                : s is TransactionsFiltered
                    ? s.transactions
                    : <TransactionInfoDto>[];
            final f = s is TransactionsLoaded
                ? s.filter
                : s is TransactionsFiltered
                    ? s.filter
                    : TransactionFilter.empty;
            final ex = txs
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
                    _buildTxs(context, outline, isDark, ex, f),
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
          Row(
            children: [
              Icon(
                size: 11,
                Icons.sync,
                color: AppThemes.success,
              ),
              Gaps.gapW4,
              Text(
                  ex.lastSynced != null
                      ? '${l10n.lastSynced} ${DateFormat('MMM d, yyyy HH:mm').format(ex.lastSynced!)}'
                      : '',
                  style: const TextStyle(
                    fontSize: 11,
                    fontFamily: 'JetBrains Mono, monospace',
                  )),
            ],
          ),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: AppThemes.success.withValues(alpha: 0.1),
              border:
                  Border.all(color: AppThemes.success.withValues(alpha: 0.3))),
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
    );
  }

  Widget _buildMetrics(bool isDark, Color outline, double nf, double btc) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final items = [
      (
        l10n.netFiatSpent.toUpperCase(),
        '\u20AC${NumberFormat.currency(symbol: '\u20AC', decimalDigits: 2).format(nf.abs()).replaceAll('\u20AC', '')}',
        Text('All currency'),
        theme.textTheme.headlineMedium?.color
      ),
      (
        l10n.totalBitcoin.toUpperCase(),
        '\u20BF ${btc.toStringAsFixed(4)}',
        Text('Net of buys & transfers'),
        AppThemes.primary
      ),
      (
        l10n.apiKey.toUpperCase(),
        'kr........51d', // todo: placeholder till it's implemented in api
        Row(
          children: [
            Icon(Icons.verified_user_outlined),
            Text('AES-256 encrypted'),
          ],
        ),
        theme.textTheme.headlineMedium?.color,
      ),
    ];
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: outline)),
      clipBehavior: Clip.antiAlias,
      child: Row(children: [
        for (int c = 0; c < 3; c++)
          Expanded(
              child: Container(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
            decoration: BoxDecoration(
                color: isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
                border: Border(
                    right:
                        c < 2 ? BorderSide(color: outline) : BorderSide.none)),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(items[c].$1,
                  style: const TextStyle(
                      // fontSize: 10,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 1.12,
                      fontFamily: '"Inter", sans-serif'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Gaps.gap12,
              Text(items[c].$2,
                  style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.5,
                      color: items[c].$4),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Gaps.gap12,
              items[c].$3,
            ]),
          )),
      ]),
    );
  }

  Widget _buildTxs(BuildContext context, Color outline, bool isDark,
      List<TransactionInfoDto> ex, TransactionFilter f) {
    final sel = f.type?.firstOrNull;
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
        Text('${ex.length} of ${ex.length}',
            style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.8,
                color: Color(0xFF94A3B8))),
      ]),
      const SizedBox(height: 4),
      Text('${ex.length} on this exchange',
          style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
      const SizedBox(height: 12),
      // Search + filter pills
      Row(children: [
        Expanded(
            child: SizedBox(
                height: 40,
                child: TextField(
                  controller: _sc,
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
              (null, 'All', ex.length),
              (
                TransactionType.buy,
                'Buy',
                ex.where((x) => x.type.isReceiveOrBuy).length
              ),
              (
                TransactionType.sell,
                'Sell',
                ex.where((x) => x.type.isSendOrSell).length
              ),
              (
                TransactionType.sent,
                'Transfer',
                ex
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
                          f.copyWith(type: nt, clearType: nt == null)));
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 7),
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          color:
                              (t.$1 == sel || (t.$1 == null && f.type == null))
                                  ? AppThemes.primary
                                  : Colors.transparent),
                      child: Text('${t.$2} ${t.$3}',
                          style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.8,
                              color: (t.$1 == sel ||
                                      (t.$1 == null && f.type == null))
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
            onPressed: () => _showFilterSheet(f),
            visualDensity: VisualDensity.compact),
        IconButton(
            icon: const Icon(Icons.swap_vert, size: 18),
            onPressed: _showSortSheet,
            visualDensity: VisualDensity.compact),
      ]),
      if (f.type != null && f.type!.isNotEmpty) ...[
        const SizedBox(height: 8),
        Wrap(
            spacing: 8,
            runSpacing: 8,
            children: f.type!
                .map((t) => RemovableChip(
                    label: t.label,
                    onDeleted: () {
                      final ns = {...f.type!}..remove(t);
                      context.read<TransactionBloc>().add(FilterTransactions(
                          f.copyWith(
                              type: ns.isEmpty ? null : ns,
                              clearType: ns.isEmpty)));
                    }))
                .toList()),
      ],
      const SizedBox(height: 12),
      if (ex.isEmpty)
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
            for (int i = 0; i < ex.length; i++)
              _txRow(context, ex[i], i < ex.length - 1),
          ]),
        ),
    ]);
  }

  Widget _txRow(BuildContext context, TransactionInfoDto t, bool divider) {
    final isB = t.type.isReceiveOrBuy;
    final isS = t.type.isSendOrSell;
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
              builder: (_) => TransactionDetailsPage(transaction: t))),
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
                      Text(DateFormat('MMM d, yyyy HH:mm').format(t.timestamp),
                          style: const TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              color: Color(0xFF94A3B8))),
                    ]),
                    const SizedBox(height: 2),
                    Text('Fiat price: ${t.fiatAmount.toString()}',
                        style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            color: Color(0xFF94A3B8))),
                  ])),
              Text('$sign${t.btcAmount.abs().toStringAsFixed(6)} \u20BF',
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

  double _netFiat(List<TransactionInfoDto> txs) {
    double n = 0;
    for (final t in txs) {
      if (t.type.isReceiveOrBuy)
        n += t.fiatAmount.amount.abs();
      else if (t.type.isSendOrSell) n -= t.fiatAmount.amount.abs();
    }
    return n;
  }

  double _totalBtc(List<TransactionInfoDto> txs) {
    double b = 0;
    for (final t in txs) {
      if (t.type.isReceiveOrBuy)
        b += t.btcAmount.abs();
      else if (t.type.isSendOrSell) b -= t.btcAmount.abs();
    }
    return b;
  }
}
