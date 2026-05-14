import 'package:flutter/material.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class PortfolioMetricsCard extends StatelessWidget {
  final PortfolioSummaryDto summary;

  const PortfolioMetricsCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final totalBtc = NumberFormat.currency(symbol: '\u{20BF}', decimalDigits: 4)
        .format(summary.totalBitcoin);
    final totalPL = summary.fiatReturnOnInvestment.toString();
    final currentPrice = summary.currentBitcoinPrice.toString();
    final avgPrice = summary.averageBitcoinPrice.toString();
    final netInvested = summary.fiatNetInvested.toString();
    final taxFree = summary.taxFreeFiatReturnOnInvestment.toString();
    final isTotalPLPositive = summary.fiatReturnOnInvestmentPercentage >= 0;

    final onSurface = Theme.of(context).colorScheme.onSurface;

    final metrics = [
      _Metric(
        l10n.totalBitcoin,
        totalBtc,
        Icons.currency_bitcoin,
        AppThemes.primary,
      ),
      _Metric(
        l10n.totalPL,
        totalPL,
        isTotalPLPositive
            ? Icons.trending_up_rounded
            : Icons.trending_down_rounded,
        isTotalPLPositive ? AppThemes.success : AppThemes.error,
      ),
      _Metric(l10n.btcPrice, currentPrice, Icons.monetization_on, onSurface),
      _Metric(l10n.avgBtcPrice, avgPrice, Icons.show_chart, onSurface),
      _Metric(l10n.netInvested, netInvested,
          Icons.account_balance_wallet_rounded, onSurface),
      _Metric(l10n.taxFreeGain, taxFree, Icons.verified, AppThemes.success),
    ];

    final outline = Theme.of(context).colorScheme.outline;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cols = constraints.maxWidth < MediaQueryService.breakpointCompact
            ? 2
            : constraints.maxWidth < MediaQueryService.breakpointMedium
                ? 3
                : 6;
        final rows = (metrics.length / cols).ceil();

        return Container(
          decoration: context.institutionalZincCard,
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int r = 0; r < rows; r++)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int c = 0; c < cols; c++)
                      Expanded(
                        child: _MetricTile(
                          metric: metrics[r * cols + c],
                          showRightBorder: c < cols - 1,
                          showBottomBorder: r < rows - 1,
                          outlineColor: outline,
                        ),
                      ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  final _Metric metric;
  final bool showRightBorder;
  final bool showBottomBorder;
  final Color outlineColor;

  const _MetricTile({
    required this.metric,
    required this.showRightBorder,
    required this.showBottomBorder,
    required this.outlineColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        hoverColor:
            Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.04),
        splashColor:
            Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08),
        highlightColor:
            Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.04),
        onTap: null,
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
            border: Border(
              right: showRightBorder
                  ? BorderSide(color: outlineColor)
                  : BorderSide.none,
              bottom: showBottomBorder
                  ? BorderSide(color: outlineColor)
                  : BorderSide.none,
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      metric.label.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        letterSpacing: 1.12,
                        color: Color(0xFF94A3B8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    metric.icon,
                    size: 14,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.4),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                metric.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.5,
                  color: metric.color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Metric {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _Metric(this.label, this.value, this.icon, this.color);
}
