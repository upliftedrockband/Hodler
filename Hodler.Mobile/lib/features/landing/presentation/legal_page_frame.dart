import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';

/// Shared frame for the landing page's public legal documents.
///
/// A legal page is a quiet reading surface, not a marketing chapter: the
/// landing's dark world stays, but the page drops the nav, the glow washes and
/// the calls to action. One reading column, generous leading and selectable
/// text are the whole design. The same frame carries the Impressum and the
/// privacy policy so the two documents never drift apart visually.
class LegalPageFrame extends StatelessWidget {
  const LegalPageFrame({
    super.key,
    required this.title,
    required this.intro,
    required this.children,
    this.meta,
    this.scrollController,
    this.maxWidth = 760,
  });

  final String title;
  final String intro;

  /// A quiet line under the title, e.g. the version date of a policy.
  final String? meta;
  final ScrollController? scrollController;
  final double maxWidth;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final layout = LandingLayout.of(context);
    final meta = this.meta;

    return Theme(
      data: AppThemes.darkTheme.copyWith(
        scaffoldBackgroundColor: LandingPalette.bg,
        // Legal text is read and quoted; the selection must belong to the
        // landing palette rather than to the default blue.
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: LandingPalette.accent,
          selectionColor: LandingPalette.accent.withValues(alpha: 0.32),
          selectionHandleColor: LandingPalette.accent,
        ),
      ),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Scaffold(
          backgroundColor: LandingPalette.bg,
          body: SafeArea(
            child: SelectionArea(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: EdgeInsets.fromLTRB(
                  layout.gutter,
                  layout.compact ? 16 : 24,
                  layout.gutter,
                  72,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: maxWidth),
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
                          child: Text(title, style: LandingText.h2(context)),
                        ),
                        if (meta != null) ...[
                          const SizedBox(height: 14),
                          Text(
                            meta,
                            style: LandingText.mono(
                              11.5,
                              color: LandingPalette.muted,
                              weight: FontWeight.w500,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 620),
                          child: Text(
                            intro,
                            style: LandingText.lead(context).copyWith(
                              fontSize: layout.compact ? 15 : 16,
                              color: LandingPalette.text.withValues(
                                alpha: 0.74,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: layout.compact ? 30 : 44),
                        ...children,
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

/// A label/value row for facts a reader scans rather than reads: the
/// controller of the instance, its postal address and its contact route.
class LegalFactRow extends StatelessWidget {
  const LegalFactRow({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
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
              fontSize: 13,
              fontWeight: FontWeight.w600,
              height: 1.3,
              letterSpacing: 0.2,
              color: LandingPalette.muted,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: LandingText.body(
              context,
            ).copyWith(fontSize: 15, height: 1.5, color: LandingPalette.text),
          ),
        ],
      ),
    );
  }
}
