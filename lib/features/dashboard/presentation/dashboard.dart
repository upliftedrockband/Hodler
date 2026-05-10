import 'dart:math';
import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/dashboard/domain/portfolio/chart_spot_dto.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/features/dashboard/presentation/exchange/connected_exchanges.dart';
import 'package:hodler/features/dashboard/presentation/exchange/exchange_connection_wizard.dart';
import 'package:hodler/features/dashboard/presentation/wallets/connected_wallets.dart';
import 'package:hodler/features/dashboard/presentation/wallets/wallet_connection_form.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/utils/global_constants.dart';
import '../../settings/presentation/settings.dart';
import '../../transactions/application/transaction_bloc.dart';
import '../../transactions/domain/sort_option.dart';
import '../../transactions/domain/transaction_filter.dart';
import '../../transactions/domain/transaction_info_dto.dart';
import '../../transactions/presentation/filter_bottom_sheet.dart';
import '../../transactions/presentation/sort_bottom_sheet.dart';
import '../../transactions/presentation/transaction_view.dart';
import '../../transactions/presentation/transactions.dart';
import '../application/exchange/exchange_bloc.dart';
import '../application/exchange/exchange_event.dart';
import '../application/exchange/exchange_state.dart';
import '../application/portfolio/portfolio_bloc.dart';
import '../application/portfolio/portfolio_event.dart';
import '../application/portfolio/portfolio_state.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with TickerProviderStateMixin {
  PortfolioSummaryDto? _portfolioSummary;
  PortfolioChartLoaded? _portfolioChartData;
  final notificationService = getIt<NotificationService>();
  bool _isWalletsEmpty = true;
  bool _isExchangesEmpty = true;
  late AnimationController _fabController;
  late AnimationController _flashController;
  bool _hubConnected = false;
  bool? _valueWentUp = null;
  double? _previousPortfolioValue;

  List<ChartSpotDto> _spotsData = [];
  Duration selectedTimeInterval = _timeIntervals['1W']!;

  static const Map<String, Duration> _timeIntervals = {
    '1W': Duration(days: 7),
    '1M': Duration(days: 30),
    '6M': Duration(days: 180),
    '1Y': Duration(days: 365),
    '2Y': Duration(days: 730),
    'Max': Duration(days: 99999),
  };

  String get _periodLabel {
    final key = _timeIntervals.keys
        .firstWhere((k) => _timeIntervals[k] == selectedTimeInterval);
    return key;
  }

  double get portfolioValueDelta => _spotsData.length < 2
      ? 0.0
      : _spotsData.last.portfolioValue.amount -
          _spotsData.first.portfolioValue.amount;

  double get roiPercentage => _spotsData.length < 2
      ? 0.0
      : portfolioValueDelta / _spotsData.first.portfolioValue.amount * 100;

  @override
  void initState() {
    super.initState();
    _fabController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    context.read<PortfolioBloc>()
      ..add(const LoadPortfolioChart())
      ..add(const LoadPortfolioSummary())
      ..add(const LoadConnectedWallets());
    context.read<ExchangeBloc>().add(const LoadExchanges());
  }

  @override
  void dispose() {
    _fabController.dispose();
    _flashController.dispose();
    super.dispose();
  }

  void _onPortfolioStateChanged(BuildContext context, PortfolioState state) {
    if (state is PortfolioChartLoaded) {
      setState(() => _portfolioChartData = state);
    }
    if (state is PortfolioSummaryLoaded) {
      final newValue = state.portfolioSummary.portfolioValue.amount;
      final previousValue = _previousPortfolioValue;
      _previousPortfolioValue = newValue;

      if (previousValue != null && previousValue != newValue) {
        _valueWentUp = newValue >= previousValue;
        _flashController.forward(from: 0);
      }

      setState(() {
        _portfolioSummary = state.portfolioSummary;
        if (_portfolioChartData != null) {
          _portfolioChartData = PortfolioChartLoaded(
            spots: _portfolioChartData!.spots,
            portfolioValueInFiat: state.portfolioSummary.portfolioValue,
            fiatReturnOnInvestmentPercentage:
                state.portfolioSummary.fiatReturnOnInvestmentPercentage,
          );
        }
        if (!_hubConnected && _portfolioSummary?.portfolioId != null) {
          _hubConnected = true;
          context.read<PortfolioBloc>().add(
            ConnectToPortfolioSummaryHub(
              portfolioId: _portfolioSummary!.portfolioId!,
            ),
          );
        }
      });
    } else if (state is WalletsLoaded) {
      setState(() => _isWalletsEmpty = state.wallets.isEmpty);
    } else if (state is PortfolioError) {
      notificationService.error(context, state.message);
    } else {
      notificationService.hideCurrentSnackBar(context);
      setState(() {});
    }
  }

  void _onExchangeStateChanged(BuildContext context, ExchangeState state) {
    if (state is ExchangesLoaded) {
      setState(() => _isExchangesEmpty = state.exchanges.isEmpty);
    } else if (state is ExchangeError) {
      notificationService.error(context, state.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PortfolioBloc, PortfolioState>(
      listener: _onPortfolioStateChanged,
      child: BlocListener<ExchangeBloc, ExchangeState>(
        listener: _onExchangeStateChanged,
        child: _buildPage(),
      ),
    );
  }

  Widget _buildPage() {
    final l10n = AppLocalizations.of(context)!;
    final bothEmpty = _isWalletsEmpty && _isExchangesEmpty;

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Hodler'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsPage()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          context.read<PortfolioBloc>()
            ..add(const LoadPortfolioChart())
            ..add(const LoadPortfolioSummary())
            ..add(const LoadConnectedWallets());
          context.read<ExchangeBloc>().add(const LoadExchanges());
        },
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_portfolioChartData != null)
                  _buildPortfolioHeader(_portfolioChartData!)
                else
                  Column(
                    children: [
                      const SizedBox(height: 8),
                      ShimmerLoading(height: 200, borderRadius: 16),
                    ],
                  ),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 600;
                    final metricsWidget = _portfolioSummary != null
                        ? _buildSimplifiedMetrics(_portfolioSummary!)
                        : Column(
                            children: [
                              const SizedBox(height: 8),
                              ShimmerLoading(height: 180, borderRadius: 16),
                            ],
                          );
                    final chartWidget = _buildAnnualBarChart();
                    final buttonWidget = _buildGlassButton(
                      label: l10n.transactions,
                      icon: Icons.receipt_long,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const TransactionsPage()),
                      ),
                    );

                    if (isWide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: metricsWidget),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              children: [
                                chartWidget,
                                const SizedBox(height: 20),
                                buttonWidget,
                              ],
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        metricsWidget,
                        const SizedBox(height: 20),
                        chartWidget,
                        const SizedBox(height: 20),
                        buttonWidget,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 20),
                if (bothEmpty)
                  _buildEmptyState(l10n)
                else ...[
                  const ConnectedWallets(),
                  const SizedBox(height: 16),
                  const ConnectedExchanges(),
                ],
                const SizedBox(height: 100),
              ],
            ),
          ),
          ),
        ),
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _fabController,
        builder: (context, child) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizeTransition(
                sizeFactor: _fabController,
                axisAlignment: 1.0,
                child: _fabAction(
                  icon: Icons.account_balance,
                  label: AppLocalizations.of(context)!.exchange,
                  onTap: () { _fabController.reverse(); _onConnectExchange(); },
                ),
              ),
              const SizedBox(height: 10),
              SizeTransition(
                sizeFactor: _fabController,
                axisAlignment: 1.0,
                child: _fabAction(
                  icon: Icons.wallet,
                  label: AppLocalizations.of(context)!.wallet,
                  onTap: () { _fabController.reverse(); _onConnectWallet(); },
                ),
              ),
              const SizedBox(height: 12),
              FloatingActionButton(
                onPressed: () {
                  if (_fabController.isCompleted) {
                    _fabController.reverse();
                  } else {
                    _fabController.forward();
                  }
                },
                child: Transform.rotate(
                  angle: _fabController.value * 0.75,
                  child: const Icon(Icons.add_rounded),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // ─── FAB ACTION WIDGET ──────────────────────────────────────────────

  Widget _fabAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: context.brightness == Brightness.dark
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.04),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: context.brightness == Brightness.dark
                  ? Colors.white.withValues(alpha: 0.12)
                  : Colors.black.withValues(alpha: 0.08),
            ),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 18, color: AppThemes.primary),
            const SizedBox(width: 8),
            Text(label, style: context.theme.textTheme.titleSmall),
          ]),
        ),
      ),
    );
  }

  // ─── PORTFOLIO HEADER ──────────────────────────────────────────────

  Widget _buildPortfolioHeader(PortfolioChartLoaded data) {
    final l10n = AppLocalizations.of(context)!;

    _recalculateSpots(data);
    final isNegative = roiPercentage < 0;
    final roiValue = NumberFormat.decimalPercentPattern(decimalDigits: 2)
        .format(roiPercentage / 100);
    final portfolioValue = data.portfolioValueInFiat.amount > 99999999
        ? data.portfolioValueInFiat.toString()
        : NumberFormat.currency(
            symbol: data.portfolioValueInFiat.fiatCurrency.symbol,
            decimalDigits: 2,
          ).format(data.portfolioValueInFiat.amount);

    final fiatDelta = NumberFormat.currency(
      symbol: data.portfolioValueInFiat.fiatCurrency.symbol,
      decimalDigits: 2,
    ).format(portfolioValueDelta.abs());

    final today = DateTime.now();
    final yesterdayMidnight = DateTime(today.year, today.month, today.day);
    final yesterdaySpots = data.spots
        .where((s) => s.date.isBefore(today))
        .toList();
    yesterdaySpots.sort((a, b) => a.date.compareTo(b.date));
    final yesterdayClose = yesterdaySpots.isNotEmpty
        ? yesterdaySpots.last.portfolioValue.amount
        : (_spotsData.isNotEmpty ? _spotsData.first.portfolioValue.amount : 0);
    final todayDeltaAmount = data.portfolioValueInFiat.amount - yesterdayClose;
    final todayDeltaFormatted = NumberFormat.currency(
      symbol: data.portfolioValueInFiat.fiatCurrency.symbol,
      decimalDigits: 2,
    ).format(todayDeltaAmount.abs());
    final todayIsPositive = todayDeltaAmount >= 0;

    final flashColor = _valueWentUp == null
        ? context.theme.colorScheme.onSurface
        : (_valueWentUp as bool ? AppThemes.success : AppThemes.error);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.glassCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Portfolio Value',
                  style: context.theme.textTheme.titleSmall),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: _flashController,
            builder: (context, child) {
              final tint = Color.lerp(flashColor, context.theme.colorScheme.onSurface,
                  Curves.easeOut.transform(_flashController.value))!;
              return Text(portfolioValue,
                  style: context.theme.textTheme.displayLarge
                      ?.copyWith(fontSize: 36, letterSpacing: -1, color: tint));
            },
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.today}: ${todayIsPositive ? '+' : ''}$todayDeltaFormatted',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: todayIsPositive ? AppThemes.success : AppThemes.error,
            ),
          ),
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: _flashController,
            builder: (context, child) {
              final roiTint = Color.lerp(flashColor,
                  (isNegative ? AppThemes.error : AppThemes.success),
                  Curves.easeOut.transform(_flashController.value))!;
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: roiTint.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      isNegative
                          ? Icons.trending_down_rounded
                          : Icons.trending_up_rounded,
                      size: 14,
                      color: roiTint,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$roiValue ($fiatDelta)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: roiTint,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          SizedBox(height: 160, child: _buildPortfolioValueChart(data)),
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _buildPeriodSelector(data),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector(PortfolioChartLoaded state) {
    return Center(
      child: Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: context.theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: _timeIntervals.keys.map((key) {
          final selected = selectedTimeInterval == _timeIntervals[key];
          return GestureDetector(
            onTap: () => setState(() {
              selectedTimeInterval = _timeIntervals[key]!;
              _recalculateSpots(state);
            }),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: selected ? AppThemes.primary : Colors.transparent,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                key,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: selected
                      ? Colors.white
                      : context.theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    ));
  }

  void _recalculateSpots(PortfolioChartLoaded state) {
    final now = DateTime.now();
    if (selectedTimeInterval == _timeIntervals['1D']) {
      final todayMidnight = DateTime(now.year, now.month, now.day);
      final yesterdaySpots =
          state.spots.where((x) => x.date.isBefore(todayMidnight)).toList();
      yesterdaySpots.sort((a, b) => a.date.compareTo(b.date));
      if (yesterdaySpots.isNotEmpty) {
        _spotsData = [yesterdaySpots.last];
      } else {
        _spotsData = [];
      }
      _spotsData.add(ChartSpotDto(
        date: now,
        portfolioValue: state.portfolioValueInFiat,
      ));
    } else {
      final start = selectedTimeInterval == _timeIntervals['Max']
          ? GlobalConstants.bitcoinWhitePaperPublicationDate
          : now.subtract(selectedTimeInterval);
      _spotsData = state.spots.where((x) => x.date.isAfter(start)).toList();
      _spotsData.sort((a, b) => a.date.compareTo(b.date));
      if (_spotsData.isNotEmpty) {
        _spotsData.add(ChartSpotDto(
          date: now,
          portfolioValue: state.portfolioValueInFiat,
        ));
      }
    }
  }

  Widget _buildPortfolioValueChart(PortfolioChartLoaded state) {
    final spots = _spotsData.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.portfolioValue.amount);
    }).toList();

    final chartColor =
        portfolioValueDelta >= 0 ? AppThemes.success : AppThemes.error;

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
        titlesData: const FlTitlesData(show: false),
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
                final s = _spotsData[spot.spotIndex];
                return LineTooltipItem(
                  '${s.portfolioValue.toString()}\n',
                  context.theme.textTheme.titleMedium!,
                  children: [
                    TextSpan(
                      text: FormattingService.formatChartDate(
                          s.date, Localizations.localeOf(context)),
                      style: context.theme.textTheme.bodyMedium,
                    ),
                  ],
                );
              }).toList();
            },
            getTooltipColor: (_) => context.theme.colorScheme.surface,
          ),
        ),
      ),
    );
  }

  // ─── METRICS ───────────────────────────────────────────────────────

  Widget _buildSimplifiedMetrics(PortfolioSummaryDto summary) {
    final totalBtc = NumberFormat.currency(symbol: '\u{20BF}', decimalDigits: 4)
        .format(summary.totalBitcoin);
    final totalPL = summary.fiatReturnOnInvestment.toString();
    final currentPrice = summary.currentBitcoinPrice.toString();
    final avgPrice = summary.averageBitcoinPrice.toString();
    final netInvested = summary.fiatNetInvested.toString();
    final taxFree = summary.taxFreeFiatReturnOnInvestment.toString();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.glassCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Portfolio Metrics',
              style: context.theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          _MetricRow(label: 'Total Bitcoin', value: totalBtc, icon: Icons.currency_bitcoin, color: AppThemes.primary),
          const SizedBox(height: 12),
          _MetricRow(label: 'Total P/L', value: totalPL, icon: Icons.trending_up_rounded, color: AppThemes.success),
          const SizedBox(height: 12),
          _MetricRow(label: 'BTC Price', value: currentPrice, icon: Icons.monetization_on, color: Colors.teal),
          const SizedBox(height: 12),
          _MetricRow(label: 'Avg BTC Price', value: avgPrice, icon: Icons.show_chart, color: AppThemes.primaryLight),
          const SizedBox(height: 12),
          _MetricRow(label: 'Net Invested', value: netInvested, icon: Icons.account_balance_wallet_rounded, color: Colors.blue),
          const SizedBox(height: 12),
          _MetricRow(label: 'Tax-Free Gain', value: taxFree, icon: Icons.verified, color: AppThemes.success),
        ],
      ),
    );
  }

  // ─── YEARLY BAR CHART ──────────────────────────────────────────────

  Widget _buildAnnualBarChart() {
    final l10n = AppLocalizations.of(context)!;
    final data = _portfolioChartData;
    if (data == null || data.spots.isEmpty) return const SizedBox.shrink();

    final yearlyData = <_YearData>[];
    final sorted = List<ChartSpotDto>.from(data.spots)..sort((a, b) => a.date.compareTo(b.date));

    int? prevYear;
    double? yearStartValue;
    int? currentYear;

    for (int i = 0; i < sorted.length; i++) {
      final spot = sorted[i];
      final year = spot.date.year;

      if (currentYear != year) {
        if (prevYear != null && yearStartValue != null) {
          final endVal = sorted[i - 1].portfolioValue.amount;
          final fiatDelta = endVal - yearStartValue;
          final pct = yearStartValue > 0 ? (fiatDelta / yearStartValue * 100) : 0.0;
          yearlyData.add(_YearData(prevYear, pct, fiatDelta));
        }
        prevYear = currentYear;
        currentYear = year;
        yearStartValue = spot.portfolioValue.amount;
      }
    }
    if (currentYear != null && yearStartValue != null) {
      final endVal = sorted.last.portfolioValue.amount;
      final fiatDelta = endVal - yearStartValue;
      final pct = yearStartValue > 0 ? (fiatDelta / yearStartValue * 100) : 0.0;
      yearlyData.add(_YearData(currentYear, pct, fiatDelta));
    }

    if (yearlyData.isEmpty) return const SizedBox.shrink();

    if (yearlyData.length > 5) {
      yearlyData.removeRange(0, yearlyData.length - 5);
    }

    final maxAbs = yearlyData.fold<double>(
        0, (m, y) => y.fiatDelta.abs() > m ? y.fiatDelta.abs() : m);
    if (maxAbs == 0) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.glassCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(l10n.yearlyPerformance,
                  style: context.theme.textTheme.titleMedium),
              const Spacer(),
              Tooltip(
                message: l10n.netGainsLossesPerYear,
                child: Icon(Icons.info_outline,
                    size: 16,
                    color: context.theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.only(bottom: 8),
            child: SizedBox(
              height: 170,
              child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.center,
                groupsSpace: 2,
                maxY: maxAbs * 1.35,
                minY: -maxAbs * 0.5,
                barTouchData: BarTouchData(
                  touchCallback: (event, response) {
                    if (response?.spot != null && event is FlTapUpEvent) {
                      final i = response!.spot!.touchedBarGroupIndex;
                      if (i >= 0 && i < yearlyData.length) {
                        _showYearDetail(yearlyData[i].year);
                      }
                    }
                  },
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) =>
                        context.theme.colorScheme.surface,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final y = yearlyData[groupIndex];
                      return BarTooltipItem(
                        '${y.year}\n${y.tooltipLabel}',
                        context.theme.textTheme.titleSmall?.copyWith(fontSize: 13) ?? const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 24,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= yearlyData.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text('${yearlyData[i].year}',
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                        );
                      },
                    ),
                  ),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(yearlyData.length, (i) {
                  final y = yearlyData[i];
                  return BarChartGroupData(
                    x: i,
                    barRods: [
                      BarChartRodData(
                        toY: y.fiatDelta,
                        color: y.pctChange >= 0
                            ? AppThemes.success
                            : AppThemes.error,
                        width: 40,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(3)),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: 0,
                          color: Colors.transparent,
                        ),
                      ),
                    ],
                  );
                }),
              ),
            ),
          ),
          ),
        ],
      ),
    );
  }

  void _showYearDetail(int year) {
    // Ensure transactions are loaded
    context.read<TransactionBloc>().add(LoadTransactions());
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => _YearDetailPage(
          year: year,
          spots: _portfolioChartData?.spots ?? [],
        ),
      ),
    );
  }

  // ─── GLASS BUTTON ──────────────────────────────────────────────────

  Widget _buildGlassButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppThemes.primary.withValues(alpha: 0.2),
              AppThemes.primary.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(14),
          border:
              Border.all(color: AppThemes.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: AppThemes.primary, size: 20),
            const SizedBox(width: 8),
            Text(label,
                style: const TextStyle(
                  color: AppThemes.primary,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                )),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(AppLocalizations l10n) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Image.asset('assets/images/empty_wallet.png',
                width: 100, height: 100),
            const SizedBox(height: 16),
            Text(l10n.connectWalletOrExchange,
                style: context.theme.textTheme.titleMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(l10n.connectExchangeToSync,
                style: context.theme.textTheme.bodyMedium,
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  void _onConnectWallet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (ctx) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ConnectWalletForm(
          onSubmit: (address, name, emoji, color) {
            final avatarColor = FormattingService.colorToHex(color);
            context
                .read<PortfolioBloc>()
                .add(ConnectWallet(address, name, emoji, avatarColor));
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  void _onConnectExchange() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (_) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ExchangeConnectionWizard(
          onConnect: (exchangeType, apiKey, secret) {
            context.read<ExchangeBloc>().add(ConnectExchange(
                  cryptoExchangeId: exchangeType,
                  apiKey: apiKey,
                  secret: secret,
                ));
          },
        ),
      ),
    );
  }
}

// ─── METRIC ROW ──────────────────────────────────────────────────────

class _MetricRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricRow({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(value,
              style: Theme.of(context)
                  .textTheme
                  .titleSmall
                  ?.copyWith(fontSize: 13),
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.end),
        ),
      ],
    );
  }
}

class _YearData {
  final int year;
  final double pctChange;
  final double fiatDelta;
  _YearData(this.year, this.pctChange, this.fiatDelta);

  String get tooltipLabel {
    final sign = pctChange >= 0 ? '+' : '';
    final fiatFormatted = NumberFormat.compactCurrency(symbol: '\$').format(fiatDelta.abs());
    final pctFormatted = '${sign}${pctChange.toStringAsFixed(1)}%';
    return '$pctFormatted (${pctChange >= 0 ? '+' : '-'}$fiatFormatted)';
  }
}

class _YearDetailPage extends StatefulWidget {
  final int year;
  final List<ChartSpotDto> spots;

  const _YearDetailPage({required this.year, required this.spots});

  @override
  State<_YearDetailPage> createState() => _YearDetailPageState();
}

class _YearDetailPageState extends State<_YearDetailPage> {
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
      builder: (context) => FilterBottomSheet(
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
              : <TransactionInfoDto>[];
          final yearTxs = _applyFilterAndSort(
            allTxs.where((tx) => tx.timestamp.year == widget.year).toList(),
          );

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
                          Text('${widget.year} Performance',
                              style: theme.textTheme.titleMedium,),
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
                  style: const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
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
