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
  final _selectedPeriod = ValueNotifier<String>('1Y');
  static const _periodLabels = <String, int>{'1M': 4, '3M': 3, '6M': 6, '1Y': 12};

  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(LoadYearTransactions(widget.year));
  }

  @override
  void dispose() {
    _selectedPeriod.dispose();
    super.dispose();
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
          context.read<TransactionBloc>().add(FilterTransactions(TransactionFilter.empty));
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
        ? yearSpots.last.portfolioValue.amount - yearSpots.first.portfolioValue.amount
        : 0.0;
    final isPositive = delta >= 0;
    final percent = yearSpots.length >= 2
        ? (delta / yearSpots.first.portfolioValue.amount * 100).toStringAsFixed(2)
        : '0.00';
    final symbol = yearSpots.isNotEmpty
        ? yearSpots.first.portfolioValue.fiatCurrency.symbol
        : '\u20AC';
    final deltaFormatted = yearSpots.isNotEmpty
        ? NumberFormat.currency(symbol: symbol, decimalDigits: 2).format(delta.abs())
        : '-';

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.pop(context)),
        title: Text('Fiscal year \u00B7 ${widget.year}',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 1.44, color: theme.colorScheme.onSurfaceVariant)),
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

  Widget _buildHero(AppLocalizations l10n, ThemeData theme, bool isPositive, String percent, String deltaFormatted) {
    final color = isPositive ? AppThemes.success : AppThemes.error;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.calendar_today, size: 12, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text('January \u2013 December ${widget.year}',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 1.44, color: theme.colorScheme.onSurfaceVariant)),
        ]),
        const SizedBox(height: 8),
        Text(l10n.yearPerformanceTitle(widget.year),
            style: const TextStyle(fontSize: 36, fontWeight: FontWeight.w600, letterSpacing: -0.5, color: Color(0xFFF1F5F9))),
        const SizedBox(height: 16),
        Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 12, runSpacing: 8, children: [
          Text('${isPositive ? '+' : ''}$percent%',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w600, letterSpacing: -1, color: color)),
          Text('(${isPositive ? '+' : '\u2212'}$deltaFormatted)',
              style: TextStyle(fontSize: 16, fontFamily: 'monospace', color: color.withValues(alpha: 0.8))),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.colorScheme.outline)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(isPositive ? Icons.trending_up : Icons.trending_down, size: 12, color: color),
              const SizedBox(width: 4),
              Text(isPositive ? 'Net gain' : 'Net loss',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, letterSpacing: 0.8, color: theme.colorScheme.onSurfaceVariant)),
            ]),
          ),
        ]),
      ]),
    );
  }

  Widget _buildChartCard(ThemeData theme, List<ChartSpotDto> yearSpots) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: context.institutionalZincCard,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LayoutBuilder(builder: (context, constraints) {
          final label = const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Portfolio value \u00B7 monthly',
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w500, letterSpacing: 1.12, color: Color(0xFF94A3B8))),
            SizedBox(height: 4),
            Text('12-month closing-price equivalent in EUR.',
                style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
          ]);
          final buttons = ValueListenableBuilder<String>(
            valueListenable: _selectedPeriod,
            builder: (context, selected, _) => Row(
              mainAxisSize: MainAxisSize.min,
              children: _periodLabels.keys.map((period) {
                final sel = selected == period;
                return Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: GestureDetector(
                    onTap: () => _selectedPeriod.value = period,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: sel ? AppThemes.primary.withValues(alpha: 0.15) : null,
                        border: Border.all(color: sel ? AppThemes.primary.withValues(alpha: 0.3) : theme.colorScheme.outline),
                      ),
                      child: Text(period, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                          color: sel ? AppThemes.primary : const Color(0xFF94A3B8))),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
          if (constraints.maxWidth >= 400) {
            return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [label, buttons]);
          }
          return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [label, const SizedBox(height: 12), buttons]);
        }),
        const SizedBox(height: 20),
        SizedBox(height: 200, child: yearSpots.isEmpty
            ? const Center(child: Text('No data', style: TextStyle(color: Color(0xFF94A3B8))))
            : _buildChart(theme, yearSpots)),
      ]),
    );
  }

  Widget _buildChart(ThemeData theme, List<ChartSpotDto> yearSpots) {
    final delta = yearSpots.length >= 2
        ? yearSpots.last.portfolioValue.amount - yearSpots.first.portfolioValue.amount
        : 0.0;
    final chartColor = delta >= 0 ? AppThemes.success : AppThemes.error;
    final spots = yearSpots.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.portfolioValue.amount)).toList();

    return ValueListenableBuilder<String>(
      valueListenable: _selectedPeriod,
      builder: (context, period, _) {
        final labelCount = _periodLabels[period] ?? 12;
        final step = (yearSpots.length / labelCount).ceil().clamp(1, yearSpots.length);

        return LineChart(LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: spots, isCurved: true, preventCurveOverShooting: true, color: chartColor, barWidth: 2,
              belowBarData: BarAreaData(show: true, gradient: LinearGradient(
                  colors: [chartColor.withValues(alpha: 0.2), chartColor.withValues(alpha: 0.0)],
                  begin: Alignment.topCenter, end: Alignment.bottomCenter)),
              dotData: const FlDotData(show: false),
            ),
          ],
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(sideTitles: SideTitles(
              showTitles: true, reservedSize: 24, interval: step.toDouble(),
              getTitlesWidget: (value, _) {
                final i = value.toInt();
                if (i < 0 || i >= yearSpots.length) return const SizedBox.shrink();
                final date = yearSpots[i].date;
                final label = period == '1M' ? DateFormat('d').format(date) : DateFormat('MMM').format(date);
                return Padding(padding: const EdgeInsets.only(top: 4),
                    child: Text(label, style: const TextStyle(fontSize: 10, fontFamily: 'monospace', color: Color(0xFF94A3B8))));
              },
            )),
          ),
          gridData: const FlGridData(show: false),
          lineTouchData: LineTouchData(touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (barSpots) => barSpots.map((spot) {
              final chartSpot = yearSpots[spot.spotIndex];
              return LineTooltipItem('${chartSpot.portfolioValue.toString()}\n', theme.textTheme.titleMedium!,
                  children: [TextSpan(text: FormattingService.formatChartDate(chartSpot.date, Localizations.localeOf(context)),
                      style: theme.textTheme.bodyMedium)]);
            }).toList(),
            getTooltipColor: (_) => theme.colorScheme.surface,
          )),
        ));
      },
    );
  }

  Widget _buildBreakdown(ThemeData theme, List<ChartSpotDto> yearSpots, String symbol, double delta) {
    final l10n = AppLocalizations.of(context)!;
    final lastValue = yearSpots.isNotEmpty ? yearSpots.last.portfolioValue : null;
    final totalPL = '${delta >= 0 ? '+' : '\u2212'}${NumberFormat.currency(symbol: symbol, decimalDigits: 2).format(delta.abs())}';
    final currentValue = lastValue?.toString() ?? '$symbol\u2014';
    final netInvested = lastValue != null
        ? NumberFormat.currency(symbol: symbol, decimalDigits: 2).format(lastValue.amount - delta)
        : '$symbol\u2014';
    final isPositive = delta >= 0;

    return MetricsGrid(columnsForWidth: (_) => 3, metrics: [
      MetricEntry(l10n.netInvested, netInvested, color: theme.colorScheme.onSurface),
      MetricEntry(l10n.totalValue, currentValue, color: theme.colorScheme.onSurface),
      MetricEntry(l10n.totalPL, totalPL, color: isPositive ? AppThemes.success : AppThemes.error),
    ]);
  }

  Widget _buildTransactions(AppLocalizations l10n, ThemeData theme) {
    return BlocBuilder<TransactionBloc, TransactionState>(
      buildWhen: (p, c) => c is TransactionsLoaded || c is TransactionsFiltered,
      builder: (context, state) {
        final allTransactions = state is TransactionsLoaded
            ? state.transactions
            : state is TransactionsFiltered ? state.transactions : <TransactionInfoDto>[];
        final filter = state is TransactionsLoaded
            ? state.filter
            : state is TransactionsFiltered ? state.filter : TransactionFilter.empty;
        final yearTransactions = allTransactions.where((t) => t.timestamp.year == widget.year).toList();
        final sel = filter.type?.firstOrNull;

        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Transactions in ${widget.year}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFF1F5F9))),
              const SizedBox(height: 4),
              Text('All buys, sells, and transfers booked to this fiscal year.',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
            ])),
            Row(children: [
              IconButton(icon: const Icon(Icons.filter_list, size: 18), onPressed: _showFilterSheet, visualDensity: VisualDensity.compact),
              IconButton(icon: const Icon(Icons.swap_vert, size: 18), onPressed: _showSortSheet, visualDensity: VisualDensity.compact),
            ]),
          ]),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), border: Border.all(color: theme.colorScheme.outline)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (final e in [(null, 'All'), (TransactionType.buy, 'Buy'), (TransactionType.sell, 'Sell'), (TransactionType.sent, 'Transfer')])
                Padding(padding: const EdgeInsets.only(right: 4), child: GestureDetector(
                  onTap: () {
                    Set<TransactionType>? nt;
                    if (e.$1 == null) nt = null;
                    else if (e.$1 == TransactionType.sent) nt = {TransactionType.sent, TransactionType.received};
                    else nt = {e.$1!};
                    context.read<TransactionBloc>().add(FilterTransactions(filter.copyWith(type: nt, clearType: nt == null)));
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(borderRadius: BorderRadius.circular(8),
                        color: (e.$1 == sel || (e.$1 == null && filter.type == null)) ? AppThemes.primary : Colors.transparent),
                    child: Text(e.$2, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.8,
                        color: (e.$1 == sel || (e.$1 == null && filter.type == null)) ? Colors.white : const Color(0xFF94A3B8))),
                  ),
                )),
            ]),
          ),
          const SizedBox(height: 16),
          if (yearTransactions.isEmpty)
            Center(child: Padding(padding: const EdgeInsets.all(32),
                child: Text(l10n.noTransactions, style: const TextStyle(color: Color(0xFF94A3B8)))))
          else
            Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: theme.colorScheme.outline)),
              clipBehavior: Clip.antiAlias,
              child: Column(children: [
                for (int i = 0; i < yearTransactions.length; i++) _transactionRow(context, yearTransactions[i], i < yearTransactions.length - 1),
              ]),
            ),
        ]);
      },
    );
  }

  Widget _transactionRow(BuildContext context, TransactionInfoDto tx, bool divider) {
    final isBuy = tx.type.isReceiveOrBuy;
    final isSell = tx.type.isSendOrSell;
    final color = isBuy ? AppThemes.primary : isSell ? AppThemes.error : const Color(0xFF94A3B8);
    final icon = isBuy ? Icons.arrow_downward : isSell ? Icons.arrow_upward : Icons.swap_horiz;
    final sign = isBuy ? '+' : isSell ? '\u2212' : '\u00B1';
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => TransactionDetailsPage(transaction: tx))),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          hoverColor: AppThemes.primary.withValues(alpha: 0.04),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
              border: Border(bottom: divider ? BorderSide(color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.4)) : BorderSide.none),
            ),
            child: Row(children: [
              Container(width: 40, height: 40,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: color.withValues(alpha: 0.1), border: Border.all(color: color.withValues(alpha: 0.3))),
                  child: Icon(icon, size: 16, color: color)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text(isBuy ? 'Buy' : isSell ? 'Sell' : 'Transfer', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: color)),
                  const SizedBox(width: 6),
                  Text(DateFormat('MMM d, yyyy HH:mm').format(tx.timestamp),
                      style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: Color(0xFF94A3B8))),
                ]),
                const SizedBox(height: 2),
                Text('Fiat price: ${tx.fiatAmount.toString()}',
                    style: const TextStyle(fontSize: 11, fontFamily: 'monospace', color: Color(0xFF94A3B8))),
              ])),
              Text('$sign${tx.btcAmount.abs().toStringAsFixed(6)} \u20BF',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, fontFamily: 'monospace', color: color)),
              const SizedBox(width: 8),
              Icon(Icons.chevron_right, size: 16, color: Colors.white24),
            ]),
          ),
        ),
      ),
    );
  }
}
