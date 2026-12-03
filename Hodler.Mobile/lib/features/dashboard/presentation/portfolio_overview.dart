import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/features/dashboard/presentation/metric_card.dart';
import 'package:hodler/features/settings/application/settings_bloc.dart';
import 'package:hodler/features/settings/application/settings_state.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/loading_indicator.dart';

class PortfolioOverview extends StatefulWidget {
  final PortfolioSummaryDto? summaryData;

  const PortfolioOverview({super.key, required this.summaryData});

  @override
  State<PortfolioOverview> createState() => _PortfolioValueViewState();
}

class _PortfolioValueViewState extends State<PortfolioOverview> {
  final notificationService = getIt<NotificationService>();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: _buildPortfolioOverviewSection(context, widget.summaryData),
    );
  }

  Widget _buildPortfolioOverviewSection(
    BuildContext context,
    PortfolioSummaryDto? summary,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (summary == null) {
      return const PortfolioOverviewPlaceholder();
    }
    var isRoiNegative = summary.fiatReturnOnInvestmentPercentage < 0;
    var totalBtc = NumberFormat.currency(symbol: '₿', decimalDigits: 5)
        .format(summary.totalBitcoin);
    var totalPL = summary.fiatReturnOnInvestment.toString();
    var taxFreeFiat = summary.taxFreeFiatAmount.toString();
    var netInvestment = summary.fiatNetInvested.toString();
    var currentBtcPrice = summary.currentBitcoinPrice.toString();
    var avgBtcPrice = summary.averageBitcoinPrice.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 4, bottom: 12),
          child: Text(
            l10n.portfolioOverview,
            style: context.theme.textTheme.titleMedium?.copyWith(fontSize: 17),
          ),
        ),
        BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, settingsState) {
            // A holding period of 0 means there is no exemption window, so the
            // tax-free amount is not meaningful and is hidden.
            final showTaxFree = settingsState is! SettingsLoaded ||
                settingsState.taxExemptionHoldingPeriod >= 0;

            return GridView(
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.65,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                MetricCard(
                  title: 'Total Bitcoin',
                  value: totalBtc,
                  icon: Icons.currency_bitcoin,
                  color: Colors.orange,
                ),
                MetricCard(
                  title: 'Total P/L',
                  value: totalPL,
                  icon: isRoiNegative
                      ? Icons.trending_down_rounded
                      : Icons.trending_up_rounded,
                  color: isRoiNegative
                      ? context.theme.colorScheme.error
                      : AppThemes.primary,
                ),
                MetricCard(
                  title: 'Avg BTC Price',
                  value: avgBtcPrice,
                  icon: Icons.monetization_on,
                  color: Colors.teal,
                ),
                MetricCard(
                  title: 'Net Investment',
                  value: netInvestment,
                  icon: Icons.account_balance_wallet_rounded,
                  color: AppThemes.primary,
                ),
                MetricCard(
                  title: 'Current BTC Price',
                  value: currentBtcPrice,
                  icon: Icons.currency_bitcoin_rounded,
                  color: Colors.purple,
                ),
                if (showTaxFree)
                  // The tax-free amount is always a positive figure, so it is
                  // a neutral metric, not a gain/loss signal.
                  MetricCard(
                    title: l10n.taxFreeAmount,
                    value: taxFreeFiat,
                    icon: Icons.attach_money_rounded,
                    color: context.theme.colorScheme.onSurface,
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class PortfolioOverviewPlaceholder extends StatelessWidget {
  const PortfolioOverviewPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const LoadingIndicator();
  }
}