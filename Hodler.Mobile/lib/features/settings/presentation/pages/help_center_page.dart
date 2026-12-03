import 'package:flutter/material.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/l10n/app_localizations.dart';

import '../widgets/info_document_page.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return InfoDocumentPage(
      title: l10n.helpCenter,
      headerIcon: Icons.support_agent,
      intro: l10n.helpCenterIntro,
      sections: [
        InfoDocumentSection(
          icon: Icons.info_outline,
          title: l10n.helpAboutTitle,
          body: l10n.helpAboutBody,
        ),
        InfoDocumentSection(
          icon: Icons.account_balance_wallet_outlined,
          title: l10n.helpWalletsTitle,
          body: l10n.helpWalletsBody,
        ),
        InfoDocumentSection(
          icon: Icons.swap_horiz,
          title: l10n.helpExchangesTitle,
          body: l10n.helpExchangesBody,
        ),
        InfoDocumentSection(
          icon: Icons.show_chart,
          title: l10n.helpDashboardTitle,
          body: l10n.helpDashboardBody,
        ),
        InfoDocumentSection(
          icon: Icons.receipt_long_outlined,
          title: l10n.helpTransactionsTitle,
          body: l10n.helpTransactionsBody,
        ),
        InfoDocumentSection(
          icon: Icons.shield_outlined,
          title: l10n.helpPrivacyTitle,
          body: l10n.helpPrivacyBody,
        ),
        InfoDocumentSection(
          icon: Icons.contact_support_outlined,
          title: l10n.helpSupportTitle,
          body: l10n.helpSupportBody,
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
