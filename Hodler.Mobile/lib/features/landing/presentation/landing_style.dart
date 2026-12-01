import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';

/// Landing-surface tokens. The marketing page keeps the app's dark, glassy
/// world on purpose: the brand lockups and the hero artwork only work on the
/// near-black base, so the page does not follow the user's app theme.
class LandingPalette {
  const LandingPalette._();

  static const bg = AppThemes.bgDark;
  static const surface = AppThemes.surfaceDark;
  static const raised = Color(0xFF17171A);
  static const text = AppThemes.textDark;
  static const muted = AppThemes.textMutedDark;
  static const accent = AppThemes.primary;
  static const accentInk = AppThemes.onAccent;
  static const hairline = Color(0x1AFFFFFF);
  static const hairlineStrong = Color(0x33FFFFFF);

  /// The slightly lifted band that separates the marketing chapters from the
  /// page's base.
  static const band = Color(0xFF0D0D0F);

  /// Flat panel fill behind previews that should read as surface, not glass.
  static const panel = Color(0xFF101012);

  /// Device and window chrome. Darker than the captures so a frame reads as
  /// the object around the screen instead of a second border on the bitmap.
  static const chrome = Color(0xFF141416);

  /// The ground the app captures were taken on. Window chrome that touches a
  /// capture uses it so the frame and the bitmap read as one surface; the
  /// page's own near-black still separates them at the hairline.
  static const captureSurface = Color(0xFF121214);
}

/// Responsive measurements for the landing page. Kept separate from
/// [MediaQueryService] because the marketing surface has one layout scale,
/// not the app's compact/medium/expanded page behaviour.
class LandingLayout {
  const LandingLayout(this.width);

  factory LandingLayout.of(BuildContext context) =>
      LandingLayout(MediaQuery.sizeOf(context).width);

  final double width;

  bool get compact => width < 720;
  bool get medium => width >= 720 && width < 1080;
  bool get wide => width >= 1080;

  /// The hero splits slightly earlier than the rest of the page: at tablet
  /// landscape widths the product card still fits beside the copy.
  bool get heroSplit => width >= 900;

  double get gutter => compact ? 20 : (wide ? 48 : 32);
  double get sectionGap => compact ? 64 : (wide ? 96 : 80);
  double get sectionGapTight => compact ? 40 : (wide ? 56 : 48);
  double get contentMax => 1200;

  double get displaySize =>
      compact ? (width < 360 ? 38 : 42) : (wide ? 72 : 58);
  double get h2Size => compact ? 30 : (wide ? 44 : 36);
  double get h3Size => compact ? 24 : (wide ? 30 : 27);
  double get bodySize => compact ? 15 : 16;
  double get leadSize => compact ? 16 : (wide ? 18 : 17);

  double get heroTop => compact ? 40 : (wide ? 64 : 52);
  double get heroBottom => compact ? 56 : (wide ? 88 : 72);
}

class LandingText {
  const LandingText._();

  static TextStyle display(BuildContext context) {
    final size = LandingLayout.of(context).displaySize;
    return TextStyle(
      fontFamily: AppThemes.fontFamily,
      fontSize: size,
      fontWeight: FontWeight.w800,
      height: 1.02,
      letterSpacing: -size * 0.033,
      color: LandingPalette.text,
    );
  }

  static TextStyle h2(BuildContext context) {
    final size = LandingLayout.of(context).h2Size;
    return TextStyle(
      fontFamily: AppThemes.fontFamily,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.08,
      letterSpacing: -size * 0.025,
      color: LandingPalette.text,
    );
  }

  static TextStyle h3(BuildContext context) {
    final size = LandingLayout.of(context).h3Size;
    return TextStyle(
      fontFamily: AppThemes.fontFamily,
      fontSize: size,
      fontWeight: FontWeight.w700,
      height: 1.12,
      letterSpacing: -size * 0.018,
      color: LandingPalette.text,
    );
  }

  static TextStyle body(BuildContext context) => TextStyle(
    fontFamily: AppThemes.fontFamily,
    fontSize: LandingLayout.of(context).bodySize,
    fontWeight: FontWeight.w400,
    height: 1.62,
    color: LandingPalette.muted,
  );

  static TextStyle lead(BuildContext context) => TextStyle(
    fontFamily: AppThemes.fontFamily,
    fontSize: LandingLayout.of(context).leadSize,
    fontWeight: FontWeight.w400,
    height: 1.6,
    color: LandingPalette.muted,
  );

  static const label = TextStyle(
    fontFamily: AppThemes.fontFamily,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    height: 1.2,
    letterSpacing: 0.9,
    color: LandingPalette.muted,
  );

  static const small = TextStyle(
    fontFamily: AppThemes.fontFamily,
    fontSize: 12.5,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: LandingPalette.muted,
  );

  static TextStyle mono(
    double size, {
    Color color = LandingPalette.text,
    FontWeight weight = FontWeight.w500,
    double letterSpacing = -0.2,
  }) => TextStyle(
    fontFamily: AppThemes.monoFontFamily,
    fontSize: size,
    fontWeight: weight,
    height: 1.2,
    letterSpacing: letterSpacing,
    color: color,
  );

  static TextStyle accentDisplay(BuildContext context) =>
      display(context).copyWith(color: LandingPalette.accent);
}

class LandingDecor {
  const LandingDecor._();

  static BoxDecoration panel({
    double radius = 20,
    bool overImage = false,
    bool lifted = false,
  }) {
    return BoxDecoration(
      color: overImage
          ? LandingPalette.surface.withValues(alpha: 0.93)
          : LandingPalette.panel,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: LandingPalette.hairline),
      boxShadow: lifted
          ? [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 64,
                offset: const Offset(0, 26),
              ),
            ]
          : null,
    );
  }

  static Border get topHairline =>
      const Border(top: BorderSide(color: LandingPalette.hairline));

  /// A soft accent wash for the page's decorative glows.
  ///
  /// The transparent stop lands on the box's inscribed circle, so the wash
  /// fades out before the box edge and never leaves a rectangular seam. Keep
  /// the box inside its clipped parent (or larger than the visible wash).
  static BoxDecoration glow({double alpha = 0.12}) {
    return BoxDecoration(
      gradient: RadialGradient(
        colors: [
          LandingPalette.accent.withValues(alpha: alpha),
          LandingPalette.accent.withValues(alpha: 0),
        ],
      ),
    );
  }
}

/// Page-width wrapper for every landing section.
class LandingSection extends StatelessWidget {
  const LandingSection({
    super.key,
    required this.child,
    this.band = false,
    this.topHairline = false,
    this.bottomHairline = false,
    this.verticalPadding,
  });

  final Widget child;
  final bool band;
  final bool topHairline;
  final bool bottomHairline;
  final double? verticalPadding;

  @override
  Widget build(BuildContext context) {
    final layout = LandingLayout.of(context);
    return Container(
      decoration: BoxDecoration(
        color: band ? LandingPalette.band : null,
        border: Border(
          top: topHairline
              ? const BorderSide(color: LandingPalette.hairline)
              : BorderSide.none,
          bottom: bottomHairline
              ? const BorderSide(color: LandingPalette.hairline)
              : BorderSide.none,
        ),
      ),
      padding: EdgeInsets.symmetric(
        vertical: verticalPadding ?? layout.sectionGap,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: layout.gutter),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: layout.contentMax),
            child: child,
          ),
        ),
      ),
    );
  }
}

enum LandingButtonVariant { primary, secondary, ghost }

class LandingButton extends StatelessWidget {
  const LandingButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = LandingButtonVariant.primary,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final LandingButtonVariant variant;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final child = FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.center,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontFamily: AppThemes.fontFamily,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          if (icon != null) ...[const SizedBox(width: 9), Icon(icon, size: 18)],
        ],
      ),
    );

    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    final button = switch (variant) {
      LandingButtonVariant.primary => ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: LandingPalette.accent,
          foregroundColor: LandingPalette.accentInk,
          disabledBackgroundColor: LandingPalette.surface,
          disabledForegroundColor: LandingPalette.muted,
          elevation: 0,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shape: shape,
          textStyle: const TextStyle(
            fontFamily: AppThemes.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: child,
      ),
      LandingButtonVariant.secondary => OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: LandingPalette.text,
          disabledForegroundColor: LandingPalette.muted,
          minimumSize: const Size(0, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          side: const BorderSide(color: LandingPalette.hairlineStrong),
          shape: shape,
          overlayColor: Colors.white.withValues(alpha: 0.06),
          textStyle: const TextStyle(
            fontFamily: AppThemes.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: child,
      ),
      LandingButtonVariant.ghost => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: LandingPalette.text,
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          overlayColor: Colors.white.withValues(alpha: 0.06),
          textStyle: const TextStyle(
            fontFamily: AppThemes.fontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        child: child,
      ),
    };

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}

class LandingTextLink extends StatelessWidget {
  const LandingTextLink({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: LandingPalette.text,
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        overlayColor: Colors.white.withValues(alpha: 0.06),
        textStyle: const TextStyle(
          fontFamily: AppThemes.fontFamily,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (icon != null) ...[const SizedBox(width: 7), Icon(icon, size: 16)],
        ],
      ),
    );
  }
}

class LandingIconButton extends StatelessWidget {
  const LandingIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      tooltip: tooltip,
      icon: Icon(icon, size: 18),
      style: IconButton.styleFrom(
        foregroundColor: LandingPalette.text,
        minimumSize: const Size(44, 44),
        maximumSize: const Size(44, 44),
        side: const BorderSide(color: LandingPalette.hairlineStrong),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        overlayColor: Colors.white.withValues(alpha: 0.06),
      ),
    );
  }
}

/// Displays one of the app's real captures.
///
/// The slots these images fill are laid out in logical pixels but painted in
/// device pixels, and a 2× screen needs twice the pixels a 1× screen does.
/// Left alone, Flutter decodes the file at its stored size and lets the GPU
/// resample it into the slot, so a 1600px capture drawn at 900 logical pixels
/// is stretched to 1800 physical pixels and every label inside it goes soft.
///
/// [`cacheWidth`] hands the decode target to the engine instead: the bitmap is
/// produced at the exact physical width the slot paints at, the image is drawn
/// 1:1 (no resampling pass) and a high-density screen gets real pixels rather
/// than interpolated ones. The value is read from the render constraints and
/// rounded up to a 32px step so a slow window resize does not re-decode on
/// every frame. The captures are opaque bitmaps; the app's rounded card edge
/// lives in the image.
class LandingCapture extends StatelessWidget {
  const LandingCapture({
    super.key,
    required this.asset,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  final String asset;
  final BoxFit fit;
  final Alignment alignment;

  static int _decodeWidth(double logicalWidth, double devicePixelRatio) {
    final physical = logicalWidth * devicePixelRatio;
    if (!physical.isFinite || physical <= 0) return 0;
    return (physical / 32).ceil() * 32;
  }

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cacheWidth = _decodeWidth(constraints.maxWidth, dpr);
        return Image.asset(
          asset,
          fit: fit,
          alignment: alignment,
          cacheWidth: cacheWidth == 0 ? null : cacheWidth,
          // Mipmapped linear sampling keeps the leftover sub-pixel scale (and
          // any shrink after the 32px rounding) crisp; cubic softening is what
          // made downscaled text smear.
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        );
      },
    );
  }
}

/// A thin rule used inside preview panels and between feature chapters.
class LandingRule extends StatelessWidget {
  const LandingRule({super.key, this.margin});

  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, margin: margin, color: LandingPalette.hairline);
  }
}
