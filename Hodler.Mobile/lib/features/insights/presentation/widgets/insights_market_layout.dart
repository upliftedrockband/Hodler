import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_card.dart';

/// The top of the insights page: the price card beside the fear and greed
/// card, then the headlines.
///
/// When the instance has its third-party market feeds switched off, the
/// sentiment and news cards are left out entirely: they could only ever say
/// "unavailable", and the price card then takes the full row.
class InsightsMarketLayout extends StatelessWidget {
  const InsightsMarketLayout({
    super.key,
    required this.feedsEnabled,
    required this.marketCard,
    required this.sentimentCard,
    required this.newsCard,
  });

  final bool feedsEnabled;
  final Widget marketCard;
  final Widget sentimentCard;
  final Widget newsCard;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InsightsCardRow(
          children: [marketCard, if (feedsEnabled) sentimentCard],
        ),
        if (feedsEnabled) ...[SizedBox(height: context.spacing.lg), newsCard],
      ],
    );
  }
}
