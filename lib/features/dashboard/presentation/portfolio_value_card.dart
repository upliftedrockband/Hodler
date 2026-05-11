import 'package:flutter/material.dart';
import 'package:hodler/core/models/fiat_amount_dto.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

class PortfolioValueCard extends StatelessWidget {
  final FiatAmountDto portfolioValueInFiat;
  final double fiatReturnOnInvestmentPercentage;

  bool get _isNegative => fiatReturnOnInvestmentPercentage < 0;

  const PortfolioValueCard({
    super.key,
    required this.portfolioValueInFiat,
    required this.fiatReturnOnInvestmentPercentage,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final portfolioValue = portfolioValueInFiat.amount > 99999999
        ? portfolioValueInFiat.toString()
        : NumberFormat.currency(
            symbol: portfolioValueInFiat.fiatCurrency.symbol,
            decimalDigits: 2,
          ).format(portfolioValueInFiat.amount);
    final roiValue = NumberFormat.decimalPercentPattern(decimalDigits: 2)
        .format(fiatReturnOnInvestmentPercentage / 100);
    final roiLabel = _isNegative ? roiValue : '+$roiValue';
    final lastUpdated =
        '${l10n.lastUpdated}: ${FormattingService.formatTime(DateTime.now(), Localizations.localeOf(context))}';

    var metricValueColor = _isNegative ? AppThemes.error : AppThemes.success;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.portfolioValue,
              style: context.theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                portfolioValue,
                style: context.theme.textTheme.displayLarge?.copyWith(
                  fontSize: 32,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: (metricValueColor)
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      _isNegative
                          ? Icons.trending_down_rounded
                          : Icons.trending_up_rounded,
                      size: 16,
                      color: metricValueColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      roiLabel,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: metricValueColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(lastUpdated, style: context.theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}