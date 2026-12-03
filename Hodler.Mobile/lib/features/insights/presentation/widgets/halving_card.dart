import 'package:flutter/material.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/loading_indicator.dart';
import 'package:hodler/features/insights/data/insights_service.dart';
import 'package:hodler/features/insights/domain/halving_cycle.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_card.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_format.dart';
import 'package:hodler/l10n/app_localizations.dart';
import 'package:intl/intl.dart' as intl;

/// The four mined halvings with the price on the day and a year later, read
/// from the instance's own price history.
class HalvingCard extends StatelessWidget {
  final FiatCurrency currency;

  /// Null while the closes load. A row without a price shows a skeleton, never
  /// a made-up figure.
  final List<HalvingPrices>? prices;

  const HalvingCard({
    super.key,
    required this.currency,
    this.prices,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;
    final locale = Localizations.localeOf(context).toString();
    final halvings = HalvingCycle.completed;

    // Paired with the glossary the card can be stretched to that row's height;
    // the epochs then spread over it and the next-halving chip stays on the
    // base instead of leaving the card half empty.
    final stretched = InsightsCardSlot.isStretchedOf(context);

    Widget row(int index) => _HalvingRow(
      halving: halvings[index],
      prices: prices != null && index < prices!.length ? prices![index] : null,
      loading: prices == null,
      locale: locale,
      currency: currency,
    );

    return InsightsCard(
      icon: Icons.event_repeat,
      title: l10n.insightsHalvingTitle,
      description: l10n.insightsHalvingIntro,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: stretched
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        children: [
          // Each epoch after the first carries its rule, so extra height lands
          // above a rule and keeps it attached to the row below.
          for (var index = 0; index < halvings.length; index++)
            if (index == 0)
              row(index)
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 10),
                  Container(height: 1, color: cs.outline),
                  const SizedBox(height: 10),
                  row(index),
                ],
              ),
          Padding(
            padding: EdgeInsets.only(top: context.spacing.lg),
            child: _NextHalvingRow(halving: HalvingCycle.next),
          ),
        ],
      ),
    );
  }
}

class _HalvingRow extends StatelessWidget {
  final Halving halving;
  final HalvingPrices? prices;
  final bool loading;
  final String locale;
  final FiatCurrency currency;

  const _HalvingRow({
    required this.halving,
    required this.prices,
    required this.loading,
    required this.locale,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;
    final change = prices?.changePercentage;
    final changeColor = change == null
        ? cs.onSurfaceVariant
        : change >= 0
        ? AppThemes.positiveColor(context)
        : AppThemes.negativeColor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${intl.DateFormat.yMMM(locale).format(halving.date)} \u00B7 ${_rewardLabel(halving)}',
                style: theme.textTheme.titleSmall?.copyWith(fontSize: 13),
              ),
            ),
            if (change != null)
              Text(
                InsightsFormat.percentOrUnknown(change),
                textDirection: TextDirection.ltr,
                style: AppThemes.mono(
                  12,
                  changeColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
          ],
        ),
        const SizedBox(height: 3),
        if (loading)
          const ShimmerLoading(height: 12, borderRadius: 4)
        else
          Text(
            '${l10n.insightsHalvingPriceThen} '
            '${InsightsFormat.priceOrUnknown(prices?.onHalvingDay?.amount, currency)}'
            '  \u00B7  '
            '${l10n.insightsHalvingPriceAfter} '
            '${InsightsFormat.priceOrUnknown(prices?.oneYearLater?.amount, currency)}',
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              height: 1.45,
              color: cs.onSurfaceVariant,
            ),
          ),
      ],
    );
  }

  /// `50 → 25 BTC`, written with latin digits so the amounts line up.
  String _rewardLabel(Halving halving) {
    String format(double value) => value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toString();
    return '${format(halving.rewardBefore)} \u2192 ${format(halving.rewardAfter)} BTC';
  }
}

class _NextHalvingRow extends StatelessWidget {
  final Halving halving;

  const _NextHalvingRow({required this.halving});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;

    final label = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.hourglass_bottom,
          size: 16,
          color: AppThemes.primaryTextColor(context),
        ),
        const SizedBox(width: 8),
        Text(
          l10n.insightsNextHalving,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );

    final value = Text(
      l10n.insightsNextHalvingValue,
      textAlign: TextAlign.end,
      textDirection: TextDirection.ltr,
      style: AppThemes.mono(12, theme.colorScheme.onSurfaceVariant),
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppThemes.primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(context.radii.md),
        border: Border.all(color: AppThemes.primary.withValues(alpha: 0.25)),
      ),
      // A Wrap keeps the pair on one line and pushes the date to the end, and
      // drops the date under the label on a phone. It is deliberately not a
      // LayoutBuilder: the card is measured with intrinsic heights when it sits
      // in a paired row, and a LayoutBuilder cannot report an intrinsic height.
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 4,
        children: [label, value],
      ),
    );
  }
}
