import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/sort_bottom_sheet.dart';
import 'package:hodler/features/dashboard/domain/portfolio/chart_spot_dto.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import 'package:hodler/features/transactions/domain/sort_option.dart';
import 'package:hodler/features/transactions/domain/transaction_filter.dart';
import 'package:hodler/features/transactions/domain/transaction_info_dto.dart';
import 'package:hodler/features/transactions/presentation/transaction_view.dart';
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
  TransactionFilter _currentFilter = TransactionFilter.empty;
  SortOption _sortOption = SortOption.date;
  SortOrder _sortOrder = SortOrder.descending;

  List<TransactionInfoDto> _applyFilterAndSort(List<TransactionInfoDto> transactions) {
    var filtered = transactions;
    if (!_currentFilter.isEmpty) {
      filtered = transactions.where((tx) {
        if (_currentFilter.type != null && !_currentFilter.type!.contains(tx.type)) return false;
        final fiatAmount = tx.fiatAmount.amount.abs();
        if (_currentFilter.minFiatAmount != null && fiatAmount < _currentFilter.minFiatAmount!) return false;
        if (_currentFilter.maxFiatAmount != null && fiatAmount > _currentFilter.maxFiatAmount!) return false;
        final btcAmount = tx.btcAmount.abs();
        if (_currentFilter.minBtcAmount != null && btcAmount < _currentFilter.minBtcAmount!) return false;
        if (_currentFilter.maxBtcAmount != null && btcAmount > _currentFilter.maxBtcAmount!) return false;
        if (_currentFilter.startDate != null) {
          final startOfDay = DateTime(_currentFilter.startDate!.year, _currentFilter.startDate!.month, _currentFilter.startDate!.day);
          if (tx.timestamp.isBefore(startOfDay)) return false;
        }
        if (_currentFilter.endDate != null) {
          final endOfDay = DateTime(_currentFilter.endDate!.year, _currentFilter.endDate!.month, _currentFilter.endDate!.day, 23, 59, 59);
          if (tx.timestamp.isAfter(endOfDay)) return false;
        }
        if (_currentFilter.sourceType != null && (tx.source == null || tx.source!.type != _currentFilter.sourceType)) return false;
        return true;
      }).toList();
    }
    final sorted = List<TransactionInfoDto>.of(filtered);
    switch (_sortOption) {
      case SortOption.date:
        sorted.sort((a, b) {
          final c = a.timestamp.compareTo(b.timestamp);
          return _sortOrder == SortOrder.descending ? -c : c;
        });
      case SortOption.fiatAmount:
        sorted.sort((a, b) {
          final c = a.fiatAmount.amount.abs().compareTo(b.fiatAmount.amount.abs());
          return _sortOrder == SortOrder.descending ? -c : c;
        });
      case SortOption.btcAmount:
        sorted.sort((a, b) {
          final c = a.btcAmount.abs().compareTo(b.btcAmount.abs());
          return _sortOrder == SortOrder.descending ? -c : c;
        });
      case SortOption.marketPrice:
        sorted.sort((a, b) {
          final c = a.marketPrice.amount.compareTo(b.marketPrice.amount);
          return _sortOrder == SortOrder.descending ? -c : c;
        });
    }
    return sorted;
  }

  void _showSortSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) => SortBottomSheet(
        currentSortOption: _sortOption,
        currentSortOrder: _sortOrder,
        onSortChanged: (option, order) {
          setState(() {
            _sortOption = option;
            _sortOrder = order;
          });
        },
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) => TransactionsFilterBottomSheet(
        currentFilter: _currentFilter,
        onFilterApplied: (filter) {
          setState(() => _currentFilter = filter);
        },
        onFilterReset: () {
          setState(() => _currentFilter = TransactionFilter.empty);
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

    final roiPercent = yearSpots.length >= 2
        ? ((yearSpots.last.portfolioValue.amount - yearSpots.first.portfolioValue.amount) /
                yearSpots.first.portfolioValue.amount * 100)
            .toStringAsFixed(2)
        : '0.00';
    final fiatDelta = yearSpots.length >= 2
        ? yearSpots.last.portfolioValue.amount - yearSpots.first.portfolioValue.amount
        : 0.0;
    final isPositive = fiatDelta >= 0;
    final deltaFormatted = yearSpots.isNotEmpty
        ? NumberFormat.currency(
                symbol: yearSpots.first.portfolioValue.fiatCurrency.symbol,
                decimalDigits: 2)
            .format(fiatDelta.abs())
        : '-';

    return Scaffold(
      appBar: AppBar(title: Text(l10n.yearPerformanceTitle(widget.year))),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, txState) {
          final allTxs = txState is TransactionsLoaded
              ? txState.transactions
              : txState is TransactionsFiltered
                  ? txState.transactions
                  : <TransactionInfoDto>[];
          final yearTxs = _applyFilterAndSort(allTxs);

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: context.glassCard,
                      child: Column(
                        children: [
                          Text(
                            l10n.yearPerformanceTitle(widget.year),
                            style: theme.textTheme.titleMedium,
                          ),
                          Gaps.gap12,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                isPositive ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                                size: 20,
                                color: isPositive ? AppThemes.success : AppThemes.error,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '${isPositive ? '+' : ''}$roiPercent% ($deltaFormatted)',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: isPositive ? AppThemes.success : AppThemes.error,
                                ),
                              ),
                            ],
                          ),
                          if (yearSpots.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              height: 180,
                              child: _buildYearChart(context, yearSpots),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text(l10n.transactions, style: theme.textTheme.titleMedium),
                    const Spacer(),
                    IconButton(icon: Icon(Icons.filter_list, size: 20), onPressed: () => _showFilterSheet(context)),
                    IconButton(icon: Icon(Icons.swap_vert, size: 20), onPressed: () => _showSortSheet(context)),
                  ],
                ),
                const SizedBox(height: 12),
                if (yearTxs.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.04),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(l10n.noTransactions,
                          style: theme.textTheme.bodyMedium),
                    ),
                  )
                else
                  ...yearTxs.map((tx) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: TransactionView(tx),
                      )),
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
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
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: (yearSpots.length / 12).ceilToDouble().clamp(1, double.infinity),
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= yearSpots.length) return const SizedBox.shrink();
                final date = yearSpots[i].date;
                return Text(
                  DateFormat('MMM').format(date),
                  style: TextStyle(fontSize: 9, color: Theme.of(context).colorScheme.onSurfaceVariant),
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
                    dashArray: const [4, 2]),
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
}
