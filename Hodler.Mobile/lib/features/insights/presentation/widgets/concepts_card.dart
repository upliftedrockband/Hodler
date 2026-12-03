import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/insights/presentation/widgets/insights_card.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// One entry of the glossary card.
class _Concept {
  final String title;
  final String body;

  const _Concept(this.title, this.body);
}

/// The plain-language explainers that close the page: one open row at a time,
/// so the card stays scannable and a beginner reads one idea instead of a wall
/// of text.
class ConceptsCard extends StatefulWidget {
  const ConceptsCard({super.key});

  @override
  State<ConceptsCard> createState() => _ConceptsCardState();
}

class _ConceptsCardState extends State<ConceptsCard> {
  int? _openIndex;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final concepts = [
      _Concept(l10n.insightsConceptPriceTitle, l10n.insightsConceptPriceBody),
      _Concept(
        l10n.insightsConceptSatoshiTitle,
        l10n.insightsConceptSatoshiBody,
      ),
      _Concept(
        l10n.insightsConceptHalvingTitle,
        l10n.insightsConceptHalvingBody,
      ),
      _Concept(l10n.insightsConceptSupplyTitle, l10n.insightsConceptSupplyBody),
      _Concept(
        l10n.insightsConceptSentimentTitle,
        l10n.insightsConceptSentimentBody,
      ),
      _Concept(
        l10n.insightsConceptDashboardTitle,
        l10n.insightsConceptDashboardBody,
      ),
    ];

    // A card paired with the halving card inherits that row's height. The rows
    // spread over it so the card closes on its base instead of leaving a pool of
    // empty glass under the last question.
    final stretched = InsightsCardSlot.isStretchedOf(context);

    Widget row(int index) => _ConceptRow(
      concept: concepts[index],
      open: _openIndex == index,
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 220),
      onTap: () => setState(() {
        _openIndex = _openIndex == index ? null : index;
      }),
    );

    return InsightsCard(
      icon: Icons.menu_book_outlined,
      title: l10n.insightsConceptsTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: stretched
            ? MainAxisAlignment.spaceBetween
            : MainAxisAlignment.start,
        children: [
          // Each block after the first carries its own rule, so the extra space
          // a stretched card has to spend lands above a rule rather than
          // detaching one from both of its rows.
          for (var index = 0; index < concepts.length; index++)
            if (index == 0)
              row(index)
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 1, color: cs.outline),
                  row(index),
                ],
              ),
        ],
      ),
    );
  }
}

class _ConceptRow extends StatelessWidget {
  final _Concept concept;
  final bool open;
  final Duration duration;
  final VoidCallback onTap;

  const _ConceptRow({
    required this.concept,
    required this.open,
    required this.duration,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    return Semantics(
      button: true,
      expanded: open,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(context.radii.sm),
        splashColor: AppThemes.primary.withValues(alpha: 0.08),
        highlightColor: AppThemes.primary.withValues(alpha: 0.04),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      concept.title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedRotation(
                    turns: open ? 0.5 : 0,
                    duration: duration,
                    curve: Curves.easeOutCubic,
                    child: Icon(
                      Icons.expand_more,
                      size: 20,
                      color: open
                          ? AppThemes.primaryTextColor(context)
                          : cs.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              AnimatedSize(
                duration: duration,
                curve: Curves.easeOutCubic,
                alignment: AlignmentDirectional.topStart,
                child: open
                    ? Padding(
                        padding: const EdgeInsetsDirectional.only(
                          top: 8,
                          end: 28,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          child: Text(
                            concept.body,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 13,
                              height: 1.6,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
