import 'package:flutter/material.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/features/landing/presentation/impressum_page.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/features/landing/presentation/legal_document.dart';
import 'package:hodler/features/landing/presentation/legal_page_frame.dart';
import 'package:hodler/features/landing/presentation/privacy_policy_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The public terms of use of the landing page.
///
/// It is the counterpart to the privacy policy: the same quiet reading
/// column, the same contents rail, and the same honest opening. The operator
/// details are still missing on this instance, so the page names them as
/// placeholders instead of inventing an address or an email route.
class LandingTermsPage extends StatefulWidget {
  const LandingTermsPage({super.key});

  @override
  State<LandingTermsPage> createState() => _LandingTermsPageState();
}

class _LandingTermsPageState extends State<LandingTermsPage> {
  final _scrollController = ScrollController();

  final Map<int, GlobalKey> _sectionKeys = {};

  GlobalKey _keyFor(int index) =>
      _sectionKeys.putIfAbsent(index, GlobalKey.new);

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    Scrollable.ensureVisible(
      target,
      duration: reduceMotion
          ? Duration.zero
          : const Duration(milliseconds: 520),
      curve: Curves.easeInOutCubic,
      alignment: 0.04,
    );
  }

  void _scrollToTop() {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _scrollController.jumpTo(0);
      return;
    }
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 620),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final sections = <_TermsSection>[
      _TermsSection(l10n.termsDocScopeTitle, l10n.termsDocScopeBody),
      _TermsSection(l10n.termsDocFreeTitle, l10n.termsDocFreeBody),
      _TermsSection(l10n.termsDocAdviceTitle, l10n.termsDocAdviceBody),
      _TermsSection(l10n.termsDocAsIsTitle, l10n.termsDocAsIsBody),
      _TermsSection(l10n.termsDocLiabilityTitle, l10n.termsDocLiabilityBody),
      _TermsSection(l10n.termsDocUseTitle, l10n.termsDocUseBody),
      _TermsSection(
        l10n.termsDocLicenseTitle,
        l10n.termsDocLicenseBody,
        footer: LegalDocLink(
          label: l10n.termsDocOpenLicense,
          icon: Icons.open_in_new,
          onPressed: () => openExternalLink(context, AppLinks.agplLicense),
        ),
      ),
      _TermsSection(
        l10n.termsDocPrivacyTitle,
        l10n.termsDocPrivacyBody,
        footer: LegalDocLink(
          label: l10n.termsDocOpenPrivacy,
          icon: Icons.arrow_forward,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const LandingPrivacyPolicyPage(),
            ),
          ),
        ),
      ),
      _TermsSection(l10n.termsDocChangesTitle, l10n.termsDocChangesBody),
      _TermsSection(l10n.termsDocLawTitle, l10n.termsDocLawBody),
      _TermsSection(
        l10n.termsDocContactTitle,
        l10n.termsDocContactBody,
        footer: Wrap(
          spacing: 24,
          runSpacing: 4,
          children: [
            LegalDocLink(
              label: l10n.landingFooterImpressum,
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ImpressumPage()),
              ),
            ),
            LegalDocLink(
              label: l10n.openIssueOnGithub,
              icon: Icons.open_in_new,
              onPressed: () => openExternalLink(context, AppLinks.githubIssues),
            ),
          ],
        ),
      ),
    ];

    return LegalPageFrame(
      title: l10n.termsDocTitle,
      meta: l10n.termsDocLastUpdated,
      intro: l10n.termsDocIntro,
      maxWidth: 760,
      scrollController: _scrollController,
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
        const SizedBox(height: 22),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 2),
              child: Icon(
                Icons.info_outline,
                size: 17,
                color: LandingPalette.accent,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                l10n.termsDocIncompleteNote,
                style: LandingText.small.copyWith(
                  fontSize: 13,
                  height: 1.55,
                  color: LandingPalette.text.withValues(alpha: 0.7),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: LegalDocLink(
            label: l10n.landingFooterImpressum,
            icon: Icons.arrow_forward,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const ImpressumPage()),
            ),
          ),
        ),
        const SizedBox(height: 30),
        if (!LandingLayout.of(context).compact) ...[
          LegalContents(
            label: l10n.termsDocContents,
            onJump: (index) => _scrollTo(_keyFor(index)),
            sections: [for (final section in sections) section.title],
          ),
        ],
        for (var i = 0; i < sections.length; i++)
          LegalSectionView(
            key: _keyFor(i),
            title: sections[i].title,
            body: sections[i].body,
            footer: sections[i].footer,
          ),
        const SizedBox(height: 28),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: LegalDocLink(
            label: l10n.termsDocBackToTop,
            icon: Icons.arrow_upward,
            onPressed: _scrollToTop,
          ),
        ),
      ],
    );
  }
}

class _TermsSection {
  const _TermsSection(this.title, this.body, {this.footer});

  final String title;
  final String body;
  final Widget? footer;
}
