import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:intl/intl.dart';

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

class PortfolioMetricsCard extends StatelessWidget {
  final PortfolioSummaryDto summary;

  const PortfolioMetricsCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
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
}
