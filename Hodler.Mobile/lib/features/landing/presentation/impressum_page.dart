import 'package:flutter/material.dart';
import 'package:hodler/features/landing/presentation/legal_page_frame.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Public legal notice for the landing page.
///
/// The page is deliberately a quiet document rather than a marketing surface:
/// one reading column. The operator details are facts rather than prose, so
/// they live here as constants instead of in the localization files.
class ImpressumPage extends StatelessWidget {
  const ImpressumPage({super.key});

  static const operator = 'Hodler — Assem Hussein';
  static const address = 'c/o Online-Impressum 13788\n'
      'Europaring 90\n'
      '53757 Sankt Augustin';
  static const contact = 'uplifted-rockband@proton.me';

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
          value: operator,
        ),
        LegalFactRow(
          label: l10n.impressumAddressLabel,
          value: address,
        ),
        LegalFactRow(
          label: l10n.impressumContactLabel,
          value: contact,
        ),
      ],
    );
  }
}
