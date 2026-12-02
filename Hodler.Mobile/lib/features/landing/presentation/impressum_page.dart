import 'package:flutter/material.dart';
import 'package:hodler/features/landing/presentation/legal_page_frame.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Public legal notice for the landing page.
///
/// The page is deliberately a quiet document rather than a marketing surface:
/// one reading column, and it states plainly which operator details are still
/// missing instead of inventing them.
class ImpressumPage extends StatelessWidget {
  const ImpressumPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LegalPageFrame(
      title: l10n.impressumTitle,
      intro: l10n.impressumIntro,
      maxWidth: 720,
      children: [
        LegalFactRow(
          label: l10n.impressumOperatorLabel,
          value: l10n.impressumOperatorPlaceholder,
        ),
        LegalFactRow(
          label: l10n.impressumAddressLabel,
          value: l10n.impressumAddressPlaceholder,
        ),
        LegalFactRow(
          label: l10n.impressumContactLabel,
          value: l10n.impressumContactPlaceholder,
        ),
      ],
    );
  }
}
