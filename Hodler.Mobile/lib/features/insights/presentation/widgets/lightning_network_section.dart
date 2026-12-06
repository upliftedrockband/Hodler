import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/insights/presentation/widgets/learn_section_header.dart';
import 'package:hodler/features/insights/presentation/widgets/lightning_routing_diagram.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The Lightning Network explained at the same two levels as the white paper:
/// a shared tab, and the channel machinery behind it.
class LightningNetworkSection extends StatefulWidget {
  const LightningNetworkSection({super.key});

  @override
  State<LightningNetworkSection> createState() =>
      _LightningNetworkSectionState();
}

class _LightningNetworkSectionState extends State<LightningNetworkSection> {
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
          bottom: BorderSide(color: AppThemes.hairline(context)),
        ),
      ),
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LearnSectionHeader(
            icon: Icons.bolt_outlined,
            eyebrow: l10n.insightsLightningEyebrow,
            title: l10n.insightsLightningTitle,
            subtitle: l10n.insightsLightningSubtitle,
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
                  child: Text(
                    content.summary,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 15,
                      height: 1.7,
                      color: cs.onSurface,
                    ),
                  ),
                ),
                SizedBox(height: context.spacing.xl),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 1024;
                    final diagram = LightningRoutingDiagram(
                      alice: l10n.insightsLightningAlice,
                      relay: l10n.insightsLightningRelay,
                      shop: l10n.insightsLightningShop,
                      aliceDetail: _technical
                          ? l10n.insightsLightningTechnicalAliceDetail
                          : l10n.insightsLightningSimpleAliceDetail,
                      relayDetail: _technical
                          ? l10n.insightsLightningTechnicalRelayDetail
                          : l10n.insightsLightningSimpleRelayDetail,
                      shopDetail: _technical
                          ? l10n.insightsLightningTechnicalShopDetail
                          : l10n.insightsLightningSimpleShopDetail,
                      firstHop: _technical
                          ? l10n.insightsLightningTechnicalChannel1
                          : l10n.insightsLightningSimpleChannel1,
                      secondHop: _technical
                          ? l10n.insightsLightningTechnicalChannel2
                          : l10n.insightsLightningSimpleChannel2,
                      note: _technical
                          ? l10n.insightsLightningTechnicalDiagramNote
                          : l10n.insightsLightningSimpleDiagramNote,
                      caption: _technical
                          ? l10n.insightsLightningTechnicalRouting
                          : l10n.insightsLightningSimpleRouting,
                      semanticLabel: l10n.insightsLightningDiagramAria,
                    );
                    final stages = _Stages(stages: content.stages);

                    if (!wide) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          diagram,
                          SizedBox(height: context.spacing.xl),
                          stages,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: diagram),
                        SizedBox(width: context.spacing.xl),
                        Expanded(child: stages),
                      ],
                    );
                  },
                ),
                SizedBox(height: context.spacing.xl),
                _Facts(facts: content.facts),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 640;
                    final tradeoff = ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 768),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                size: 16,
                                color: AppThemes.primaryTextColor(context),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                l10n.insightsLightningTradeoffTitle,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: context.spacing.sm),
                          Text(
                            content.tradeoff,
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontSize: 13,
                              height: 1.7,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                    final action = OutlinedButton(
                      onPressed: () => openExternalLink(
                        context,
                        'https://lightning.network/',
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: cs.onSurface,
                        minimumSize: const Size(0, 48),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        textStyle: const TextStyle(
                          fontFamily: AppThemes.fontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            context.radii.md,
                          ),
                        ),
                        side: BorderSide(
                          color: AppThemes.hairline(context, 1.2),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.insightsLightningResources),
                          const SizedBox(width: 8),
                          const Icon(Icons.open_in_new, size: 14),
                        ],
                      ),
                    );

                    if (!wide) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          tradeoff,
                          SizedBox(height: context.spacing.lg),
                          action,
                        ],
                      );
                    }

                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: tradeoff),
                        SizedBox(width: context.spacing.lg),
                        action,
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stages extends StatelessWidget {
  final List<_LightningStage> stages;

  const _Stages({required this.stages});

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var index = 0; index < stages.length; index++) ...[
          if (index > 0) SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 28,
                height: 28,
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
              SizedBox(width: context.spacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stages[index].title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                    ),
                    SizedBox(height: context.spacing.xs),
                    Text(
                      stages[index].text,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontSize: 13,
                        height: 1.7,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Facts extends StatelessWidget {
  final List<_LightningFact> facts;

  const _Facts({required this.facts});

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
          final columns = constraints.maxWidth >= 640 ? 3 : 1;
          final gap = 20.0;
          final itemWidth =
              (constraints.maxWidth - gap * (columns - 1)) / columns;

          return Wrap(
            spacing: gap,
            runSpacing: gap,
            children: [
              for (final fact in facts)
                SizedBox(
                  width: itemWidth,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            fact.icon,
                            size: 16,
                            color: AppThemes.primaryTextColor(context),
                          ),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              fact.title,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: context.spacing.sm),
                      Text(
                        fact.text,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontSize: 13,
                          height: 1.7,
                          color: cs.onSurfaceVariant,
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

class _LightningContent {
  final String summary;
  final List<_LightningStage> stages;
  final String tradeoff;
  final List<_LightningFact> facts;

  const _LightningContent({
    required this.summary,
    required this.stages,
    required this.tradeoff,
    required this.facts,
  });
}

class _LightningStage {
  final String title;
  final String text;

  const _LightningStage({required this.title, required this.text});
}

class _LightningFact {
  final IconData icon;
  final String title;
  final String text;

  const _LightningFact({
    required this.icon,
    required this.title,
    required this.text,
  });
}

_LightningContent _simpleContent(AppLocalizations l10n) {
  return _LightningContent(
    summary: l10n.insightsLightningSimpleSummary,
    stages: [
      _LightningStage(
        title: l10n.insightsLightningSimpleStage1Title,
        text: l10n.insightsLightningSimpleStage1Text,
      ),
      _LightningStage(
        title: l10n.insightsLightningSimpleStage2Title,
        text: l10n.insightsLightningSimpleStage2Text,
      ),
      _LightningStage(
        title: l10n.insightsLightningSimpleStage3Title,
        text: l10n.insightsLightningSimpleStage3Text,
      ),
    ],
    tradeoff: l10n.insightsLightningSimpleTradeoff,
    facts: [
      _LightningFact(
        icon: Icons.bolt_outlined,
        title: l10n.insightsLightningSpeedTitle,
        text: l10n.insightsLightningSpeedText,
      ),
      _LightningFact(
        icon: Icons.route_outlined,
        title: l10n.insightsLightningFeesTitle,
        text: l10n.insightsLightningFeesText,
      ),
      _LightningFact(
        icon: Icons.account_balance_wallet_outlined,
        title: l10n.insightsLightningBestSuitedTitle,
        text: l10n.insightsLightningBestSuitedText,
      ),
    ],
  );
}

_LightningContent _technicalContent(AppLocalizations l10n) {
  return _LightningContent(
    summary: l10n.insightsLightningTechnicalSummary,
    stages: [
      _LightningStage(
        title: l10n.insightsLightningTechnicalStage1Title,
        text: l10n.insightsLightningTechnicalStage1Text,
      ),
      _LightningStage(
        title: l10n.insightsLightningTechnicalStage2Title,
        text: l10n.insightsLightningTechnicalStage2Text,
      ),
      _LightningStage(
        title: l10n.insightsLightningTechnicalStage3Title,
        text: l10n.insightsLightningTechnicalStage3Text,
      ),
    ],
    tradeoff: l10n.insightsLightningTechnicalTradeoff,
    facts: [
      _LightningFact(
        icon: Icons.bolt_outlined,
        title: l10n.insightsLightningSpeedTitle,
        text: l10n.insightsLightningSpeedText,
      ),
      _LightningFact(
        icon: Icons.route_outlined,
        title: l10n.insightsLightningFeesTitle,
        text: l10n.insightsLightningFeesText,
      ),
      _LightningFact(
        icon: Icons.account_balance_wallet_outlined,
        title: l10n.insightsLightningBestSuitedTitle,
        text: l10n.insightsLightningBestSuitedText,
      ),
    ],
  );
}
