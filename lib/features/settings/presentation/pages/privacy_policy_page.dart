import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.privacyPolicy)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: context.glassCard,
            child: Text(
              '${l10n.privacyLastUpdated}\n\n${l10n.privacyIntro}',
              style: context.theme.textTheme.bodyLarge?.copyWith(height: 1.7, fontSize: 14),
            ),
          ),
          _expandable(context, l10n.privacyCollectTitle, l10n.privacyCollectBody),
          _expandable(context, l10n.privacyUseTitle, l10n.privacyUseBody),
          _expandable(context, l10n.privacySecurityTitle, l10n.privacySecurityBody),
          _expandable(context, l10n.privacyThirdPartyTitle, l10n.privacyThirdPartyBody),
          _expandable(context, l10n.privacyRightsTitle, l10n.privacyRightsBody),
          _expandable(context, l10n.privacyChangesTitle, l10n.privacyChangesBody),
          _expandable(context, l10n.privacyContactTitle, l10n.privacyContactBody),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _expandable(BuildContext context, String title, String body) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: context.glassCard,
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          title: Text(title,
              style: context.theme.textTheme.titleMedium?.copyWith(fontSize: 16)),
          children: [
            Text(body,
                style: context.theme.textTheme.bodyLarge?.copyWith(height: 1.7, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}