import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/insights/presentation/widgets/learn_section_header.dart';
import 'package:hodler/features/insights/presentation/widgets/whitepaper_diagram.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The Bitcoin white paper, explained twice: once as a shared notebook and
/// once in the paper's own vocabulary.
///
/// This is a reading section rather than a card. It opens and closes on a
/// hairline rule, uses the page background, and lets the six figures carry the
/// grid so the prose stays the subject.
class BitcoinWhitepaperSection extends StatefulWidget {
  const BitcoinWhitepaperSection({super.key});

  @override
  State<BitcoinWhitepaperSection> createState() =>
      _BitcoinWhitepaperSectionState();
}

class _BitcoinWhitepaperSectionState extends State<BitcoinWhitepaperSection> {
  bool _technical = false;
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = context.theme;
    final cs = theme.colorScheme;
    final content = _technical ? _technicalContent(l10n) : _simpleContent(l10n);

    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppThemes.hairline(context)),
          bottom: BorderSide(color: AppThemes.hairline(context)),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LearnSectionHeader(
            icon: Icons.menu_book_outlined,
            eyebrow: l10n.insightsWhitepaperEyebrow,
            title: l10n.insightsWhitepaperTitle,
            subtitle: l10n.insightsWhitepaperSubtitle,
            technical: _technical,
            onTechnicalChanged: (technical) =>
                setState(() => _technical = technical),
            nonTechnicalLabel: l10n.insightsLevelNonTechnical,
            technicalLabel: l10n.insightsLevelTechnical,
            expanded: _expanded,
            onToggle: () => setState(() => _expanded = !_expanded),
            expandLabel: l10n.insightsSectionExpand,
            collapseLabel: l10n.insightsSectionCollapse,
          ),
          LearnSectionBody(
            expanded: _expanded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 768),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        content.eyebrow,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppThemes.primaryTextColor(context),
                        ),
                      ),
                      SizedBox(height: context.spacing.sm),
                      Text(
                        content.summary,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontSize: 15,
                          height: 1.7,
                          color: cs.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: context.spacing.xl),
                _Steps(steps: content.steps),
                SizedBox(height: context.spacing.xl),
                _ConceptGrid(
                  technical: _technical,
                  concepts: content.concepts,
                ),
                SizedBox(height: 28),
                Container(
                  padding: const EdgeInsets.only(top: 20),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(color: AppThemes.hairline(context)),
                    ),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 640;
                      final takeaway = _Takeaway(
                        label: l10n.insightsWhitepaperKeyTakeaway,
                        text: content.takeaway,
                      );
                      final action = OutlinedButton(
                        onPressed: () => openExternalLink(
                          context,
                          'https://bitcoin.org/bitcoin.pdf',
                        ),
                        style: _outlineButtonStyle(context),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.menu_book_outlined, size: 16),
                            const SizedBox(width: 8),
                            Text(l10n.insightsWhitepaperReadOriginal),
                            const SizedBox(width: 8),
                            const Icon(Icons.open_in_new, size: 14),
                          ],
                        ),
                      );

                      if (!wide) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            takeaway,
                            SizedBox(height: context.spacing.lg),
                            action,
                          ],
                        );
                      }

                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: takeaway),
                          SizedBox(width: context.spacing.xl),
                          action,
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static ButtonStyle _outlineButtonStyle(BuildContext context) {
    final cs = context.theme.colorScheme;
    return OutlinedButton.styleFrom(
      foregroundColor: cs.onSurface,
      minimumSize: const Size(0, 48),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      textStyle: const TextStyle(
        fontFamily: AppThemes.fontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.radii.md),
      ),
      side: BorderSide(color: AppThemes.hairline(context, 1.2)),
    );
  }
}

class _Steps extends StatelessWidget {
  final List<String> steps;

  const _Steps({required this.steps});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppThemes.hairline(context)),
          bottom: BorderSide(color: AppThemes.hairline(context)),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth >= 1024 ? 4 : 2;
          final gap = context.spacing.md;
          final itemWidth =
              (constraints.maxWidth - gap * (columns - 1)) / columns;

          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (var index = 0; index < steps.length; index++)
                SizedBox(
                  width: itemWidth,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppThemes.primary.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${index + 1}',
                          style: AppThemes.mono(
                            12,
                            AppThemes.primaryTextColor(context),
                          ),
                        ),
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Text(
                            steps[index],
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 12,
                              height: 20 / 12,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _ConceptGrid extends StatelessWidget {
  final bool technical;
  final List<_WhitepaperConcept> concepts;

  const _ConceptGrid({required this.technical, required this.concepts});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 1024
            ? 3
            : constraints.maxWidth >= 640
            ? 2
            : 1;
        final gap = context.spacing.xl;
        final itemWidth =
            (constraints.maxWidth - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: 24,
          children: [
            for (var index = 0; index < concepts.length; index++)
              SizedBox(
                width: itemWidth,
                child: _Concept(
                  concept: concepts[index],
                  diagram: WhitepaperDiagram(
                    concept: index,
                    technical: technical,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Concept extends StatelessWidget {
  final _WhitepaperConcept concept;
  final Widget diagram;

  const _Concept({required this.concept, required this.diagram});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: cs.surface,
            borderRadius: BorderRadius.circular(context.radii.md),
            border: Border.all(color: AppThemes.hairline(context, 0.8)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Directionality(textDirection: TextDirection.ltr, child: diagram),
              Container(
                constraints: const BoxConstraints(minHeight: 64),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppThemes.hairline(context, 0.8)),
                  ),
                ),
                child: Text(
                  concept.caption,
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 12,
                    height: 20 / 12,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: context.spacing.lg),
        Icon(
          concept.icon,
          size: 20,
          color: AppThemes.primaryTextColor(context),
        ),
        SizedBox(height: context.spacing.md),
        Text(
          concept.reference,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 12,
            color: cs.onSurfaceVariant,
          ),
        ),
        SizedBox(height: 6),
        Text(
          concept.title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            height: 24 / 15,
          ),
        ),
        SizedBox(height: context.spacing.sm),
        Text(
          concept.text,
          style: theme.textTheme.bodySmall?.copyWith(
            fontSize: 13,
            height: 1.7,
            color: cs.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _Takeaway extends StatelessWidget {
  final String label;
  final String text;

  const _Takeaway({required this.label, required this.text});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 672),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: '$label ',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 15,
                height: 1.7,
                fontWeight: FontWeight.w500,
                color: AppThemes.primaryTextColor(context),
              ),
            ),
            TextSpan(
              text: text,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 15,
                height: 1.7,
                color: cs.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WhitepaperContent {
  final String eyebrow;
  final String summary;
  final List<String> steps;
  final List<_WhitepaperConcept> concepts;
  final String takeaway;

  const _WhitepaperContent({
    required this.eyebrow,
    required this.summary,
    required this.steps,
    required this.concepts,
    required this.takeaway,
  });
}

class _WhitepaperConcept {
  final IconData icon;
  final String reference;
  final String title;
  final String text;
  final String caption;

  const _WhitepaperConcept({
    required this.icon,
    required this.reference,
    required this.title,
    required this.text,
    required this.caption,
  });
}

_WhitepaperContent _simpleContent(AppLocalizations l10n) {
  return _WhitepaperContent(
    eyebrow: l10n.insightsWhitepaperSimpleEyebrow,
    summary: l10n.insightsWhitepaperSimpleSummary,
    steps: [
      l10n.insightsWhitepaperSimpleStep1,
      l10n.insightsWhitepaperSimpleStep2,
      l10n.insightsWhitepaperSimpleStep3,
      l10n.insightsWhitepaperSimpleStep4,
    ],
    concepts: [
      _WhitepaperConcept(
        icon: Icons.fingerprint,
        reference: l10n.insightsWhitepaperSimpleKeyReference,
        title: l10n.insightsWhitepaperSimpleKeyTitle,
        text: l10n.insightsWhitepaperSimpleKeyText,
        caption: l10n.insightsWhitepaperDiagramSimple1,
      ),
      _WhitepaperConcept(
        icon: Icons.hub_outlined,
        reference: l10n.insightsWhitepaperSimpleNotebookReference,
        title: l10n.insightsWhitepaperSimpleNotebookTitle,
        text: l10n.insightsWhitepaperSimpleNotebookText,
        caption: l10n.insightsWhitepaperDiagramSimple2,
      ),
      _WhitepaperConcept(
        icon: Icons.hardware_outlined,
        reference: l10n.insightsWhitepaperSimpleWorkReference,
        title: l10n.insightsWhitepaperSimpleWorkTitle,
        text: l10n.insightsWhitepaperSimpleWorkText,
        caption: l10n.insightsWhitepaperDiagramSimple3,
      ),
      _WhitepaperConcept(
        icon: Icons.account_balance_wallet_outlined,
        reference: l10n.insightsWhitepaperSimpleChangeReference,
        title: l10n.insightsWhitepaperSimpleChangeTitle,
        text: l10n.insightsWhitepaperSimpleChangeText,
        caption: l10n.insightsWhitepaperDiagramSimple4,
      ),
      _WhitepaperConcept(
        icon: Icons.lock_outline,
        reference: l10n.insightsWhitepaperSimplePrivacyReference,
        title: l10n.insightsWhitepaperSimplePrivacyTitle,
        text: l10n.insightsWhitepaperSimplePrivacyText,
        caption: l10n.insightsWhitepaperDiagramSimple5,
      ),
      _WhitepaperConcept(
        icon: Icons.verified_user_outlined,
        reference: l10n.insightsWhitepaperSimpleSecurityReference,
        title: l10n.insightsWhitepaperSimpleSecurityTitle,
        text: l10n.insightsWhitepaperSimpleSecurityText,
        caption: l10n.insightsWhitepaperDiagramSimple6,
      ),
    ],
    takeaway: l10n.insightsWhitepaperSimpleTakeaway,
  );
}

_WhitepaperContent _technicalContent(AppLocalizations l10n) {
  return _WhitepaperContent(
    eyebrow: l10n.insightsWhitepaperTechnicalEyebrow,
    summary: l10n.insightsWhitepaperTechnicalSummary,
    steps: [
      l10n.insightsWhitepaperTechnicalStep1,
      l10n.insightsWhitepaperTechnicalStep2,
      l10n.insightsWhitepaperTechnicalStep3,
      l10n.insightsWhitepaperTechnicalStep4,
    ],
    concepts: [
      _WhitepaperConcept(
        icon: Icons.fingerprint,
        reference: l10n.insightsWhitepaperTechnicalKeyReference,
        title: l10n.insightsWhitepaperTechnicalKeyTitle,
        text: l10n.insightsWhitepaperTechnicalKeyText,
        caption: l10n.insightsWhitepaperDiagramTechnical1,
      ),
      _WhitepaperConcept(
        icon: Icons.hub_outlined,
        reference: l10n.insightsWhitepaperTechnicalNotebookReference,
        title: l10n.insightsWhitepaperTechnicalNotebookTitle,
        text: l10n.insightsWhitepaperTechnicalNotebookText,
        caption: l10n.insightsWhitepaperDiagramTechnical2,
      ),
      _WhitepaperConcept(
        icon: Icons.hardware_outlined,
        reference: l10n.insightsWhitepaperTechnicalWorkReference,
        title: l10n.insightsWhitepaperTechnicalWorkTitle,
        text: l10n.insightsWhitepaperTechnicalWorkText,
        caption: l10n.insightsWhitepaperDiagramTechnical3,
      ),
      _WhitepaperConcept(
        icon: Icons.account_balance_wallet_outlined,
        reference: l10n.insightsWhitepaperTechnicalChangeReference,
        title: l10n.insightsWhitepaperTechnicalChangeTitle,
        text: l10n.insightsWhitepaperTechnicalChangeText,
        caption: l10n.insightsWhitepaperDiagramTechnical4,
      ),
      _WhitepaperConcept(
        icon: Icons.lock_outline,
        reference: l10n.insightsWhitepaperTechnicalPrivacyReference,
        title: l10n.insightsWhitepaperTechnicalPrivacyTitle,
        text: l10n.insightsWhitepaperTechnicalPrivacyText,
        caption: l10n.insightsWhitepaperDiagramTechnical5,
      ),
      _WhitepaperConcept(
        icon: Icons.verified_user_outlined,
        reference: l10n.insightsWhitepaperTechnicalSecurityReference,
        title: l10n.insightsWhitepaperTechnicalSecurityTitle,
        text: l10n.insightsWhitepaperTechnicalSecurityText,
        caption: l10n.insightsWhitepaperDiagramTechnical6,
      ),
    ],
    takeaway: l10n.insightsWhitepaperTechnicalTakeaway,
  );
}
