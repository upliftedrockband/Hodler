import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The hero's example: a real capture of the app's portfolio value card, not a
/// redrawn one. The figures inside are the capture's own demo data, labelled
/// "Illustrative data" beside the card.
class PortfolioSnapshotCard extends StatelessWidget {
  const PortfolioSnapshotCard({super.key, required this.hidden});

  final bool hidden;

  // The capture is trimmed to the card itself (the app's own rounded border
  // is the frame), so the page does not draw a second border around it.
  static const _aspect = 807 / 798;
  static const _radius = 22.0;
  static const _asset =
      'docs/Screenshots/Hodler_PortfolioValueChart_Mobile.png';

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 430),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_radius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.55),
              blurRadius: 70,
              offset: const Offset(0, 28),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(_radius),
          child: AspectRatio(
            aspectRatio: _aspect,
            child: hidden
                ? const _HiddenPreview()
                : const LandingCapture(asset: _asset),
          ),
        ),
      ),
    );
  }
}

/// Portfolio dashboard preview for the first feature chapter: the real
/// dashboard capture inside the window chrome the rest of the page uses.
class DashboardPreviewCard extends StatelessWidget {
  const DashboardPreviewCard({super.key, required this.hidden});

  final bool hidden;

  static const _aspect = 1600 / 913;
  static const _asset = 'docs/Screenshots/Hodler_Dashboard_Desktop.png';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return _PreviewWindow(
      label: 'Hodler / ${l10n.portfolioTitle}',
      child: AspectRatio(
        aspectRatio: _aspect,
        child: hidden
            ? const _HiddenPreview()
            : const LandingCapture(
                asset: _asset,
                alignment: Alignment.topCenter,
              ),
      ),
    );
  }
}

/// Filterable ledger preview for the second feature chapter: the real
/// transactions capture in a phone frame, standing on a soft accent wash.
class LedgerPreviewCard extends StatelessWidget {
  const LedgerPreviewCard({super.key, required this.hidden});

  final bool hidden;

  static const _aspect = 872 / 1586;
  static const _asset = 'docs/Screenshots/Hodler_Transactions_Mobile.png';

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 0.92,
          colors: [
            LandingPalette.accent.withValues(alpha: 0.1),
            LandingPalette.accent.withValues(alpha: 0),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 300),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF141416),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: LandingPalette.hairlineStrong),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.6),
                    blurRadius: 44,
                    offset: const Offset(0, 24),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(23),
                child: AspectRatio(
                  aspectRatio: _aspect,
                  child: hidden
                      ? const _HiddenPreview()
                      : const LandingCapture(
                          asset: _asset,
                          alignment: Alignment.topCenter,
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

class _PreviewWindow extends StatelessWidget {
  const _PreviewWindow({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: LandingPalette.captureSurface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: LandingPalette.hairline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 64,
            offset: const Offset(0, 26),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: SizedBox(
              height: 38,
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    Padding(
                      padding: EdgeInsetsDirectional.only(end: i == 2 ? 0 : 5),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: LandingPalette.text.withValues(alpha: 0.22),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Center(
                      child: Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: LandingText.small.copyWith(
                            fontSize: 11,
                            color: LandingPalette.text.withValues(alpha: 0.55),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 14,
                    color: LandingPalette.text.withValues(alpha: 0.4),
                  ),
                ],
              ),
            ),
          ),
          const LandingRule(),
          child,
        ],
      ),
    );
  }
}

/// Stands in for a capture while privacy mode is on. The captures print
/// real-looking figures, so the app's six-dot rule has to reach them too.
class _HiddenPreview extends StatelessWidget {
  const _HiddenPreview();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: LandingPalette.surface,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline,
              size: 22,
              color: LandingPalette.text.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 8),
            Text(
              AppLocalizations.of(context)!.valuesHidden,
              textAlign: TextAlign.center,
              style: LandingText.small.copyWith(
                fontSize: 11,
                color: LandingPalette.text.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tax-free amount preview with a working privacy toggle and holding-period
/// selector. The numbers are illustrative; the interaction mirrors the app.
class TaxPreviewCard extends StatefulWidget {
  const TaxPreviewCard({
    super.key,
    required this.hidden,
    required this.onToggleHidden,
  });

  final bool hidden;
  final VoidCallback onToggleHidden;

  @override
  State<TaxPreviewCard> createState() => _TaxPreviewCardState();
}

class _TaxPreviewCardState extends State<TaxPreviewCard> {
  int _period = 1;

  static const _amounts = ['€ 74,208.65', '€ 12,840.20', '€ 0.00'];
  static const _percentages = ['100.0%', '17.3%', '0.0%'];
  static const _fills = [1.0, 0.173, 0.0];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final labels = [
      l10n.landingHoldingNone,
      l10n.landingHoldingOneYear,
      l10n.landingHoldingFiveYears,
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: LandingDecor.panel(radius: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.landingTaxFreeAmount.toUpperCase(),
                  style: LandingText.label.copyWith(
                    color: LandingPalette.text.withValues(alpha: 0.7),
                  ),
                ),
              ),
              IconButton(
                onPressed: widget.onToggleHidden,
                tooltip: l10n.landingPrivacyToggle,
                isSelected: widget.hidden,
                icon: const Icon(Icons.visibility_outlined, size: 18),
                selectedIcon: const Icon(
                  Icons.visibility_off_outlined,
                  size: 18,
                ),
                style: IconButton.styleFrom(
                  foregroundColor: LandingPalette.text,
                  minimumSize: const Size(44, 44),
                  maximumSize: const Size(44, 44),
                  side: const BorderSide(color: LandingPalette.hairlineStrong),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  overlayColor: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          AnimatedSwitcher(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: PrivacyText(
              _amounts[_period],
              key: ValueKey('amount-$_period-${widget.hidden}'),
              hidden: widget.hidden,
              textDirection: TextDirection.ltr,
              style: LandingText.mono(
                30,
                letterSpacing: -0.8,
                weight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 7),
          PrivacyText(
            '${_percentages[_period]} ${l10n.landingOfPortfolio}',
            hidden: widget.hidden,
            style: LandingText.small.copyWith(
              fontSize: 12,
              color: LandingPalette.text.withValues(alpha: 0.6),
            ),
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(100),
            child: SizedBox(
              height: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: Colors.white.withValues(alpha: 0.06)),
                  FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: widget.hidden ? 0 : _fills[_period],
                    child: Container(
                      decoration: BoxDecoration(
                        color: LandingPalette.accent,
                        borderRadius: BorderRadius.circular(100),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            l10n.landingHoldingPeriod.toUpperCase(),
            style: LandingText.label.copyWith(
              color: LandingPalette.text.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: List.generate(labels.length, (index) {
              final selected = index == _period;
              return _PeriodButton(
                label: labels[index],
                selected: selected,
                onPressed: () => setState(() => _period = index),
              );
            }),
          ),
          const SizedBox(height: 22),
          const LandingRule(),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.touch_app_outlined,
                size: 15,
                color: LandingPalette.accent,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.landingPrivacyDemo,
                  style: LandingText.small.copyWith(fontSize: 11.5),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PeriodButton extends StatelessWidget {
  const _PeriodButton({
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? LandingPalette.accent : Colors.transparent,
        borderRadius: BorderRadius.circular(100),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(100),
          child: Container(
            constraints: const BoxConstraints(minHeight: 42),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                color: selected
                    ? LandingPalette.accent
                    : LandingPalette.hairlineStrong,
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontFamily: AppThemes.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w600,
                height: 1.2,
                color: selected
                    ? LandingPalette.accentInk
                    : LandingPalette.text,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
