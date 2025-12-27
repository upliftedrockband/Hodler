import 'package:flutter/material.dart';
import 'package:hodler/core/services/formatting_service.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/extensions/widget_extensions.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:intl/intl.dart';
import '../../../core/models/fiat_amount_dto.dart';
import '../../../core/theme/app_theme_extensions.dart';
import '../../../core/widgets/content_wrapper.dart';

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
    final l10n = AppLocalizations.of(context)!;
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
        isRoiPercentageNegative() ? roiValue : '+ $roiValue';

    var lastUpdatedInfo =
        '${l10n.lastUpdated}: ${l10n.today}, ${FormattingService.formatTime(DateTime.now(), Localizations.localeOf(context))}';

    return ContentWrapper(
      child: Padding(
        padding: context.insets.lg,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Align(
              alignment: AlignmentDirectional(-1, 0),
              child: Text(l10n.portfolioValue),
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
              ].divide(Gaps.gap4),
            ),
            Align(
              alignment: AlignmentDirectional(-1, 0),
              child: Text(
                lastUpdatedInfo,
                textAlign: TextAlign.start,
              ),
            ),
          ].divide(Gaps.gap4),
        ),
      ),
    );
  }
}
