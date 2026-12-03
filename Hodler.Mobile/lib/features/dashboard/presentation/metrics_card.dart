import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/metrics_grid.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/features/settings/application/settings_bloc.dart';
import 'package:hodler/features/settings/application/settings_state.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class PortfolioMetricsCard extends StatelessWidget {
  final PortfolioSummaryDto summary;
  final bool valuesHidden;

  const PortfolioMetricsCard({
    super.key,
    required this.summary,
    this.valuesHidden = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final totalBtc = NumberFormat.currency(
      symbol: '\u{20BF}',
      decimalDigits: 4,
    ).format(summary.totalBitcoin);
    final totalPL = summary.fiatReturnOnInvestment.toString();
    final totalPLPercent = NumberFormat.decimalPercentPattern(
      decimalDigits: 2,
    ).format(summary.fiatReturnOnInvestmentPercentage / 100);
    final currentPrice = summary.currentBitcoinPrice.toString();
    final avgPrice = summary.averageBitcoinPrice.toString();
    final netInvested = summary.fiatNetInvested.toString();
    final taxFree = summary.taxFreeFiatAmount.toString();
    final taxFreePercent = NumberFormat.decimalPercentPattern(
      decimalDigits: 2,
    ).format(summary.taxFreeFiatAmountPercentage / 100);
    final cs = Theme.of(context).colorScheme;
    final onSurface = cs.onSurface;
    final muted = cs.onSurfaceVariant;

    final totalPlIsLoss =
        summary.fiatReturnOnInvestment.amount < 0 ||
        summary.fiatReturnOnInvestmentPercentage < 0;
    final plColor = totalPlIsLoss
        ? AppThemes.negativeColor(context)
        : AppThemes.positiveColor(context);

    String value(String raw) => valuesHidden ? privacyMask : raw;
    Color tint(Color color) => valuesHidden ? muted : color;

    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, settingsState) {
        // A holding period of 0 means there is no exemption window, so the
        // tax-free amount is not meaningful and is hidden.
        final showTaxFree =
            settingsState is! SettingsLoaded ||
            settingsState.taxExemptionHoldingPeriod >= 0;

        return MetricsGrid(
          metrics: [
            MetricEntry(
              l10n.totalBitcoin,
              value(totalBtc),
              description: l10n.totalBitcoinTooltip,
              icon: Icons.currency_bitcoin,
              color: tint(AppThemes.primary),
            ),
            MetricEntry(
              l10n.totalPL,
              value(totalPL),
              description: l10n.totalPlTooltip,
              // The percentage is dropped with the trend glyph while hidden:
              // it would leak the direction of the return.
              valueSuffix: valuesHidden ? null : totalPLPercent,
              icon: valuesHidden
                  ? null
                  : totalPlIsLoss
                  ? Icons.trending_down_rounded
                  : Icons.trending_up_rounded,
              color: tint(plColor),
            ),
            // The market price of bitcoin is public information, so privacy
            // mode leaves it readable; the user's own average cost stays
            // masked because it reveals their entry.
            MetricEntry(
              l10n.btcPrice,
              currentPrice,
              description: l10n.btcPriceTooltip,
              icon: Icons.monetization_on,
              color: onSurface,
            ),
            MetricEntry(
              l10n.avgBtcPrice,
              value(avgPrice),
              description: l10n.avgBtcPriceTooltip,
              icon: Icons.show_chart,
              color: tint(onSurface),
            ),
            MetricEntry(
              l10n.netInvested,
              value(netInvested),
              description: l10n.netInvestedTooltip,
              icon: Icons.account_balance_wallet_rounded,
              color: tint(onSurface),
            ),
            if (showTaxFree)
              MetricEntry(
                l10n.taxFreeAmount,
                value(taxFree),
                description: l10n.taxFreeAmountTooltip,
                valueSuffix: valuesHidden ? null : taxFreePercent,
                icon: Icons.verified,
                // The tax-free amount is always a positive figure, so it is
                // not a gain/loss signal. Keep it neutral instead of tinting
                // it green or red like the P/L metric.
                color: tint(onSurface),
              ),
          ],
        );
      },
    );
  }
}
