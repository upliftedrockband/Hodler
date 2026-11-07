import 'package:flutter/material.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_buttons.dart';
import 'package:hodler/core/widgets/settings_section_header.dart';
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
          _CommunityActionCard(
            icon: Icons.star_outline,
            title: l10n.githubStarTitle,
            description: l10n.githubStarSubtitle,
            button: SecondaryButton(
              label: l10n.githubStarButton,
              icon: Icons.open_in_new,
              onPressed: () =>
                  openExternalLink(context, AppLinks.githubRepository),
            ),
          ),
          const Divider(indent: 16, endIndent: 16),
          _CommunityActionCard(
            icon: Icons.local_cafe_outlined,
            title: l10n.donateTitle,
            description: l10n.donateSubtitle,
            button: PrimaryButton(
              label: l10n.donateButton,
              icon: Icons.local_cafe_outlined,
              onPressed: () => _confirmDonation(context),
            ),
            legalNote: l10n.donationLegalNote,
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDonation(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final theme = Theme.of(dialogContext);
        return AlertDialog(
          title: Text(l10n.donationDialogTitle),
          content: SingleChildScrollView(
            child: Text(
              l10n.donationDialogBody,
              textAlign: TextAlign.start,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.6),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.donationDialogCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.donationDialogContinue),
            ),
          ],
        );
      },
    );

    if (confirmed == true && context.mounted) {
      await openExternalLink(context, AppLinks.buyMeACoffee);
    }
  }
}

class _CommunityActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final Widget button;
  final String? legalNote;

  const _CommunityActionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.button,
    this.legalNote,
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
          SizedBox(width: double.infinity, child: button),
          if (legalNote != null) ...[
            const SizedBox(height: 12),
            Text(
              legalNote!,
              textAlign: TextAlign.start,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                height: 1.55,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
