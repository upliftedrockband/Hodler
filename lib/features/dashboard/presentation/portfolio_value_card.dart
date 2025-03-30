// ignore_for_file: unused_import

import 'package:flutter/material.dart';
import 'package:identity_demo/core/extensions/widget_extensions.dart';
import 'package:identity_demo/core/models/fiat_currency.dart';
import 'package:intl/intl.dart';

import '../../../core/models/fiat_amount_dto.dart';
import '../../../core/widgets/content_wrapper.dart';
import '../domain/portfolio/portfolio_info_dto.dart';
import '../domain/portfolio/portfolio_summary_dto.dart';

class PortfolioValueCard extends StatelessWidget {
  final FiatAmountDto portfolioValueInFiat;
  final double fiatReturnOnInvestmentPercentage;

  isRoiPercentageNegative() => fiatReturnOnInvestmentPercentage < 0;

  const PortfolioValueCard({
    super.key,
    required this.portfolioValueInFiat,
    required this.fiatReturnOnInvestmentPercentage,
  });

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);

    var portfolioValue = portfolioValueInFiat.amount > 99999999
        ? portfolioValueInFiat.toString()
        : NumberFormat.currency(
            symbol: portfolioValueInFiat.fiatCurrency.symbol,
            decimalDigits: 2,
          ).format(portfolioValueInFiat.amount);

    var roiValue = NumberFormat.decimalPercentPattern(decimalDigits: 2)
        .format(fiatReturnOnInvestmentPercentage / 100);
    var portfolioProfitLossPercent =
        isRoiPercentageNegative() ? '- $roiValue' : '+ $roiValue';

    var lastUpdatedInfo =
        'Last updated: Today, ${DateFormat('h:mm a').format(DateTime.now())}';

    return ContentWrapper(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Align(
            alignment: AlignmentDirectional(-1, 0),
            child: Text(
              'Portfolio Value',
              style: TextStyle(
                fontFamily: 'Inter',
                color: Colors.grey,
                letterSpacing: 0.0,
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.max,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                portfolioValue,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontFamily: 'Inter Tight',
                  letterSpacing: 0.0,
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(4, 8, 4, 8),
                child: Container(
                  decoration: BoxDecoration(
                    color: isRoiPercentageNegative()
                        ? const Color(0x1AC52222)
                        : const Color(0x1A22C55E),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Icon(
                          isRoiPercentageNegative()
                              ? Icons.trending_down_rounded
                              : Icons.trending_up_rounded,
                          color: isRoiPercentageNegative()
                              ? theme.colorScheme.error
                              : theme.colorScheme.primary,
                          size: 16,
                        ),
                        Text(
                          portfolioProfitLossPercent,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontFamily: 'Inter',
                            color: isRoiPercentageNegative()
                                ? Colors.red
                                : Colors.green,
                            letterSpacing: 0.0,
                          ),
                        ),
                      ].divide(const SizedBox(width: 4)),
                    ),
                  ),
                ),
              ),
            ].divide(const SizedBox(width: 8)),
          ),
          Align(
            alignment: AlignmentDirectional(-1, 0),
            child: Text(
              lastUpdatedInfo,
              textAlign: TextAlign.start,
              style: TextStyle(
                fontFamily: 'Inter',
                letterSpacing: 0.0,
              ),
            ),
          ),
        ].divide(const SizedBox(height: 8)),
      ),
    );
  }
}
