import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:identity_demo/core/constants/ui_constants.dart';
import 'package:identity_demo/core/widgets/responsive_max_width.dart';
import 'package:identity_demo/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:identity_demo/features/dashboard/presentation/metric_card.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/dependency_injection.dart';
import '../../../core/widgets/loading_indicator.dart';
import '../../../core/widgets/section_header.dart';
import 'package:intl/intl.dart';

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
      padding: const EdgeInsets.only(bottom: UiConstants.spacingXl),
      child: Center(
        child: ResponsiveMaxWidth(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildPortfolioOverviewSection(context, widget.summaryData),
            ],
          ),
        ),
      ),
    );
  }

  String? selectedTimeInterval;

  Widget _buildPortfolioOverviewSection(
    BuildContext context,
    PortfolioSummaryDto? summary,
  ) {
    final l10n = AppLocalizations.of(context)!;
    if (summary == null) {
      return const PortfolioOverviewPlaceholder();
    }

    var theme = Theme.of(context);
    var isRoiPercentageNegative = summary.fiatReturnOnInvestmentPercentage < 0;
    var totalBtc = NumberFormat.currency(symbol: '₿', decimalDigits: 5)
        .format(summary.totalBitcoin);

    var totalPL = summary.fiatReturnOnInvestment.toString();
    var taxFreeFiat = summary.taxFreeFiatReturnOnInvestment.toString();
    var netInvestment = summary.fiatNetInvested.toString();
    var currentBtcPrice = summary.currentBitcoinPrice.toString();
    var avgBtcPrice = summary.averageBitcoinPrice.toString();

    return Container(
      decoration: const BoxDecoration(
        color: Colors.transparent,
      ),
      child: Padding(
        padding: const EdgeInsets.all(UiConstants.spacingLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SectionHeader(
              title: l10n.portfolioOverview,
              icon: Icons.bar_chart,
            ),
            Gaps.gap16,
            GridView(
              padding: EdgeInsets.zero,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: UiConstants.spacingMd,
                mainAxisSpacing: UiConstants.spacingMd,
                childAspectRatio: 1.4,
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              scrollDirection: Axis.vertical,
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
                  icon: isRoiPercentageNegative
                      ? Icons.trending_down_rounded
                      : Icons.trending_up_rounded,
                  color: isRoiPercentageNegative
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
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
                  color: Colors.green,
                ),
                MetricCard(
                  title: 'Current BTC Price',
                  value: currentBtcPrice,
                  icon: Icons.currency_bitcoin_rounded,
                  color: Colors.purple,
                ),
                MetricCard(
                  title: 'Tax-Free Fiat',
                  value: taxFreeFiat,
                  icon: Icons.attach_money_rounded,
                  color: Colors.blue,
                ),
              ],
            ),
          ],
        ),
      ),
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
