import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/features/settings/application/settings_bloc.dart';
import 'package:hodler/features/settings/application/settings_state.dart';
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
    final onSurface = Theme.of(context).colorScheme.onSurface;

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        // A holding period of 0 means there is no exemption window, so the
        // tax-free amount is not meaningful and is hidden.
        final showTaxFree = settingsState is! SettingsLoaded ||
            settingsState.taxExemptionHoldingPeriod > 0;

        return MetricsGrid(metrics: [
          MetricEntry(
            l10n.totalBitcoin,
            totalBtc,
            icon: Icons.currency_bitcoin,
            color: AppThemes.primary,
          ),
          MetricEntry(
            l10n.totalPL,
            totalPL,
            icon: summary.fiatReturnOnInvestmentPercentage >= 0
                ? Icons.trending_up_rounded
                : Icons.trending_down_rounded,
            color: AppThemes.success,
          ),
          MetricEntry(
            l10n.btcPrice,
            currentPrice,
            icon: Icons.monetization_on,
            color: onSurface,
          ),
          MetricEntry(
            l10n.avgBtcPrice,
            avgPrice,
            icon: Icons.show_chart,
            color: onSurface,
          ),
          MetricEntry(
            l10n.netInvested,
            netInvested,
            icon: Icons.account_balance_wallet_rounded,
            color: onSurface,
          ),
          if (showTaxFree)
            MetricEntry(
              l10n.taxFreeGain,
              taxFree,
              icon: Icons.verified,
              color: AppThemes.success,
            ),
        ]);
      },
    );
  }
}
