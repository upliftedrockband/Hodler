import 'package:flutter/material.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_buttons.dart';
import 'package:hodler/core/widgets/settings_section_header.dart';
import 'package:hodler/core/widgets/support_service_button.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Community and voluntary support actions shown at the bottom of settings.
///
/// Wording follows German/EU consumer-protection expectations: support is
/// explicitly voluntary, provides no consideration, is not tax-deductible, and
/// leaves the app before a third-party payment page opens.
class CommunitySupportSection extends StatelessWidget {
  const CommunitySupportSection({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: context.glassCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingsSectionHeader(
            icon: Icons.favorite_border,
            title: l10n.communityAndSupport,
          ),
          const Divider(indent: 16, endIndent: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              // Two actions side by side keep a readable measure where a single
              // full-width column would stretch the buttons into slabs.
              final wide = constraints.maxWidth >= 600;
              final github = _CommunityActionCard(
                icon: Icons.star_outline,
                title: l10n.githubStarTitle,
                description: l10n.githubStarSubtitle,
                actions: SecondaryButton(
                  label: l10n.githubStarButton,
                  icon: Icons.open_in_new,
                  onPressed: () =>
                      openExternalLink(context, AppLinks.githubRepository),
                ),
              );
              // The same two provider buttons the public landing page uses,
              // in their own brand fills, so a visitor who already saw the tip
              // options recognises them here.
              final coffee = SupportServiceButton.coffee(
                label: l10n.supportCoffeeButton,
                onPressed: () =>
                    openExternalLink(context, AppLinks.buyMeACoffee),
              );
              final kofi = SupportServiceButton.kofi(
                label: l10n.supportKofiButton,
                onPressed: () => openExternalLink(context, AppLinks.koFi),
              );
              final support = _CommunityActionCard(
                icon: Icons.local_cafe_outlined,
                title: l10n.donateTitle,
                description: l10n.donateSubtitle,
                // Two provider pills at their own measure when the card is
                // wide; equal full-width buttons once they would stack
                // raggedly on a phone, matching the GitHub action above.
                actions: wide
                    ? Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [coffee, kofi],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          coffee,
                          const SizedBox(height: 12),
                          kofi,
                        ],
                      ),
              );

              // The legal note is a footnote for the support action. Keeping it
              // outside the action cards means it never stretches the shorter
              // card into a column of empty space.
              final legalNote = Padding(
                padding: EdgeInsets.fromLTRB(
                  context.spacing.lg,
                  0,
                  context.spacing.lg,
                  context.spacing.lg,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: Text(
                    l10n.donationLegalNote,
                    textAlign: TextAlign.start,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 11.5,
                      height: 1.55,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              );

              if (wide) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: github),
                          VerticalDivider(
                            width: 1,
                            indent: 8,
                            endIndent: 8,
                            color: Theme.of(context).dividerColor,
                          ),
                          Expanded(child: support),
                        ],
                      ),
                    ),
                    legalNote,
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  github,
                  const Divider(indent: 16, endIndent: 16),
                  support,
                  legalNote,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CommunityActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Widget actions;

  const _CommunityActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppThemes.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(icon, color: AppThemes.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.start,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      textAlign: TextAlign.start,
                      style: theme.textTheme.bodySmall?.copyWith(
                        height: 1.5,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Alignment start keeps the two provider pills at their own measure
          // instead of stretching them into full-width slabs.
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: actions,
          ),
        ],
      ),
    );
  }
}
