import 'package:flutter/material.dart';
import 'package:hodler/core/constants/app_links.dart';
import 'package:hodler/core/utils/link_launcher.dart';
import 'package:hodler/features/landing/presentation/impressum_page.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/features/landing/presentation/legal_document.dart';
import 'package:hodler/features/landing/presentation/legal_page_frame.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The public GDPR privacy policy of the landing page.
///
/// It is a Read surface: the visitor has to find a specific answer, so the
/// document opens with a contents rail, states the controller and the
/// incomplete operator details before any prose, and then walks the GDPR
/// points in the order a reader expects: what is processed, why, who receives
/// it, how long it stays, and which rights exist.
///
/// The text lives in the ARB files. Keeping one source per locale means the
/// German Datenschutzerklärung can be proof-read as prose instead of being
/// assembled from fragments at runtime.
class LandingPrivacyPolicyPage extends StatefulWidget {
  const LandingPrivacyPolicyPage({super.key});

  @override
  State<LandingPrivacyPolicyPage> createState() =>
      _LandingPrivacyPolicyPageState();
}

class _LandingPrivacyPolicyPageState extends State<LandingPrivacyPolicyPage> {
  final _scrollController = ScrollController();

  /// One anchor per section, created on first use. Keeping them in a map means
  /// adding or removing a section can never desynchronise the contents rail
  /// from the document's keys.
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

    final sections = <_PolicySection>[
      _PolicySection(l10n.privacyDocScopeTitle, l10n.privacyDocScopeBody),
      _PolicySection(l10n.privacyDocWebsiteTitle, l10n.privacyDocWebsiteBody),
      _PolicySection(l10n.privacyDocStorageTitle, l10n.privacyDocStorageBody),
      _PolicySection(l10n.privacyDocAccountTitle, l10n.privacyDocAccountBody),
      _PolicySection(
        l10n.privacyDocPortfolioTitle,
        l10n.privacyDocPortfolioBody,
      ),
      _PolicySection(
        l10n.privacyDocRecipientsTitle,
        l10n.privacyDocRecipientsBody,
      ),
      _PolicySection(
        l10n.privacyDocTransfersTitle,
        l10n.privacyDocTransfersBody,
      ),
      _PolicySection(
        l10n.privacyDocRetentionTitle,
        l10n.privacyDocRetentionBody,
      ),
      _PolicySection(l10n.privacyDocSecurityTitle, l10n.privacyDocSecurityBody),
      _PolicySection(l10n.privacyDocRightsTitle, l10n.privacyDocRightsBody),
      _PolicySection(l10n.privacyDocObjectTitle, l10n.privacyDocObjectBody),
      _PolicySection(
        l10n.privacyDocAutomatedTitle,
        l10n.privacyDocAutomatedBody,
      ),
      _PolicySection(
        l10n.privacyDocProvisionTitle,
        l10n.privacyDocProvisionBody,
      ),
      _PolicySection(l10n.privacyDocChangesTitle, l10n.privacyDocChangesBody),
      _PolicySection(l10n.privacyDocContactTitle, l10n.privacyDocContactBody),
    ];

    return LegalPageFrame(
      title: l10n.privacyDocTitle,
      meta: l10n.privacyDocLastUpdated,
      intro: l10n.privacyDocIntro,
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
                l10n.privacyDocIncompleteNote,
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
            label: l10n.privacyDocContents,
            onJump: (index) => _scrollTo(_keyFor(index)),
            sections: [for (final section in sections) section.title],
          ),
        ],
        for (var i = 0; i < sections.length; i++)
          LegalSectionView(
            key: _keyFor(i),
            title: sections[i].title,
            body: sections[i].body,
            footer: i == sections.length - 1
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: LegalDocLink(
                      label: l10n.openIssueOnGithub,
                      icon: Icons.open_in_new,
                      onPressed: () =>
                          openExternalLink(context, AppLinks.githubIssues),
                    ),
                  )
                : null,
          ),
        const SizedBox(height: 28),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: LegalDocLink(
            label: l10n.privacyDocBackToTop,
            icon: Icons.arrow_upward,
            onPressed: _scrollToTop,
          ),
        ),
      ],
    );
  }
}

class _PolicySection {
  const _PolicySection(this.title, this.body);

  final String title;
  final String body;
}
