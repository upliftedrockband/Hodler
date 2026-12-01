import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// Public legal notice for the landing page.
///
/// The page is deliberately a quiet document rather than a marketing surface:
/// it uses the landing's dark world, one reading column, and states plainly
/// which operator details are still missing instead of inventing them.
class ImpressumPage extends StatelessWidget {
  const ImpressumPage({super.key});

  static const _contentMax = 720.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);

    return Theme(
      data: AppThemes.darkTheme.copyWith(
        scaffoldBackgroundColor: LandingPalette.bg,
      ),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: LandingPalette.bg,
          body: SafeArea(
            child: SelectionArea(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  layout.gutter,
                  layout.compact ? 16 : 24,
                  layout.gutter,
                  64,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: _contentMax),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: TextButton.icon(
                            onPressed: () => Navigator.maybePop(context),
                            icon: const Icon(Icons.arrow_back, size: 18),
                            label: const Text('Hodler'),
                            style: TextButton.styleFrom(
                              foregroundColor: LandingPalette.muted,
                              minimumSize: const Size(0, 44),
                              padding: const EdgeInsetsDirectional.only(
                                end: 12,
                              ),
                              textStyle: const TextStyle(
                                fontFamily: AppThemes.fontFamily,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: layout.compact ? 28 : 44),
                        Semantics(
                          header: true,
                          child: Text(
                            l10n.impressumTitle,
                            style: LandingText.h2(context),
                          ),
                        ),
                        const SizedBox(height: 18),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 600),
                          child: Text(
                            l10n.impressumIntro,
                            style: LandingText.lead(context).copyWith(
                              fontSize: layout.compact ? 15 : 16,
                              color: LandingPalette.text.withValues(
                                alpha: 0.72,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: layout.compact ? 30 : 40),
                        const LandingRule(),
                        _ImpressumEntry(
                          label: l10n.impressumOperatorLabel,
                          value: l10n.impressumOperatorPlaceholder,
                        ),
                        _ImpressumEntry(
                          label: l10n.impressumAddressLabel,
                          value: l10n.impressumAddressPlaceholder,
                        ),
                        _ImpressumEntry(
                          label: l10n.impressumContactLabel,
                          value: l10n.impressumContactPlaceholder,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ImpressumEntry extends StatelessWidget {
  const _ImpressumEntry({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: LandingPalette.hairline)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppThemes.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.3,
              color: LandingPalette.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: LandingText.body(
              context,
            ).copyWith(fontSize: 15, height: 1.5),
          ),
        ],
      ),
    );
  }
}
