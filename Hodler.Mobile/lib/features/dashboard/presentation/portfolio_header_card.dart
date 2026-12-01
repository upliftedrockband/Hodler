import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/application/network_bloc.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/chart_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/utils/global_constants.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/dashboard/application/portfolio/portfolio_state.dart';
import 'package:hodler/features/dashboard/domain/portfolio/chart_spot_dto.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class PortfolioHeaderCard extends StatefulWidget {
  final PortfolioChartLoaded data;
  final void Function(Duration selectedInterval)? onPeriodChanged;
  final bool valuesHidden;

  const PortfolioHeaderCard({
    super.key,
    required this.data,
    this.onPeriodChanged,
    this.valuesHidden = false,
  });

  @override
  State<PortfolioHeaderCard> createState() => _PortfolioHeaderCardState();
}

class _PortfolioHeaderCardState extends State<PortfolioHeaderCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _flashController;
  bool? _valueWentUp;
  double? _previousPortfolioValue;

  List<ChartSpotDto> _spotsData = [];
  Duration selectedTimeInterval = _timeIntervals['1W']!;

  static const Map<String, Duration> _timeIntervals = {
    '1W': Duration(days: 7),
    '1M': Duration(days: 30),
    '3M': Duration(days: 90),
    '6M': Duration(days: 180),
    '1Y': Duration(days: 365),
    '2Y': Duration(days: 730),
    'Max': Duration(days: 99999),
  };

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
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _detectValueChange();
    _recalculateSpots();
  }

  @override
  void didUpdateWidget(covariant PortfolioHeaderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _detectValueChange();
    _recalculateSpots();
  }

  void _detectValueChange() {
    final newValue = widget.data.portfolioValueInFiat.amount;
    final previousValue = _previousPortfolioValue;
    _previousPortfolioValue = newValue;

    if (previousValue != null && previousValue != newValue) {
      _valueWentUp = newValue >= previousValue;
      _flashController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _flashController.dispose();
    super.dispose();
  }

  void _recalculateSpots() {
    final now = DateTime.now();
    final data = widget.data;
    final start = selectedTimeInterval == _timeIntervals['Max']
        ? GlobalConstants.bitcoinWhitePaperPublicationDate
        : now.subtract(selectedTimeInterval);
    _spotsData = data.spots.where((x) => x.date.isAfter(start)).toList();
    _spotsData.sort((a, b) => a.date.compareTo(b.date));
    if (_spotsData.isNotEmpty) {
      _spotsData.add(
        ChartSpotDto(date: now, portfolioValue: data.portfolioValueInFiat),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final data = widget.data;
    final hidden = widget.valuesHidden;
    final cs = context.theme.colorScheme;

    final isNegative = roiPercentage < 0;
    final roiValue = NumberFormat.decimalPercentPattern(
      decimalDigits: 2,
    ).format(roiPercentage / 100);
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

    final flashColor = hidden || _valueWentUp == null
        ? context.theme.colorScheme.onSurface
        : (_valueWentUp as bool
              ? AppThemes.positiveColor(context)
              : AppThemes.negativeColor(context));

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: context.glassCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                l10n.portfolioValue.toUpperCase(),
                style: context.theme.textTheme.bodySmall,
              ),
              BlocBuilder<NetworkBloc, NetworkState>(
                bloc: getIt<NetworkBloc>(),
                builder: (context, s) {
                  final connected = s is NetworkConnected;
                  return Row(
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 600),
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: connected
                              ? AppThemes.positiveColor(context)
                              : AppThemes.negativeColor(context),
                          shape: BoxShape.circle,
                          boxShadow: connected
                              ? [
                                  BoxShadow(
                                    color: AppThemes.success,
                                    blurRadius: 4,
                                  ),
                                ]
                              : null,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        connected ? l10n.live : l10n.offline,
                        style: TextStyle(
                          fontSize: 12,
                          color: context.theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedBuilder(
            animation: _flashController,
            builder: (context, child) {
              final tint = Color.lerp(
                flashColor,
                context.theme.colorScheme.onSurface,
                Curves.easeOut.transform(_flashController.value),
              )!;
              final valueStyle = context.theme.textTheme.displayLarge?.copyWith(
                fontSize: 36,
                letterSpacing: -1,
                color: tint,
              );
              return PrivacyText(
                portfolioValue,
                hidden: hidden,
                style: valueStyle,
                hiddenStyle: valueStyle?.copyWith(
                  color: cs.onSurfaceVariant,
                  letterSpacing: 2,
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          PrivacyText(
            '${l10n.today}: ${todayIsPositive ? '+' : ''}$todayDeltaFormatted',
            hidden: hidden,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: todayIsPositive
                  ? AppThemes.positiveColor(context)
                  : AppThemes.negativeColor(context),
            ),
            hiddenStyle: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          if (hidden)
            // The chip keeps its shape so the card does not reflow, but drops
            // the trend glyph: the direction of the return is as sensitive as
            // the figure itself.
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: cs.onSurface.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                privacyMask,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1,
                  color: cs.onSurfaceVariant,
                ),
              ),
            )
          else
            AnimatedBuilder(
              animation: _flashController,
              builder: (context, child) {
                final roiTint = Color.lerp(
                  flashColor,
                  (isNegative
                      ? AppThemes.negativeColor(context)
                      : AppThemes.positiveColor(context)),
                  Curves.easeOut.transform(_flashController.value),
                )!;
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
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
          if (hidden)
            const PrivacyPlaceholder(height: 160)
          else
            Semantics(
              label: AppLocalizations.of(context)!.portfolioValue,
              child: ExcludeSemantics(
                child: SizedBox(
                  height: 160,
                  child: _buildPortfolioValueChart(),
                ),
              ),
            ),
          // The period selector is not sensitive, and keeping it mounted stops
          // the card (and the page below it) from jumping when values toggle.
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _buildPeriodSelector(),
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodSelector() {
    // Seven periods do not fit a phone-width card: let the pill row scroll
    // instead of overflowing, while keeping it centred when it does fit.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: Center(
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: context.theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(100),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final key in _timeIntervals.keys)
                    Semantics(
                      button: true,
                      selected: selectedTimeInterval == _timeIntervals[key],
                      label: key,
                      excludeSemantics: true,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() {
                          selectedTimeInterval = _timeIntervals[key]!;
                          _recalculateSpots();
                          widget.onPeriodChanged?.call(selectedTimeInterval);
                        }),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 40),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: selectedTimeInterval == _timeIntervals[key]
                                ? AppThemes.primary
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Text(
                            key,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: selectedTimeInterval == _timeIntervals[key]
                                  ? AppThemes.onAccent
                                  : context.theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPortfolioValueChart() {
    final spots = _spotsData.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.portfolioValue.amount);
    }).toList();

    return ChartService.buildLineChart(
      spots: spots,
      delta: portfolioValueDelta,
      context: context,
      showTouchIndicators: true,
      tooltipText: (index) {
        final spot = _spotsData[index];
        return '${spot.portfolioValue.toString()}\n${formatChartDate(spot.date)}';
      },
    );
  }

  String formatChartDate(DateTime date) {
    return DateFormat('MMM d, yyyy').format(date);
  }
}
