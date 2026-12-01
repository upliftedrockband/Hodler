import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';
import 'package:hodler/core/widgets/hodler_logo.dart';
import 'package:hodler/core/widgets/privacy.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The landing's cross-platform chapter: one illustrative portfolio rendered
/// three times, at the widths the app actually adapts to.
///
/// The previews are not screenshots. Each device carries the same synthetic
/// figures from the hero and features, laid out the way the app reflows them,
/// so the section proves the claim instead of just making it. The whole stage
/// stays out of the semantics tree and is announced as one image; the copy and
/// its "Illustrative data" note carry the meaning.
class EverywhereSection extends StatelessWidget {
  const EverywhereSection({super.key, required this.hidden});

  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final layout = LandingLayout.of(context);

    final title = Semantics(
      header: true,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '${l10n.landingEverywhereTitleLead}\n'),
            TextSpan(
              text: l10n.landingEverywhereTitleAccent,
              style: LandingText.h2(context).copyWith(
                color: LandingPalette.accent,
              ),
            ),
          ],
        ),
        style: LandingText.h2(context),
      ),
    );

    final support = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Text(
            l10n.landingEverywhereBody,
            style: LandingText.lead(context),
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 22,
          runSpacing: 10,
          children: [
            _PlatformTag(
              icon: Icons.language,
              label: l10n.landingEverywhereWeb,
            ),
            _PlatformTag(
              icon: Icons.android,
              label: l10n.landingEverywhereAndroid,
            ),
          ],
        ),
      ],
    );

    return Container(
      padding: EdgeInsets.only(top: layout.sectionGapTight),
      decoration: BoxDecoration(border: LandingDecor.topHairline),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (layout.wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  flex: 6,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: title,
                  ),
                ),
                const SizedBox(width: 48),
                Expanded(flex: 4, child: support),
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                title,
                const SizedBox(height: 18),
                support,
              ],
            ),
          SizedBox(height: layout.wide ? 44 : 32),
          SamePortfolioStage(hidden: hidden),
        ],
      ),
    );
  }
}

class _PlatformTag extends StatelessWidget {
  const _PlatformTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: LandingPalette.accent),
        const SizedBox(width: 7),
        Text(
          label,
          style: LandingText.small.copyWith(
            fontSize: 12.5,
            color: LandingPalette.text.withValues(alpha: 0.8),
          ),
        ),
      ],
    );
  }
}

/// Chooses the stage composition from the width it is given, never from the
/// page's compact/wide flags alone: the three devices stop reading at roughly
/// the same width where the page itself would reflow a card.
class SamePortfolioStage extends StatelessWidget {
  const SamePortfolioStage({super.key, required this.hidden});

  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Semantics(
      image: true,
      label: l10n.landingEverywhereAlt,
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            final Widget stage;
            if (width >= 1180) {
              stage = _TrioStage(hidden: hidden);
            } else if (width >= 760) {
              stage = _PairStage(hidden: hidden);
            } else {
              stage = _CompactStage(hidden: hidden);
            }

            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: const Alignment(0, 0.96),
                  radius: 0.92,
                  colors: [
                    LandingPalette.accent.withValues(alpha: 0.13),
                    LandingPalette.accent.withValues(alpha: 0),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 4),
                child: stage,
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TrioStage extends StatelessWidget {
  const _TrioStage({required this.hidden});

  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 20.0;
        final available = constraints.maxWidth - gap * 2;
        final desktopWidth = available * 0.565;
        final tabletWidth = available * 0.265;

        return Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              width: desktopWidth,
              child: _DeviceFrame(
                kind: _DeviceKind.desktop,
                child: _MiniDesktopScreen(hidden: hidden),
              ),
            ),
            const SizedBox(width: gap),
            SizedBox(
              width: tabletWidth,
              child: _DeviceFrame(
                kind: _DeviceKind.tablet,
                child: _MiniTabletScreen(hidden: hidden),
              ),
            ),
            const SizedBox(width: gap),
            Expanded(
              child: _DeviceFrame(
                kind: _DeviceKind.phone,
                child: _MiniPhoneScreen(hidden: hidden),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PairStage extends StatelessWidget {
  const _PairStage({required this.hidden});

  final bool hidden;

  static const _desktopWidth = 640.0;
  static const _phoneWidth = 216.0;
  static const _gap = 32.0;
  static const _height = 452.0;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.bottomCenter,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            SizedBox(
              width: _desktopWidth,
              child: _DeviceFrame(
                kind: _DeviceKind.desktop,
                child: _MiniDesktopScreen(hidden: hidden),
              ),
            ),
            const SizedBox(width: _gap),
            SizedBox(
              width: _phoneWidth,
              child: _DeviceFrame(
                kind: _DeviceKind.phone,
                child: _MiniPhoneScreen(hidden: hidden),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Below tablet width the desktop frame keeps the full measure and the phone
/// overlaps its lower half, so both screens stay large enough to read instead
/// of shrinking the trio into thumbnails.
class _CompactStage extends StatelessWidget {
  const _CompactStage({required this.hidden});

  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final desktopHeight = (width - 20) / 1.6 + 20 + 19;
        final phoneWidth = math.min(width * 0.55, 210.0);

        return SizedBox(
          height: desktopHeight * 0.48 + phoneWidth / 0.486,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              PositionedDirectional(
                top: 0,
                start: 0,
                width: width,
                child: _DeviceFrame(
                  kind: _DeviceKind.desktop,
                  child: _MiniDesktopScreen(hidden: hidden),
                ),
              ),
              PositionedDirectional(
                bottom: 0,
                end: 0,
                width: phoneWidth,
                child: _DeviceFrame(
                  kind: _DeviceKind.phone,
                  child: _MiniPhoneScreen(hidden: hidden),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

enum _DeviceKind { desktop, tablet, phone }

class _DeviceSpec {
  const _DeviceSpec({
    required this.bezel,
    required this.radius,
    required this.screenRadius,
    required this.aspectRatio,
    required this.punchHole,
    required this.stand,
  });

  final double bezel;
  final double radius;
  final double screenRadius;
  final double aspectRatio;
  final bool punchHole;
  final bool stand;
}

const _specs = {
  _DeviceKind.desktop: _DeviceSpec(
    bezel: 10,
    radius: 16,
    screenRadius: 8,
    aspectRatio: 1.6,
    punchHole: false,
    stand: true,
  ),
  _DeviceKind.tablet: _DeviceSpec(
    bezel: 10,
    radius: 22,
    screenRadius: 14,
    aspectRatio: 0.78,
    punchHole: true,
    stand: false,
  ),
  _DeviceKind.phone: _DeviceSpec(
    bezel: 6,
    radius: 26,
    screenRadius: 21,
    aspectRatio: 0.486,
    punchHole: true,
    stand: false,
  ),
};

class _DeviceFrame extends StatelessWidget {
  const _DeviceFrame({required this.kind, required this.child});

  final _DeviceKind kind;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final spec = _specs[kind]!;
    final frame = Container(
      padding: EdgeInsets.all(spec.bezel),
      decoration: BoxDecoration(
        color: const Color(0xFF141416),
        borderRadius: BorderRadius.circular(spec.radius),
        border: Border.all(color: LandingPalette.hairlineStrong),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 40,
            offset: const Offset(0, 22),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(spec.screenRadius),
        child: AspectRatio(
          aspectRatio: spec.aspectRatio,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(color: LandingPalette.bg, child: child),
              // A single, low sheen: the frames are matte hardware, and the
              // glass only shows at the top edge.
              const IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.centerRight,
                      stops: [0, 0.26, 1],
                      colors: [
                        Color(0x0AFFFFFF),
                        Colors.transparent,
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(spec.screenRadius),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.06),
                      ),
                    ),
                  ),
                ),
              ),
              if (spec.punchHole)
                Positioned(
                  top: kind == _DeviceKind.phone ? 8 : 6,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      width: kind == _DeviceKind.phone ? 4 : 3,
                      height: kind == _DeviceKind.phone ? 4 : 3,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.black,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.12),
                          width: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    if (!spec.stand) return frame;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        frame,
        Container(width: 10, height: 12, color: const Color(0xFF17171A)),
        Container(
          width: 74,
          height: 7,
          decoration: BoxDecoration(
            color: const Color(0xFF1B1B1E),
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: LandingPalette.hairline),
          ),
        ),
      ],
    );
  }
}

/// The same synthetic ledger as the hero and feature previews. Every device
/// repeats these figures; that repetition is the argument.
class _Figures {
  const _Figures._();

  static const btc = '0.84213000 BTC';
  static const btcShort = '0.84213 BTC';
  static const fiat = '€ 74,208.65';
  static const ytd = '4.2%';
  static const avgCost = '€ 61,204';
  static const netInvested = '€ 51,438';
  static const taxFree = '€ 12,840';
  static const btcPrice = '€ 88,132';
  static const years = ['2021', '2022', '2023', '2024', '2025'];
  static const values = [42900.0, -21300.0, 31700.0, 58200.0, 13004.0];
}

class _MiniDesktopScreen extends StatelessWidget {
  const _MiniDesktopScreen({required this.hidden});

  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FittedBox(
      key: const Key('everywhere-desktop-screen'),
      fit: BoxFit.contain,
      child: SizedBox(
        width: 720,
        height: 450,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF101012), LandingPalette.bg],
              stops: [0, 0.6],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MiniTopBar(
                  logoSize: 14,
                  labelSize: 8,
                  showEye: false,
                  hidden: hidden,
                ),
                const SizedBox(height: 14),
                _MiniEyebrow(l10n.overview),
                const SizedBox(height: 3),
                Text(
                  l10n.portfolioTitle,
                  style: _miniTitle(24, weight: FontWeight.w700),
                ),
                const SizedBox(height: 14),
                _MiniMetricRow(
                  labelSize: 7.4,
                  valueSize: 14.5,
                  hidden: hidden,
                  cells: [
                    (l10n.balance, _Figures.btcShort),
                    (l10n.totalValue, _Figures.fiat),
                    (l10n.btcPrice, _Figures.btcPrice),
                    (l10n.avgBtcPrice, _Figures.avgCost),
                    (l10n.netInvested, _Figures.netInvested),
                    (l10n.taxFreeAmount, _Figures.taxFree),
                  ],
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 2,
                        child: _MiniChartCard(
                          hidden: hidden,
                          titleSize: 9,
                          yearSize: 6.8,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        flex: 1,
                        child: _MiniLedgerCard(
                          hidden: hidden,
                          rows: 3,
                          titleSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniTabletScreen extends StatelessWidget {
  const _MiniTabletScreen({required this.hidden});

  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FittedBox(
      key: const Key('everywhere-tablet-screen'),
      fit: BoxFit.contain,
      child: SizedBox(
        width: 420,
        height: 538,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF101012), LandingPalette.bg],
              stops: [0, 0.6],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MiniTopBar(
                  logoSize: 13,
                  labelSize: 7.5,
                  showEye: false,
                  hidden: hidden,
                ),
                const SizedBox(height: 16),
                _MiniEyebrow(l10n.overview),
                const SizedBox(height: 2),
                Text(
                  l10n.portfolioTitle,
                  style: _miniTitle(19, weight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: PrivacyText(
                        _Figures.btc,
                        hidden: hidden,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: LandingText.mono(
                          22,
                          weight: FontWeight.w500,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (!hidden)
                      _MiniGainPill(
                        label: '${_Figures.ytd} ${l10n.landingYtd}',
                        size: 7,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                PrivacyText(
                  _Figures.fiat,
                  hidden: hidden,
                  textDirection: TextDirection.ltr,
                  style: LandingText.small.copyWith(fontSize: 11.5),
                ),
                const SizedBox(height: 14),
                _MiniMetricGrid(
                  hidden: hidden,
                  labelSize: 7,
                  valueSize: 11.5,
                  rows: [
                    [
                      (l10n.balance, _Figures.btcShort),
                      (l10n.totalValue, _Figures.fiat),
                      (l10n.btcPrice, _Figures.btcPrice),
                    ],
                    [
                      (l10n.avgBtcPrice, _Figures.avgCost),
                      (l10n.netInvested, _Figures.netInvested),
                      (l10n.taxFreeAmount, _Figures.taxFree),
                    ],
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _MiniChartCard(
                    hidden: hidden,
                    titleSize: 8.5,
                    yearSize: 6.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniPhoneScreen extends StatelessWidget {
  const _MiniPhoneScreen({required this.hidden});

  final bool hidden;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return FittedBox(
      key: const Key('everywhere-phone-screen'),
      fit: BoxFit.contain,
      child: SizedBox(
        width: 230,
        height: 473,
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF101012), LandingPalette.bg],
              stops: [0, 0.6],
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(13, 15, 13, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MiniTopBar(
                  logoSize: 12,
                  labelSize: 7,
                  showEye: true,
                  hidden: hidden,
                ),
                const SizedBox(height: 15),
                Text(
                  l10n.portfolioTitle,
                  style: _miniTitle(16, weight: FontWeight.w700),
                ),
                const SizedBox(height: 9),
                PrivacyText(
                  _Figures.btc,
                  hidden: hidden,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textDirection: TextDirection.ltr,
                  style: LandingText.mono(
                    21,
                    weight: FontWeight.w500,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Flexible(
                      child: PrivacyText(
                        _Figures.fiat,
                        hidden: hidden,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: TextDirection.ltr,
                        style: LandingText.small.copyWith(fontSize: 10.5),
                      ),
                    ),
                    if (!hidden) ...[
                      const SizedBox(width: 7),
                      _MiniGainPill(
                        label: '${_Figures.ytd} ${l10n.landingYtd}',
                        size: 6.5,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 13),
                _MiniMetricGrid(
                  hidden: hidden,
                  labelSize: 6.5,
                  valueSize: 10.5,
                  rows: [
                    [
                      (l10n.totalValue, _Figures.fiat),
                      (l10n.avgBtcPrice, _Figures.avgCost),
                    ],
                    [
                      (l10n.netInvested, _Figures.netInvested),
                      (l10n.taxFreeAmount, _Figures.taxFree),
                    ],
                  ],
                ),
                const SizedBox(height: 11),
                Expanded(
                  child: _MiniChartCard(
                    hidden: hidden,
                    titleSize: 8,
                    yearSize: 6,
                  ),
                ),
                const SizedBox(height: 9),
                const LandingRule(),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(
                      Icons.visibility_outlined,
                      size: 8,
                      color: LandingPalette.muted,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        l10n.watchOnly,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: LandingText.small.copyWith(fontSize: 6.8),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      width: 3,
                      height: 3,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: LandingPalette.positive,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      l10n.synced,
                      style: LandingText.small.copyWith(fontSize: 6.8),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

TextStyle _miniTitle(double size, {FontWeight weight = FontWeight.w600}) {
  return TextStyle(
    fontFamily: AppThemes.fontFamily,
    fontSize: size,
    fontWeight: weight,
    height: 1.12,
    letterSpacing: -size * 0.02,
    color: LandingPalette.text,
  );
}

TextStyle _miniEyebrowStyle(double size) {
  return LandingText.label.copyWith(
    fontSize: size,
    letterSpacing: size * 0.09,
    color: LandingPalette.muted.withValues(alpha: 0.8),
  );
}

class _MiniEyebrow extends StatelessWidget {
  const _MiniEyebrow(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(label.toUpperCase(), style: _miniEyebrowStyle(7));
  }
}

class _MiniTopBar extends StatelessWidget {
  const _MiniTopBar({
    required this.logoSize,
    required this.labelSize,
    required this.showEye,
    required this.hidden,
  });

  final double logoSize;
  final double labelSize;
  final bool showEye;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        HodlerLogoMark(size: logoSize),
        SizedBox(width: logoSize * 0.4),
        Text(
          'HODLER',
          style: LandingText.mono(
            labelSize,
            weight: FontWeight.w600,
            letterSpacing: labelSize * 0.18,
            color: LandingPalette.text.withValues(alpha: 0.86),
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(100),
            border: Border.all(color: LandingPalette.hairlineStrong),
          ),
          child: Text(
            'EUR',
            textDirection: TextDirection.ltr,
            style: LandingText.mono(
              labelSize * 0.85,
              weight: FontWeight.w600,
              color: LandingPalette.text.withValues(alpha: 0.8),
            ),
          ),
        ),
        if (showEye) ...[
          const SizedBox(width: 7),
          Icon(
            hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            size: labelSize * 1.7,
            color: LandingPalette.muted,
          ),
        ],
      ],
    );
  }
}

class _MiniGainPill extends StatelessWidget {
  const _MiniGainPill({required this.label, required this.size});

  final String label;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size * 0.65,
        vertical: size * 0.3,
      ),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(100),
        border: Border.all(
          color: LandingPalette.positive.withValues(alpha: 0.35),
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppThemes.fontFamily,
            fontSize: size,
            fontWeight: FontWeight.w600,
            height: 1.2,
            color: LandingPalette.positive,
          ),
        ),
      ),
    );
  }
}

class _MiniMetricRow extends StatelessWidget {
  const _MiniMetricRow({
    required this.cells,
    required this.labelSize,
    required this.valueSize,
    required this.hidden,
  });

  final List<(String, String)> cells;
  final double labelSize;
  final double valueSize;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < cells.length; i++) ...[
          if (i > 0)
            Container(
              width: 1,
              height: valueSize + labelSize + 6,
              margin: const EdgeInsets.symmetric(horizontal: 9),
              color: LandingPalette.hairline,
            ),
          Expanded(
            child: _MiniMetricCell(
              label: cells[i].$1,
              value: cells[i].$2,
              labelSize: labelSize,
              valueSize: valueSize,
              hidden: hidden,
            ),
          ),
        ],
      ],
    );
  }
}

class _MiniMetricGrid extends StatelessWidget {
  const _MiniMetricGrid({
    required this.rows,
    required this.labelSize,
    required this.valueSize,
    required this.hidden,
  });

  final List<List<(String, String)>> rows;
  final double labelSize;
  final double valueSize;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: LandingPalette.hairline),
        color: Colors.white.withValues(alpha: 0.028),
      ),
      child: Column(
        children: [
          for (var r = 0; r < rows.length; r++) ...[
            if (r > 0) const LandingRule(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < rows[r].length; i++) ...[
                    if (i > 0)
                      Container(
                        width: 1,
                        height: valueSize + labelSize + 6,
                        margin: const EdgeInsets.symmetric(horizontal: 7),
                        color: LandingPalette.hairline,
                      ),
                    Expanded(
                      child: _MiniMetricCell(
                        label: rows[r][i].$1,
                        value: rows[r][i].$2,
                        labelSize: labelSize,
                        valueSize: valueSize,
                        hidden: hidden,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MiniMetricCell extends StatelessWidget {
  const _MiniMetricCell({
    required this.label,
    required this.value,
    required this.labelSize,
    required this.valueSize,
    required this.hidden,
  });

  final String label;
  final String value;
  final double labelSize;
  final double valueSize;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: _miniEyebrowStyle(labelSize),
        ),
        const SizedBox(height: 4),
        PrivacyText(
          value,
          hidden: hidden,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: TextDirection.ltr,
          style: LandingText.mono(
            valueSize,
            weight: FontWeight.w500,
            letterSpacing: -0.2,
          ),
        ),
      ],
    );
  }
}

class _MiniChartCard extends StatelessWidget {
  const _MiniChartCard({
    required this.hidden,
    required this.titleSize,
    required this.yearSize,
  });

  final bool hidden;
  final double titleSize;
  final double yearSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
      decoration: _miniCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.yearlyPerformance, style: _miniTitle(titleSize)),
          const SizedBox(height: 7),
          Expanded(
            child: hidden
                ? _MiniHiddenChart(labelSize: yearSize)
                : Directionality(
                    textDirection: TextDirection.ltr,
                    child: CustomPaint(
                      painter: _MiniBarsPainter(),
                      child: const SizedBox.expand(),
                    ),
                  ),
          ),
          const SizedBox(height: 5),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                for (final year in _Figures.years)
                  Expanded(
                    child: Text(
                      year,
                      textAlign: TextAlign.center,
                      style: LandingText.small.copyWith(fontSize: yearSize),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniHiddenChart extends StatelessWidget {
  const _MiniHiddenChart({required this.labelSize});

  final double labelSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.lock_outline,
            size: labelSize * 1.7,
            color: LandingPalette.muted,
          ),
          const SizedBox(height: 3),
          Text(
            l10n.valuesHidden,
            textAlign: TextAlign.center,
            style: LandingText.small.copyWith(fontSize: labelSize),
          ),
        ],
      ),
    );
  }
}

class _MiniLedgerCard extends StatelessWidget {
  const _MiniLedgerCard({
    required this.hidden,
    required this.rows,
    required this.titleSize,
  });

  final bool hidden;
  final int rows;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final entries = [
      (
        Icons.south_west,
        LandingPalette.positive,
        '${l10n.buy} · Kraken',
        '+€ 1,024.80',
      ),
      (
        Icons.north_east,
        LandingPalette.negative,
        '${l10n.sell} · ${l10n.manual}',
        '−€ 328.10',
      ),
      (
        Icons.call_received,
        LandingPalette.muted,
        '${l10n.received} · Coldcard',
        '+0.2500 BTC',
      ),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 10, 8),
      decoration: _miniCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.transactions, style: _miniTitle(titleSize)),
          const SizedBox(height: 7),
          for (var i = 0; i < rows && i < entries.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 7),
              child: Row(
                children: [
                  Container(
                    width: 13,
                    height: 13,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.045),
                      border: Border.all(color: LandingPalette.hairline),
                    ),
                    child: Icon(entries[i].$1, size: 7, color: entries[i].$2),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      entries[i].$3,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LandingText.small.copyWith(
                        fontSize: 7,
                        fontWeight: FontWeight.w600,
                        color: LandingPalette.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  PrivacyText(
                    entries[i].$4,
                    hidden: hidden,
                    textDirection: TextDirection.ltr,
                    style: LandingText.mono(6.8),
                  ),
                ],
              ),
            ),
          const Spacer(),
          const LandingRule(),
          const SizedBox(height: 6),
          Row(
            children: [
              Text(
                l10n.viewLedger,
                style: LandingText.small.copyWith(
                  fontSize: 7,
                  fontWeight: FontWeight.w600,
                  color: LandingPalette.accent,
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.arrow_forward,
                size: 8,
                color: LandingPalette.accent,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

BoxDecoration _miniCardDecoration() {
  return BoxDecoration(
    color: Colors.white.withValues(alpha: 0.032),
    borderRadius: BorderRadius.circular(9),
    border: Border.all(color: LandingPalette.hairline),
  );
}

class _MiniBarsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final topInset = size.height * 0.1;
    final chartHeight = size.height - topInset;
    final zeroY = topInset + chartHeight * 0.68;
    final positiveHeight = chartHeight * 0.6;
    final negativeHeight = chartHeight * 0.2;
    final maxPositive = _Figures.values.reduce(math.max);
    final maxNegative = _Figures.values
        .where((value) => value < 0)
        .fold<double>(0, (max, value) => math.max(max, -value));
    final slot = size.width / _Figures.values.length;
    final barWidth = slot * 0.46;

    canvas.drawLine(
      Offset(0, zeroY),
      Offset(size.width, zeroY),
      Paint()
        ..color = LandingPalette.hairline
        ..strokeWidth = 1,
    );

    for (var i = 0; i < _Figures.values.length; i++) {
      final value = _Figures.values[i];
      final positive = value >= 0;
      final ratio = positive
          ? (maxPositive == 0 ? 0 : value / maxPositive)
          : (maxNegative == 0 ? 0 : -value / maxNegative);
      final barHeight =
          (positive ? positiveHeight : negativeHeight) * ratio;
      final top = positive ? zeroY - barHeight : zeroY;
      final centerX = slot * i + slot / 2;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(centerX - barWidth / 2, top, barWidth, barHeight),
        const Radius.circular(2),
      );
      canvas.drawRRect(
        rect,
        Paint()
          ..color = positive
              ? LandingPalette.positive.withValues(alpha: 0.85)
              : LandingPalette.negative.withValues(alpha: 0.8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MiniBarsPainter oldDelegate) => false;
}
