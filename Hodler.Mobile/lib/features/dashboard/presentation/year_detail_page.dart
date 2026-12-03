import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/application/privacy_cubit.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_app_bar.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/dashboard/domain/portfolio/chart_spot_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/yearly_performance_dto.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/domain/sort_option.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/presentation/widgets/transactions_section.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class YearDetailPage extends StatefulWidget {
  final int year;
  final List<ChartSpotDto> spots;
  final YearlyPerformanceDto? performance;

  const YearDetailPage({
    super.key,
    required this.year,
    required this.spots,
    this.performance,
  });

  @override
  State<YearDetailPage> createState() => _YearDetailPageState();
}

class _YearDetailPageState extends State<YearDetailPage> {
  List<TransactionInfoDto> _allYearTransactions = [];

  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(LoadYearTransactions(widget.year));
  }

  @override
  Widget build(BuildContext context) {
    // Reads the app-wide flag, so the page follows a toggle flipped on the
    // dashboard or from its own app bar.
    return PrivacyBuilder(
      builder: (context, valuesHidden) => _buildPage(valuesHidden),
    );
  }

  Widget _buildPage(bool valuesHidden) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final yearSpots =
        widget.spots.where((s) => s.date.year == widget.year).toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    // Every performance figure below is calculated by the backend; this page only
    // formats it.
    final performance = widget.performance;
    final delta = performance?.fiatDelta ?? 0.0;
    final isPositive = performance != null
        ? performance.fiatDelta >= 0
        : delta >= 0;
    final percent = (performance?.percentageChange ?? 0).toStringAsFixed(2);
    final symbol =
        performance?.yearEndValue.fiatCurrency.symbol ??
        (yearSpots.isNotEmpty
            ? yearSpots.first.portfolioValue.fiatCurrency.symbol
            : '\u20AC');
    final deltaFormatted = performance != null
        ? NumberFormat.currency(
            symbol: symbol,
            decimalDigits: 2,
          ).format(performance.fiatDelta.abs())
        : yearSpots.isNotEmpty
        ? NumberFormat.currency(
            symbol: symbol,
            decimalDigits: 2,
          ).format(delta.abs())
        : '-';

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      appBar: HodlerAppBar(
        title: '${l10n.fiscalYear} \u00B7 ${widget.year}',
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
                      _buildHero(
                        l10n,
                        theme,
                        isPositive,
                        percent,
                        deltaFormatted,
                        valuesHidden,
                      ),
                      const SizedBox(height: 16),
                      _buildChartCard(
                        theme,
                        yearSpots,
                        performance,
                        valuesHidden,
                      ),
                      const SizedBox(height: 16),
                      _buildBreakdown(
                        theme,
                        yearSpots,
                        symbol,
                        performance,
                        valuesHidden,
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
                _buildTransactions(valuesHidden),
                const SliverToBoxAdapter(child: SizedBox(height: 32)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(
    AppLocalizations l10n,
    ThemeData theme,
    bool isPositive,
    String percent,
    String deltaFormatted,
    bool valuesHidden,
  ) {
    final color = isPositive
        ? AppThemes.positiveOn(theme.brightness)
        : AppThemes.negativeOn(theme.brightness);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.calendar_today,
                size: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                '${l10n.january} - ${l10n.december} ${widget.year}'
                    .toUpperCase(),
                style: theme.textTheme.bodyMedium?.copyWith(letterSpacing: 2.5),
              ),
            ],
          ),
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
              PrivacyText(
                '${isPositive ? '+' : ''}$percent%',
                hidden: valuesHidden,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -1,
                  color: color,
                ),
                hiddenStyle: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 2,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              PrivacyText(
                '(${isPositive ? '+' : '\u2212'}$deltaFormatted)',
                hidden: valuesHidden,
                style: TextStyle(
                  fontSize: 16,
                  fontFamily: 'monospace',
                  color: color.withValues(alpha: 0.8),
                ),
                hiddenStyle: TextStyle(
                  fontSize: 16,
                  fontFamily: 'monospace',
                  letterSpacing: 2,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              // The gain/loss chip names the direction of the year, which is as
              // sensitive as the figure, so it is dropped while hidden.
              if (!valuesHidden)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: theme.colorScheme.outline),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPositive ? Icons.trending_up : Icons.trending_down,
                        size: 12,
                        color: color,
                      ),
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
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChartCard(
    ThemeData theme,
    List<ChartSpotDto> yearSpots,
    YearlyPerformanceDto? performance,
    bool valuesHidden,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final currency = yearSpots.isNotEmpty
        ? yearSpots.first.portfolioValue.fiatCurrency.shortName
        : performance?.yearEndValue.fiatCurrency.shortName ?? '';

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: context.institutionalZincCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final label = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${l10n.portfolioValue} \u00B7 ${l10n.monthly}'
                        .toUpperCase(),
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
                ],
              );

              return label;
            },
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: valuesHidden
                ? const PrivacyPlaceholder(height: 200)
                : yearSpots.isEmpty
                ? Center(child: Text(l10n.noData))
                : _buildYearChart(context, yearSpots, performance),
          ),
        ],
      ),
    );
  }

  Widget _buildYearChart(
    BuildContext context,
    List<ChartSpotDto> yearSpots,
    YearlyPerformanceDto? performance,
  ) {
    final theme = Theme.of(context);
    final isGain = performance == null || performance.fiatDelta >= 0;
    final chartColor = isGain
        ? AppThemes.positiveColor(context)
        : AppThemes.negativeColor(context);

    final spots = yearSpots.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.portfolioValue.amount);
    }).toList();

    return Semantics(
      label: '${AppLocalizations.of(context)!.yearly} ${widget.year}',
      child: ExcludeSemantics(
        child: LineChart(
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
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 22,
                  interval: 1,
                  getTitlesWidget: (value, meta) {
                    final i = value.toInt();
                    if (i < 0 || i >= yearSpots.length) {
                      return const SizedBox.shrink();
                    }
                    if (i > 0) {
                      final prevMonth = DateTime(
                        yearSpots[i - 1].date.year,
                        yearSpots[i - 1].date.month,
                      );
                      final currMonth = DateTime(
                        yearSpots[i].date.year,
                        yearSpots[i].date.month,
                      );
                      if (prevMonth == currMonth) {
                        return const SizedBox.shrink();
                      }
                    }
                    final date = yearSpots[i].date;
                    return Text(
                      DateFormat('MMM').format(date),
                      style: const TextStyle(
                        fontSize: 9,
                        color: Color(0xFF64748B),
                      ),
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
                      color: chartColor,
                      strokeWidth: 1,
                      dashArray: const [4, 2],
                    ),
                    FlDotData(
                      show: true,
                      getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                        radius: 4,
                        color: chartColor,
                        strokeWidth: 0,
                      ),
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
                            s.date,
                            Localizations.localeOf(context),
                          ),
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
        ),
      ),
    );
  }

  Widget _buildBreakdown(
    ThemeData theme,
    List<ChartSpotDto> yearSpots,
    String symbol,
    YearlyPerformanceDto? performance,
    bool valuesHidden,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final delta = performance?.fiatDelta ?? 0.0;
    final isPositive = performance != null
        ? performance.fiatDelta >= 0
        : delta >= 0;
    final totalPL =
        '${isPositive ? '+' : '\u2212'}${NumberFormat.currency(symbol: symbol, decimalDigits: 2).format(delta.abs())}';
    final currentValue = performance != null
        ? performance.yearEndValue.toString()
        : yearSpots.isNotEmpty
        ? yearSpots.last.portfolioValue.toString()
        : '$symbol\u2014';
    final netInvested = performance != null
        ? performance.fiatNetInvested.toString()
        : yearSpots.isNotEmpty
        ? NumberFormat.currency(
            symbol: symbol,
            decimalDigits: 2,
          ).format(yearSpots.last.portfolioValue.amount - delta)
        : '$symbol\u2014';
    final hidden = valuesHidden;
    final muted = theme.colorScheme.onSurfaceVariant;
    String value(String raw) => hidden ? privacyMask : raw;

    return MetricsGrid(
      columnsForWidth: (_) => MediaQueryService.isCompact(context) ? 1 : 3,
      metrics: [
        MetricEntry(
          l10n.netInvested,
          value(netInvested),
          description: l10n.netInvestedTooltip,
          color: hidden ? muted : theme.colorScheme.onSurface,
        ),
        MetricEntry(
          l10n.totalValue,
          value(currentValue),
          description: l10n.portfolioValueTooltip,
          color: hidden ? muted : theme.colorScheme.onSurface,
        ),
        MetricEntry(
          l10n.totalPL,
          value(totalPL),
          description: l10n.totalPlTooltip,
          color: hidden
              ? muted
              : isPositive
              ? AppThemes.success
              : AppThemes.error,
        ),
      ],
    );
  }

  Widget _buildTransactions(bool valuesHidden) {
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
        if (filter.isEmpty) {
          _allYearTransactions = yearTransactions;
        }

        return TransactionsSectionSliver(
          transactions: yearTransactions,
          allTransactions: _allYearTransactions.isEmpty
              ? yearTransactions
              : _allYearTransactions,
          filter: filter,
          valuesHidden: valuesHidden,
          pageHorizontalInset: 48,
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
          onSortChanged: (option, order) => context.read<TransactionBloc>().add(
            SortTransactions(option, order),
          ),
        );
      },
    );
  }
}
