import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hodler/features/landing/presentation/landing_style.dart';
import 'package:hodler/l10n/app_localizations.dart';

/// The landing's cross-platform chapter: one real portfolio screenshot on a
/// laptop, a tablet and a phone, composed the way the app actually reflows.
///
/// The captures are the app's own screens (assets/images/screenshots), not redrawn
/// previews, so the section proves the claim instead of illustrating it. The
/// whole stage stays out of the semantics tree and is announced as one image.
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
              style: LandingText.h2(
                context,
              ).copyWith(color: LandingPalette.accent),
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
              children: [title, const SizedBox(height: 18), support],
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

/// The device lineup. The screens settle into their overlap once, when the
/// section first comes into view, and the two smaller screens lift off the
/// laptop under the pointer. Both are locked out by reduce motion.
class SamePortfolioStage extends StatefulWidget {
  const SamePortfolioStage({super.key, required this.hidden});

  final bool hidden;

  @override
  State<SamePortfolioStage> createState() => _SamePortfolioStageState();
}

class _SamePortfolioStageState extends State<SamePortfolioStage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 980),
  );

  bool _reduceMotion = false;
  bool _revealed = false;
  bool _hovered = false;
  ScrollPosition? _position;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _armReveal());
  }

  @override
  void didChangeMetrics() {
    // A resize can bring the stage into view without a scroll event.
    if (_revealed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkReveal());
  }

  void _armReveal() {
    if (!mounted) return;
    _reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_reduceMotion) {
      _revealed = true;
      _entrance.value = 1;
      return;
    }
    final position = Scrollable.maybeOf(context)?.position;
    _position = position;
    position?.addListener(_checkReveal);
    _checkReveal();
  }

  void _checkReveal() {
    if (_revealed || !mounted) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final viewport = MediaQuery.maybeOf(context)?.size.height ?? 700;
    if (box.localToGlobal(Offset.zero).dy > viewport * 0.86) return;
    _revealed = true;
    _position?.removeListener(_checkReveal);
    _entrance.forward();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _position?.removeListener(_checkReveal);
    _entrance.dispose();
    super.dispose();
  }

  void _setHovered(bool value) {
    if (_reduceMotion || value == _hovered) return;
    setState(() => _hovered = value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Semantics(
      image: true,
      label: l10n.landingEverywhereAlt,
      child: ExcludeSemantics(
        child: MouseRegion(
          onEnter: (_) => _setHovered(true),
          onExit: (_) => _setHovered(false),
          child: Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 18),
            child: _Lineup(
              entrance: _entrance,
              hovered: _hovered,
              hidden: widget.hidden,
            ),
          ),
        ),
      ),
    );
  }
}

class _Lineup extends StatelessWidget {
  const _Lineup({
    required this.entrance,
    required this.hovered,
    required this.hidden,
  });

  final Animation<double> entrance;
  final bool hovered;
  final bool hidden;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final track = constraints.maxWidth;
        if (track >= 900) return _trio(track);
        return _pair(track);
      },
    );
  }

  /// The stage's accent pool.
  ///
  /// It is painted as a radial wash whose alpha reaches zero on its own edge,
  /// then squashed into a wide ellipse. Both ends fade out, so no box edge can
  /// cut the wash into a visible rectangle, and it stays inside the stage so
  /// the clipped sections above and below never trim it either.
  static Widget _pool({
    required double track,
    required double stageHeight,
  }) {
    final size = stageHeight;
    final scaleX = math.min(2.0, track / size);
    return PositionedDirectional(
      start: 0,
      end: 0,
      bottom: 0,
      height: size,
      child: IgnorePointer(
        child: Transform.scale(
          scaleX: scaleX,
          scaleY: 0.45,
          alignment: Alignment.bottomCenter,
          child: DecoratedBox(
            decoration: LandingDecor.glow(alpha: 0.2),
          ),
        ),
      ),
    );
  }

  Widget _trio(double track) {
    final laptopWidth = track * 0.79;
    final laptopHeight = _Laptop.heightFor(laptopWidth);
    final tabletWidth = track * 0.268;
    final tabletHeight = tabletWidth / _DashboardTablet.aspect;
    final phoneWidth = track * 0.135;
    final phoneHeight = phoneWidth / _DashboardPhone.aspect;

    // The stacked screens hang slightly below the laptop so the lineup reads
    // as one object, not three aligned boxes.
    final stageHeight = math.max(
      laptopHeight * 1.08,
      math.max(22 + tabletHeight, phoneHeight),
    );

    return SizedBox(
      height: stageHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _pool(track: track, stageHeight: stageHeight),
          PositionedDirectional(
            top: 0,
            start: 0,
            width: laptopWidth,
            child: _Entrance(
              animation: entrance,
              interval: const Interval(0, 0.56, curve: Curves.easeOutCubic),
              rise: 26,
              child: _Laptop(
                key: const Key('everywhere-desktop-screen'),
                width: laptopWidth,
                hidden: hidden,
              ),
            ),
          ),
          PositionedDirectional(
            end: track * 0.085,
            bottom: 22,
            width: tabletWidth,
            child: _Entrance(
              animation: entrance,
              interval: const Interval(0.16, 0.74, curve: Curves.easeOutCubic),
              rise: 34,
              settleRotation: 0.05,
              child: _HoverLift(
                hovered: hovered,
                lift: 10,
                rotate: -0.035,
                child: Transform.rotate(
                  angle: 3 * math.pi / 180,
                  child: _DashboardTablet(
                    key: const Key('everywhere-tablet-screen'),
                    width: tabletWidth,
                    hidden: hidden,
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            bottom: 0,
            width: phoneWidth,
            child: _Entrance(
              animation: entrance,
              interval: const Interval(0.32, 0.9, curve: Curves.easeOutCubic),
              rise: 42,
              settleRotation: -0.08,
              child: _HoverLift(
                hovered: hovered,
                lift: 16,
                rotate: 0.052,
                child: Transform.rotate(
                  angle: -5 * math.pi / 180,
                  child: _DashboardPhone(
                    key: const Key('everywhere-phone-screen'),
                    width: phoneWidth,
                    hidden: hidden,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pair(double track) {
    final laptopWidth = track * 0.9;
    final laptopHeight = _Laptop.heightFor(laptopWidth);
    final phoneWidth = math.min(track * 0.33, 168.0);
    final phoneHeight = phoneWidth / _DashboardPhone.aspect;

    // The phone tucks into the laptop's lower-right corner and hangs only a
    // third of its own height below it. Sizing the stage to the full phone
    // height instead leaves a tall empty pocket under the laptop.
    final stageHeight = laptopHeight + phoneHeight * 0.34;

    return SizedBox(
      height: stageHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          _pool(track: track, stageHeight: stageHeight),
          PositionedDirectional(
            top: 0,
            start: 0,
            width: laptopWidth,
            child: _Entrance(
              animation: entrance,
              interval: const Interval(0, 0.62, curve: Curves.easeOutCubic),
              rise: 22,
              child: _Laptop(
                key: const Key('everywhere-desktop-screen'),
                width: laptopWidth,
                hidden: hidden,
              ),
            ),
          ),
          PositionedDirectional(
            end: 0,
            bottom: 0,
            width: phoneWidth,
            child: _Entrance(
              animation: entrance,
              interval: const Interval(0.3, 1, curve: Curves.easeOutCubic),
              rise: 32,
              settleRotation: -0.07,
              child: _HoverLift(
                hovered: hovered,
                lift: 12,
                rotate: 0.045,
                child: Transform.rotate(
                  angle: -4 * math.pi / 180,
                  child: _DashboardPhone(
                    key: const Key('everywhere-phone-screen'),
                    width: phoneWidth,
                    hidden: hidden,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Fades and rises a device into place, unwinding a little of its resting
/// rotation so the three screens read as assembling rather than appearing.
class _Entrance extends StatelessWidget {
  const _Entrance({
    required this.animation,
    required this.interval,
    required this.rise,
    required this.child,
    this.settleRotation = 0,
  });

  final Animation<double> animation;
  final Interval interval;
  final double rise;
  final double settleRotation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      child: child,
      builder: (context, child) {
        final t = interval.transform(animation.value).clamp(0.0, 1.0);
        final remaining = 1 - t;
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, rise * remaining),
            child: Transform.rotate(
              angle: settleRotation * remaining,
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// The mock's hover move: the smaller screens rise off the laptop, the phone
/// a little further than the tablet.
class _HoverLift extends StatelessWidget {
  const _HoverLift({
    required this.hovered,
    required this.lift,
    required this.rotate,
    required this.child,
  });

  final bool hovered;
  final double lift;
  final double rotate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: hovered ? 1 : 0),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, -lift * value),
          child: Transform.rotate(angle: rotate * value, child: child),
        );
      },
    );
  }
}

class _Laptop extends StatelessWidget {
  const _Laptop({super.key, required this.width, required this.hidden});

  final double width;
  final bool hidden;

  static const screenAspect = 1600 / 913;

  /// Total height of the laptop, stand included, for a given outer width.
  static double heightFor(double width) {
    final screenWidth = width / 1.06;
    final bezel = (width * 0.011).clamp(5.0, 11.0);
    return screenWidth / screenAspect + bezel * 2 + 5 + 6 + _baseHeight;
  }

  static const _baseHeight = 9.0;

  @override
  Widget build(BuildContext context) {
    final screenWidth = width / 1.06;
    final bezel = (width * 0.011).clamp(5.0, 11.0);
    final radius = (width * 0.016).clamp(8.0, 18.0);
    final baseWidth = width;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: screenWidth,
          padding: EdgeInsets.all(bezel),
          decoration: BoxDecoration(
            color: LandingPalette.chrome,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: LandingPalette.hairlineStrong),
            // The page is near-black, so a wide black blur only darkens a
            // rectangle around the screen. The hairline border and the lighter
            // chrome are what make the frame read as an object.
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(radius * 0.55),
            child: _Screen(
              asset: 'assets/images/screenshots/Hodler_Dashboard_Desktop.png',
              aspect: screenAspect,
              hidden: hidden,
              topAlignment: true,
            ),
          ),
        ),
        const SizedBox(height: 5),
        Container(
          width: screenWidth * 0.16,
          height: 6,
          color: const Color(0xFF1C1C20),
        ),
        Container(
          width: baseWidth,
          height: _baseHeight,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(6),
            ),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFC9C9CE), Color(0xFF95959B)],
            ),
          ),
        ),
      ],
    );
  }
}

class _DashboardTablet extends StatelessWidget {
  const _DashboardTablet({
    super.key,
    required this.width,
    required this.hidden,
  });

  final double width;
  final bool hidden;

  static const aspect = 1418 / 1890;

  @override
  Widget build(BuildContext context) {
    final bezel = (width * 0.028).clamp(4.0, 9.0);
    final radius = (width * 0.07).clamp(12.0, 24.0);
    return _Shell(
      width: width,
      bezel: bezel,
      radius: radius,
      child: _Screen(
        asset: 'assets/images/screenshots/Hodler_Dashboard_iPad.png',
        aspect: aspect,
        hidden: hidden,
        topAlignment: true,
      ),
    );
  }
}

class _DashboardPhone extends StatelessWidget {
  const _DashboardPhone({super.key, required this.width, required this.hidden});

  final double width;
  final bool hidden;

  static const aspect = 872 / 1890;

  @override
  Widget build(BuildContext context) {
    final bezel = (width * 0.045).clamp(3.0, 6.0);
    final radius = (width * 0.13).clamp(14.0, 28.0);
    return _Shell(
      width: width,
      bezel: bezel,
      radius: radius,
      child: _Screen(
        asset: 'assets/images/screenshots/Hodler_Dashboard_Mobile.png',
        aspect: aspect,
        hidden: hidden,
        topAlignment: true,
      ),
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({
    required this.width,
    required this.bezel,
    required this.radius,
    required this.child,
  });

  final double width;
  final double bezel;
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: EdgeInsets.all(bezel),
      decoration: BoxDecoration(
        color: LandingPalette.chrome,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: LandingPalette.hairlineStrong),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius * 0.62),
        child: child,
      ),
    );
  }
}

class _Screen extends StatelessWidget {
  const _Screen({
    required this.asset,
    required this.aspect,
    required this.hidden,
    this.topAlignment = false,
  });

  final String asset;
  final double aspect;
  final bool hidden;
  final bool topAlignment;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: aspect,
      child: hidden
          ? const _HiddenScreen()
          : LandingCapture(
              asset: asset,
              alignment: topAlignment ? Alignment.topCenter : Alignment.center,
            ),
    );
  }
}

/// Stands in for a screenshot while privacy mode is on: the captures print
/// real-looking figures, so the app's six-dot rule has to reach them too.
class _HiddenScreen extends StatelessWidget {
  const _HiddenScreen();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: LandingPalette.bg,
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
              style: LandingText.small.copyWith(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}
