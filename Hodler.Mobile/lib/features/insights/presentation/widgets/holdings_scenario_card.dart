import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/dashboard/domain/portfolio/portfolio_summary_dto.dart';
import 'package:hodler/features/insights/domain/price_scenario.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_card.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_format.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Values the user's holdings at a price they pick, so a beginner can answer
/// "what would my portfolio be worth if bitcoin doubled?" without guessing.
///
/// This is a calculator over the figures the API reports — holdings, average
/// cost and net invested — not a forecast. The slider starts at today's price
/// and keeps following it until the user drags it.
class HoldingsScenarioCard extends StatefulWidget {
  final PortfolioSummaryDto summary;
  final bool valuesHidden;

  const HoldingsScenarioCard({
    super.key,
    required this.summary,
    this.valuesHidden = false,
  });

  @override
  State<HoldingsScenarioCard> createState() => _HoldingsScenarioCardState();
}

class _HoldingsScenarioCardState extends State<HoldingsScenarioCard> {
  /// The price currently shown on the slider.
  late double _price;

  /// True once the user has dragged the slider; from then on the live price
  /// must not move it out from under them.
  bool _movedByUser = false;

  @override
  void initState() {
    super.initState();
    _price = widget.summary.currentBitcoinPrice.amount;
  }

  @override
  void didUpdateWidget(covariant HoldingsScenarioCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_movedByUser) {
      _price = widget.summary.currentBitcoinPrice.amount;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;

    final summary = widget.summary;
    final currency = summary.fiatNetInvested.fiatCurrency;
    final currentPrice = summary.currentBitcoinPrice.amount;
    final averageCost = summary.averageBitcoinPrice.amount;
    final range = ScenarioRange.around(
      currentPrice: currentPrice,
      averageCost: averageCost,
    );
    final scenario = PriceScenario(
      holdings: summary.totalBitcoin,
      netInvested: summary.fiatNetInvested.amount,
    );

    final selectedPrice = range.clamp(_price);
    final value = scenario.valueAt(selectedPrice);
    final result = scenario.resultAt(selectedPrice);
    final resultPercentage = scenario.resultPercentageAt(selectedPrice);
    final resultColor = result >= 0
        ? AppThemes.positiveColor(context)
        : AppThemes.negativeColor(context);
    final breakEven = scenario.breakEvenPrice;

    return InsightsCard(
      icon: Icons.tune,
      title: l10n.insightsHoldingsAtPriceTitle,
      description: l10n.insightsHoldingsAtPriceIntro,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _HoldingFigure(
                  label: l10n.insightsYourHoldings,
                  value: InsightsFormat.bitcoin(summary.totalBitcoin),
                  hidden: widget.valuesHidden,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _HoldingFigure(
                  label: l10n.insightsAverageCost,
                  value: InsightsFormat.fiat(averageCost, currency),
                  hidden: widget.valuesHidden,
                  alignEnd: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppThemes.primary,
              inactiveTrackColor: cs.outline,
              thumbColor: AppThemes.primary,
              overlayColor: AppThemes.primary.withValues(alpha: 0.12),
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 20),
            ),
            child: Slider(
              value: range.fractionOf(selectedPrice),
              divisions: 60,
              semanticFormatterCallback: (fraction) => l10n.insightsAtPrice(
                InsightsFormat.fiat(range.priceAt(fraction), currency),
              ),
              onChanged: (fraction) => setState(() {
                _movedByUser = true;
                _price = range.priceAt(fraction);
              }),
            ),
          ),
          Text(
            l10n.insightsAtPrice(InsightsFormat.fiat(selectedPrice, currency)),
            style: theme.textTheme.labelMedium?.copyWith(
              fontSize: 12,
              color: cs.onSurfaceVariant,
            ),
          ),
          SizedBox(height: context.spacing.lg),
          Text(
            l10n.portfolioValue.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w600,
              color: cs.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: PrivacyText(
                  InsightsFormat.fiat(value, currency),
                  hidden: widget.valuesHidden,
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 26,
                    letterSpacing: -0.4,
                  ),
                  hiddenStyle: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: 26,
                    letterSpacing: 2,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              if (!widget.valuesHidden) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: resultColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(context.radii.sm),
                  ),
                  child: Text(
                    InsightsFormat.percentOrUnknown(resultPercentage),
                    textDirection: TextDirection.ltr,
                    style: AppThemes.mono(
                      12,
                      resultColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          PrivacyText(
            l10n.insightsNetInvestedNote(
              InsightsFormat.fiat(summary.fiatNetInvested.amount, currency),
            ),
            hidden: widget.valuesHidden,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: cs.onSurfaceVariant,
            ),
          ),
          if (breakEven != null && !widget.valuesHidden) ...[
            const SizedBox(height: 2),
            Text(
              l10n.insightsBreakEven(
                InsightsFormat.fiat(breakEven, currency),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
          SizedBox(height: context.spacing.lg),
          Container(height: 1, color: cs.outline),
          const SizedBox(height: 10),
          Text(
            l10n.insightsHypotheticalNote,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 10.5,
              height: 1.45,
              color: cs.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HoldingFigure extends StatelessWidget {
  final String label;
  final String value;
  final bool hidden;
  final bool alignEnd;

  const _HoldingFigure({
    required this.label,
    required this.value,
    required this.hidden,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: theme.textTheme.labelSmall?.copyWith(
            fontSize: 10,
            letterSpacing: 1.1,
            fontWeight: FontWeight.w600,
            color: cs.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        PrivacyText(
          value,
          hidden: hidden,
          maxLines: 1,
          softWrap: false,
          overflow: TextOverflow.ellipsis,
          textDirection: TextDirection.ltr,
          style: AppThemes.mono(13, cs.onSurface, fontWeight: FontWeight.w500),
          hiddenStyle: AppThemes.mono(13, cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
