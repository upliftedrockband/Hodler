import 'package:flutter/material.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/l10n/app_localizations.dart';

class HelpCenterPage extends StatelessWidget {
  const HelpCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpCenter)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _expandable(
            context,
            Icons.info_outline,
            l10n.helpAboutTitle,
            l10n.helpAboutBody,
          ),
          _expandable(
            context,
            Icons.account_balance_wallet,
            l10n.helpWalletsTitle,
            l10n.helpWalletsBody,
          ),
          _expandable(
            context,
            Icons.swap_horiz,
            l10n.helpExchangesTitle,
            l10n.helpExchangesBody,
          ),
          _expandable(
            context,
            Icons.show_chart,
            l10n.helpDashboardTitle,
            l10n.helpDashboardBody,
          ),
          _expandable(
            context,
            Icons.receipt_long,
            l10n.helpTransactionsTitle,
            l10n.helpTransactionsBody,
          ),
          _expandable(
            context,
            Icons.security,
            l10n.helpPrivacyTitle,
            l10n.helpPrivacyBody,
          ),
          _expandable(
            context,
            Icons.contact_support,
            l10n.helpSupportTitle,
            l10n.helpSupportBody,
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _expandable(BuildContext context, IconData icon, String title, String body) {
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
          leading: Icon(icon, color: AppThemes.primary, size: 22),
          title: Text(title,
              style: context.theme.textTheme.titleMedium?.copyWith(fontSize: 16)),
          children: [
            Text(body,
                style: context.theme.textTheme.bodyLarge?.copyWith(
                  height: 1.7,
                  fontSize: 14,
                )),
          ],
        ),
      ),
    );
  }
}