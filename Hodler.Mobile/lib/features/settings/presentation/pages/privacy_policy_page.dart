import 'package:flutter/material.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../widgets/info_document_page.dart';

class PrivacyPolicyPage extends StatelessWidget {
  const PrivacyPolicyPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InfoDocumentPage(
      title: l10n.privacyPolicy,
      headerIcon: Icons.privacy_tip_outlined,
      eyebrow: l10n.privacyLastUpdated,
      intro: l10n.privacyIntro,
      sections: [
        InfoDocumentSection(
          icon: Icons.inventory_2_outlined,
          title: l10n.privacyCollectTitle,
          body: l10n.privacyCollectBody,
        ),
        InfoDocumentSection(
          icon: Icons.insights_outlined,
          title: l10n.privacyUseTitle,
          body: l10n.privacyUseBody,
        ),
        InfoDocumentSection(
          icon: Icons.lock_outline,
          title: l10n.privacySecurityTitle,
          body: l10n.privacySecurityBody,
        ),
        InfoDocumentSection(
          icon: Icons.hub_outlined,
          title: l10n.privacyThirdPartyTitle,
          body: l10n.privacyThirdPartyBody,
        ),
        InfoDocumentSection(
          icon: Icons.open_in_new,
          title: l10n.privacyExternalTitle,
          body: l10n.privacyExternalBody,
        ),
        InfoDocumentSection(
          icon: Icons.verified_user_outlined,
          title: l10n.privacyRightsTitle,
          body: l10n.privacyRightsBody,
        ),
        InfoDocumentSection(
          icon: Icons.update,
          title: l10n.privacyChangesTitle,
          body: l10n.privacyChangesBody,
        ),
        InfoDocumentSection(
          icon: Icons.mail_outline,
          title: l10n.privacyContactTitle,
          body: l10n.privacyContactBody,
          links: [
            InfoDocumentLink(
              label: l10n.openIssueOnGithub,
              url: AppLinks.githubIssues,
            ),
          ],
        ),
      ],
    );
  }
}
