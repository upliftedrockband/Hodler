import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';
import 'package:hodler/core/widgets/sort_bottom_sheet.dart';
import 'package:hodler/features/dashboard/domain/portfolio/chart_spot_dto.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/domain/sort_option.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/domain/transaction_type.dart';
import 'package:hodler/features/transactions/presentation/transaction_details_page.dart';
import 'package:hodler/features/transactions/presentation/transactions_filter_bottom_sheet.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class YearDetailPage extends StatefulWidget {
  final int year;
  final List<ChartSpotDto> spots;

  const YearDetailPage({super.key, required this.year, required this.spots});

  @override
  State<YearDetailPage> createState() => _YearDetailPageState();
}

class _YearDetailPageState extends State<YearDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(LoadYearTransactions(widget.year));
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
        onSortChanged: (option, order) {
          context.read<TransactionBloc>().add(SortTransactions(option, order));
        },
      ),
    );
  }

  void _showFilterSheet() {
    final state = context.read<TransactionBloc>().state;
    final filter = state is TransactionsLoaded
        ? state.filter
        : state is TransactionsFiltered
            ? state.filter
            : TransactionFilter.empty;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => TransactionsFilterBottomSheet(
        currentFilter: filter,
        onFilterApplied: (flt) {
          context.read<TransactionBloc>().add(FilterTransactions(flt));
        },
        onFilterReset: () {
          context
              .read<TransactionBloc>()
              .add(FilterTransactions(TransactionFilter.empty));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final yearSpots = widget.spots
        .where((s) => s.date.year == widget.year)
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final delta = yearSpots.length >= 2
        ? yearSpots.last.portfolioValue.amount -
            yearSpots.first.portfolioValue.amount
        : 0.0;
    final isPositive = delta >= 0;
    final percent = yearSpots.length >= 2
        ? (delta / yearSpots.first.portfolioValue.amount * 100)
            .toStringAsFixed(2)
        : '0.00';
    final symbol = yearSpots.isNotEmpty
        ? yearSpots.first.portfolioValue.fiatCurrency.symbol
        : '\u20AC';
    final deltaFormatted = yearSpots.isNotEmpty
        ? NumberFormat.currency(symbol: symbol, decimalDigits: 2)
            .format(delta.abs())
        : '-';

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context)),
        title: Text('${l10n.fiscalYear} \u00B7 ${widget.year}'.toUpperCase(),
            style: theme.textTheme.titleMedium?.copyWith(
              // fontSize: 10,
              fontWeight: FontWeight.w500,
              letterSpacing: 2.5,
              color: theme.colorScheme.onSurfaceVariant,
            )),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _buildHero(l10n, theme, isPositive, percent, deltaFormatted),
          const SizedBox(height: 16),
          _buildChartCard(theme, yearSpots),
          const SizedBox(height: 16),
          _buildBreakdown(theme, yearSpots, symbol, delta),
          const SizedBox(height: 32),
          _buildTransactions(l10n, theme),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _buildHero(
    AppLocalizations l10n,
    ThemeData theme,
    bool isPositive,
    String percent,
    String deltaFormatted,
  ) {
    final color = isPositive ? AppThemes.success : AppThemes.error;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(
            Icons.calendar_today,
            size: 12,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Text(
            '${l10n.january} - ${l10n.december} ${widget.year}'.toUpperCase(),
            style: theme.textTheme.bodyMedium?.copyWith(
              letterSpacing: 2.5,
            ),
          ),
        ]),
        const SizedBox(height: 8),
        Text(
          l10n.yearPerformanceTitle(widget.year),
          style: theme.textTheme.displayMedium,

          // style: const TextStyle(
          //   fontSize: 36,
          //   fontWeight: FontWeight.w600,
          //   letterSpacing: -0.5,
          // ),
        ),
        const SizedBox(height: 16),
        Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text('${isPositive ? '+' : ''}$percent%',
                  style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -1,
                      color: color)),
              Text('(${isPositive ? '+' : '\u2212'}$deltaFormatted)',
                  style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'monospace',
                      color: color.withValues(alpha: 0.8))),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.colorScheme.outline)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(isPositive ? Icons.trending_up : Icons.trending_down,
                      size: 12, color: color),
                  const SizedBox(width: 4),
                  Text(
                    isPositive ? 'Net gain' : 'Net loss',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ]),
              ),
            ]),
      ]),
    );
  }

  Widget _buildChartCard(ThemeData theme, List<ChartSpotDto> yearSpots) {
    final l10n = AppLocalizations.of(context)!;
    final currency = yearSpots.first.portfolioValue.fiatCurrency.shortName;

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: context.institutionalZincCard,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LayoutBuilder(builder: (context, constraints) {
          final label =
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              '${l10n.portfolioValue} \u00B7 ${l10n.monthly}'.toUpperCase(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.12,
              ),
            ),
            SizedBox(height: 4),
            Text(
              '${l10n.chartMonthlySubtitle}$currency.',
              style: theme.textTheme.bodyLarge,
            ),
          ]);

          return label;
        }),
        const SizedBox(height: 20),
        SizedBox(
          height: 200,
          child: yearSpots.isEmpty
              ? Center(
                  child: Text(l10n.noData),
                )
              : _buildYearChart(
                  context,
                  yearSpots,
                ),
        ),
      ]),
    );
  }

  Widget _buildYearChart(BuildContext context, List<ChartSpotDto> yearSpots) {
    final theme = Theme.of(context);
    final delta = yearSpots.length < 2
        ? 0.0
        : yearSpots.last.portfolioValue.amount -
            yearSpots.first.portfolioValue.amount;
    final chartColor = delta >= 0 ? AppThemes.success : AppThemes.error;

    final spots = yearSpots.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.portfolioValue.amount);
    }).toList();

    return LineChart(
      LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            preventCurveOverShooting: true,
            color: chartColor,
            barWidth: 2.5,
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                colors: [
                  chartColor.withValues(alpha: 0.2),
                  chartColor.withValues(alpha: 0.0),
                ],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            dotData: const FlDotData(show: false),
          ),
        ],
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= yearSpots.length)
                  return const SizedBox.shrink();
                if (i > 0) {
                  final prevMonth = DateTime(
                      yearSpots[i - 1].date.year,
                      yearSpots[i - 1].date.month);
                  final currMonth = DateTime(
                      yearSpots[i].date.year, yearSpots[i].date.month);
                  if (prevMonth == currMonth)
                    return const SizedBox.shrink();
                }
                final date = yearSpots[i].date;
                return Text(
                  DateFormat('MMM').format(date),
                  style:
                      const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                );
              },
            ),
          ),
        ),
        gridData: const FlGridData(show: false),
        lineTouchData: LineTouchData(
          touchSpotThreshold: 5,
          getTouchedSpotIndicator: (_, spotIndexes) {
            return spotIndexes.map((i) {
              return TouchedSpotIndicatorData(
                FlLine(
                    color: chartColor, strokeWidth: 1, dashArray: const [4, 2]),
                FlDotData(
                  show: true,
                  getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                      radius: 4, color: chartColor, strokeWidth: 0),
                ),
              );
            }).toList();
          },
          touchTooltipData: LineTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (barSpots) {
              return barSpots.map((spot) {
                final s = yearSpots[spot.spotIndex];
                return LineTooltipItem(
                  '${s.portfolioValue.toString()}\n',
                  theme.textTheme.titleMedium!,
                  children: [
                    TextSpan(
                      text: FormattingService.formatChartDate(
                          s.date, Localizations.localeOf(context)),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                );
              }).toList();
            },
            getTooltipColor: (_) => theme.colorScheme.surface,
          ),
        ),
      ),
    );
  }

  Widget _buildBreakdown(ThemeData theme, List<ChartSpotDto> yearSpots,
      String symbol, double delta) {
    final l10n = AppLocalizations.of(context)!;
    final lastValue =
        yearSpots.isNotEmpty ? yearSpots.last.portfolioValue : null;
    final totalPL =
        '${delta >= 0 ? '+' : '\u2212'}${NumberFormat.currency(symbol: symbol, decimalDigits: 2).format(delta.abs())}';
    final currentValue = lastValue?.toString() ?? '$symbol\u2014';
    final netInvested = lastValue != null
        ? NumberFormat.currency(symbol: symbol, decimalDigits: 2)
            .format(lastValue.amount - delta)
        : '$symbol\u2014';
    final isPositive = delta >= 0;

    return MetricsGrid(columnsForWidth: (_) => 3, metrics: [
      MetricEntry(l10n.netInvested, netInvested,
          color: theme.colorScheme.onSurface),
      MetricEntry(l10n.totalValue, currentValue,
          color: theme.colorScheme.onSurface),
      MetricEntry(l10n.totalPL, totalPL,
          color: isPositive ? AppThemes.success : AppThemes.error),
    ]);
  }

  Widget _buildTransactions(AppLocalizations l10n, ThemeData theme) {
    return BlocBuilder<TransactionBloc, TransactionState>(
      buildWhen: (p, c) => c is TransactionsLoaded || c is TransactionsFiltered,
      builder: (context, state) {
        final allTransactions = state is TransactionsLoaded
            ? state.transactions
            : state is TransactionsFiltered
                ? state.transactions
                : <TransactionInfoDto>[];
        final filter = state is TransactionsLoaded
            ? state.filter
            : state is TransactionsFiltered
                ? state.filter
                : TransactionFilter.empty;
        final yearTransactions = allTransactions
            .where((t) => t.timestamp.year == widget.year)
            .toList();
        final sel = filter.type?.firstOrNull;

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('Transactions in ${widget.year}',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFF1F5F9))),
                  const SizedBox(height: 4),
                  Text(
                      'All buys, sells, and transfers booked to this fiscal year.',
                      style: const TextStyle(
                          fontSize: 12, color: Color(0xFF94A3B8))),
                ])),
            Row(children: [
              IconButton(
                  icon: const Icon(Icons.filter_list, size: 18),
                  onPressed: _showFilterSheet,
                  visualDensity: VisualDensity.compact),
              IconButton(
                  icon: const Icon(Icons.swap_vert, size: 18),
                  onPressed: _showSortSheet,
                  visualDensity: VisualDensity.compact),
            ]),
          ]),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.outline)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (final e in [
                (null, 'All'),
                (TransactionType.buy, 'Buy'),
                (TransactionType.sell, 'Sell'),
                (TransactionType.sent, 'Transfer')
              ])
                Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: GestureDetector(
                      onTap: () {
                        Set<TransactionType>? nt;
                        if (e.$1 == null)
                          nt = null;
                        else if (e.$1 == TransactionType.sent)
                          nt = {TransactionType.sent, TransactionType.received};
                        else
                          nt = {e.$1!};
                        context.read<TransactionBloc>().add(FilterTransactions(
                            filter.copyWith(type: nt, clearType: nt == null)));
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: (e.$1 == sel ||
                                    (e.$1 == null && filter.type == null))
                                ? AppThemes.primary
                                : Colors.transparent),
                        child: Text(e.$2,
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.8,
                                color: (e.$1 == sel ||
                                        (e.$1 == null && filter.type == null))
                                    ? Colors.white
                                    : const Color(0xFF94A3B8))),
                      ),
                    )),
            ]),
          ),
          const SizedBox(height: 16),
          if (yearTransactions.isEmpty)
            Center(
                child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(l10n.noTransactions,
                        style: const TextStyle(color: Color(0xFF94A3B8)))))
          else
            Container(
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.colorScheme.outline)),
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                for (int i = 0; i < yearTransactions.length; i++)
                  _transactionRow(context, yearTransactions[i],
                      i < yearTransactions.length - 1),
              ]),
            ),
        ]);
      },
    );
  }

  Widget _transactionRow(
      BuildContext context, TransactionInfoDto tx, bool divider) {
    final isBuy = tx.type.isReceiveOrBuy;
    final isSell = tx.type.isSendOrSell;
    final color = isBuy
        ? AppThemes.primary
        : isSell
            ? AppThemes.error
            : const Color(0xFF94A3B8);
    final icon = isBuy
        ? Icons.arrow_downward
        : isSell
            ? Icons.arrow_upward
            : Icons.swap_horiz;
    final sign = isBuy
        ? '+'
        : isSell
            ? '\u2212'
            : '\u00B1';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => TransactionDetailsPage(transaction: tx))),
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
                      color: color.withValues(alpha: 0.1),
                      border: Border.all(color: color.withValues(alpha: 0.3))),
                  child: Icon(icon, size: 16, color: color)),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Row(children: [
                      Text(
                          isBuy
                              ? 'Buy'
                              : isSell
                                  ? 'Sell'
                                  : 'Transfer',
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: color)),
                      const SizedBox(width: 6),
                      Text(DateFormat('MMM d, yyyy HH:mm').format(tx.timestamp),
                          style: const TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                              color: Color(0xFF94A3B8))),
                    ]),
                    const SizedBox(height: 2),
                    Text('Fiat price: ${tx.fiatAmount.toString()}',
                        style: const TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            color: Color(0xFF94A3B8))),
                  ])),
              Text('$sign${tx.btcAmount.abs().toStringAsFixed(6)} \u20BF',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'monospace',
                      color: color)),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, size: 16, color: Colors.white24),
            ]),
          ),
        ),
      ),
    );
  }
}
