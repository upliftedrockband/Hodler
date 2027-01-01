import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;

  const GlassCard({
    super.key,
    required this.child,
    this.borderRadius = 16,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Blurring a moving backdrop is the most expensive thing on this screen.
    // When the user asks for less motion (also the signal low-power setups
    // send), fall back to an opaque surface instead of dropping the layer.
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final card = Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: reduceMotion
            ? (isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight)
            : (isDark
                ? Colors.white.withValues(alpha: 0.07)
                : Colors.white.withValues(alpha: 0.85)),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.08),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: reduceMotion
          ? card
          : BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: card,
            ),
    );
  }
}

class AppThemes {
  // Bitcoin orange — darker, more premium (#F7931A)
  static const primary = Color(0xFFFC9E30);
  static const secondary = Color(0xFFFB9D30);
  static const primaryDark = Color(0xFFE07C0C);

  // Dark mode — true glassmorphism requires dark base
  static const bgDark = Color(0xFF0A0A0C);
  static const surfaceDark = Color(0xFF131315);
  static const textDark = Color(0xFFF1F5F9);
  static const textMutedDark = Color(0xFFA1A1AA);

  // Light mode
  static const bgLight = Color(0xFFF8FAFC);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const textLight = Color(0xFF020000);
  static const textMutedLight = Color(0xFF71717C);

  static const error = Color(0xFFEF4444);
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFFBBF24);

  // Contrast-safe variants for text on light surfaces. #EF4444, #22C55E and
  // #FC9E30 are readable on the dark base but fall below 4.5:1 on white.
  static const errorOnLight = Color(0xFFB91C1C);
  static const successOnLight = Color(0xFF15803D);
  static const primaryOnLight = Color(0xFFC2410C);
  static const warningOnLight = Color(0xFF92400E);

  static const fontFamily = 'Inter';
  static const monoFontFamily = 'JetBrainsMono';

  /// Bundled fallback for scripts Inter does not cover (Arabic and Persian).
  /// Set on both themes, so every text style inherits it; the web build cannot
  /// download Flutter's own Noto fallback because the CSP only allows 'self'.
  static const fontFamilyFallback = ['NotoSansArabic'];

  /// Foreground for the Bitcoin-orange accent surfaces. White on #FC9E30 is
  /// 2.08:1; black is 10.07:1.
  static const onAccent = Colors.black;

  static Color positiveOn(Brightness brightness) =>
      brightness == Brightness.dark ? success : successOnLight;

  static Color negativeOn(Brightness brightness) =>
      brightness == Brightness.dark ? error : errorOnLight;

  /// Bitcoin orange used as text/foreground. On light surfaces the accent fill
  /// colour drops to 2.08:1, so light swaps to [primaryOnLight] (5.18:1) the
  /// same way gains and losses swap to their `*OnLight` variants.
  static Color primaryTextOn(Brightness brightness) =>
      brightness == Brightness.dark ? primary : primaryOnLight;

  static Color primaryTextColor(BuildContext context) =>
      primaryTextOn(Theme.of(context).brightness);

  static Color positiveColor(BuildContext context) =>
      positiveOn(Theme.of(context).brightness);

  static Color negativeColor(BuildContext context) =>
      negativeOn(Theme.of(context).brightness);

  static Color errorColor(BuildContext context) => negativeOn(
    Theme.of(context).brightness,
  );

  static Color warningColor(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark
      ? warning
      : warningOnLight;

  /// A hairline derived from `colorScheme.outline`, scaled by [factor].
  ///
  /// `outline` already carries the intended alpha — white at 10% in the dark
  /// theme, ink at 8% in the light one. Passing an alpha straight to
  /// `withValues` *replaces* that value instead of scaling it, so
  /// `outline.withValues(alpha: 0.6)` draws a 60% white rule rather than a
  /// sixth of one. Route every softened border and rule through here.
  static Color hairline(BuildContext context, [double factor = 1]) {
    final outline = Theme.of(context).colorScheme.outline;
    return outline.withValues(alpha: outline.a * factor);
  }

  /// A panel that lifts off the page without drawing a bright outline: the ink
  /// or paper tint at [opacity] over whatever surface it sits on.
  static Color raised(BuildContext context, [double opacity = 0.04]) =>
      Theme.of(context).brightness == Brightness.dark
      ? Colors.white.withValues(alpha: opacity)
      : Colors.black.withValues(alpha: opacity);

  static TextStyle mono(double fontSize, Color color,
          {FontWeight? fontWeight, double? height, double? letterSpacing}) =>
      TextStyle(
        fontFamily: monoFontFamily,
        fontFamilyFallback: fontFamilyFallback,
        fontSize: fontSize,
        color: color,
        fontWeight: fontWeight,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle monoCaption(Color color) => mono(10, color);

  static TextStyle monoBody(Color color) => mono(13, color);

  static TextStyle monoTitle(Color color) =>
      mono(15, color, fontWeight: FontWeight.w500);

  static TextStyle monoHeadline(Color color) =>
      mono(28, color, fontWeight: FontWeight.w600);

  // Glass card backgrounds — more transparent, moodier
  static Color glassBgDark(double opacity) =>
      Color(0xFF1A1D24).withValues(alpha: opacity);

  static Color glassBgLight(double opacity) =>
      Colors.white.withValues(alpha: opacity);

  static Color glassBorderDark(double opacity) =>
      Colors.white.withValues(alpha: opacity);

  static Color glassBorderLight(double opacity) =>
      Colors.black.withValues(alpha: opacity);

  static BoxDecoration glassCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark ? glassBgDark(0.18) : glassBgLight(0.85),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: isDark ? glassBorderDark(0.12) : glassBorderLight(0.14),
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  static BoxDecoration institutionalZincCard(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outline = Theme.of(context).colorScheme.outline;

    return BoxDecoration(
      color: isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: outline),
    );
  }

  static BoxDecoration glassBottomSheet(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    // Light sheets keep the blur showing faintly through a near-opaque surface.
    // A dark tint over a light page washes the sheet out and kills contrast.
    return BoxDecoration(
      color: isDark
          ? Colors.white.withValues(alpha: 0.06)
          : surfaceLight.withValues(alpha: 0.95),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      border: Border(
        top: BorderSide(
          color: isDark
              ? Colors.white.withValues(alpha: 0.1)
              : Colors.black.withValues(alpha: 0.08),
        ),
      ),
    );
  }

  static const _textDarkTheme = TextTheme(
    displayLarge: TextStyle(color: textDark, fontWeight: FontWeight.w800),
    displayMedium: TextStyle(color: textDark, fontWeight: FontWeight.w700),
    headlineLarge: TextStyle(color: textDark, fontWeight: FontWeight.w700),
    headlineMedium: TextStyle(color: textDark, fontWeight: FontWeight.w700),
    titleLarge: TextStyle(color: textDark, fontWeight: FontWeight.w600),
    titleMedium: TextStyle(color: textDark, fontWeight: FontWeight.w600),
    titleSmall: TextStyle(color: textDark, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(color: textDark),
    bodyMedium: TextStyle(color: textDark),
    bodySmall: TextStyle(color: textMutedDark, fontSize: 12),
    labelLarge: TextStyle(color: textDark, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(color: textMutedDark, fontWeight: FontWeight.w500),
    labelSmall: TextStyle(color: textMutedDark, fontSize: 11),
  );

  static const _textLightTheme = TextTheme(
    displayLarge: TextStyle(color: textLight, fontWeight: FontWeight.w800),
    displayMedium: TextStyle(color: textLight, fontWeight: FontWeight.w700),
    headlineLarge: TextStyle(color: textLight, fontWeight: FontWeight.w700),
    headlineMedium: TextStyle(color: textLight, fontWeight: FontWeight.w700),
    titleLarge: TextStyle(color: textLight, fontWeight: FontWeight.w600),
    titleMedium: TextStyle(color: textLight, fontWeight: FontWeight.w600),
    titleSmall: TextStyle(color: textLight, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(color: textLight),
    bodyMedium: TextStyle(color: textLight),
    bodySmall: TextStyle(color: textMutedLight, fontSize: 12),
    labelLarge: TextStyle(color: textLight, fontWeight: FontWeight.w600),
    labelMedium: TextStyle(color: textMutedLight, fontWeight: FontWeight.w500),
    labelSmall: TextStyle(color: textMutedLight, fontSize: 11),
  );

  static final ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    primaryColor: primary,
    scaffoldBackgroundColor: bgDark,
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    colorScheme: ColorScheme.dark(
      primary: primary,
      secondary: secondary,
      surface: surfaceDark,
      surfaceContainerLow: bgDark,
      surfaceContainerHigh: surfaceDark,
      onPrimary: Colors.black,
      onSecondary: const Color(0xFF0F172A),
      onSurface: textDark,
      onSurfaceVariant: textMutedDark,
      error: error,
      outline: Colors.white.withValues(alpha: 0.1),
    ),
    extensions: const [
      AppSpacing.defaults(),
      AppRadii.defaults(),
      AppSizes.defaults(),
    ],
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.light,
      // Material 3 paints `surfaceTint` (the orange primary) over an app bar
      // once its page scrolls under it. The bar is transparent, so that tint
      // *is* the bar's colour: a page turned brown-orange the moment it
      // scrolled. Keep the bar transparent — the glass page is its
      // background — and apply no tint or elevation on scroll.
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: textDark),
      // Keep trailing actions off the page edge: the IconButton's internal
      // padding alone leaves the icon only 12px from the edge, tighter than
      // every page gutter. 12px here lands the glyph on the 24px gutter.
      actionsPadding: EdgeInsetsDirectional.only(end: 12),
      titleTextStyle: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        color: textDark,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    textTheme: _textDarkTheme,
    iconTheme: const IconThemeData(color: textMutedDark),
    dividerTheme: DividerThemeData(
      color: Colors.white.withValues(alpha: 0.06),
      thickness: 1,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: onAccent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: glassBgDark(0.4),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: const TextStyle(color: textMutedDark),
      hintStyle: const TextStyle(color: textMutedDark),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: onAccent,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: textDark,
        side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  ).copyWith(
    extensions: [
      const AppSpacing.defaults(),
      const AppRadii.defaults(),
      const AppSizes.defaults(),
      AppInsets.fromSpacing(const AppSpacing.defaults()),
    ],
  );

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    primaryColor: primary,
    scaffoldBackgroundColor: bgLight,
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    colorScheme: ColorScheme.light(
      primary: primary,
      secondary: primaryDark,
      surface: surfaceLight,
      surfaceContainerLow: bgLight,
      surfaceContainerHigh: surfaceLight,
      onPrimary: Colors.black,
      onSecondary: Colors.white,
      onSurface: textLight,
      onSurfaceVariant: textMutedLight,
      error: error,
      outline: Colors.black.withValues(alpha: 0.08),
    ),
    extensions: const [
      AppSpacing.defaults(),
      AppRadii.defaults(),
      AppSizes.defaults(),
    ],
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      // Same reason as the dark theme: no orange tint over a transparent bar
      // when the page scrolls, so the glass surface stays the background.
      surfaceTintColor: Colors.transparent,
      scrolledUnderElevation: 0,
      iconTheme: IconThemeData(color: textLight),
      // Keep trailing actions off the page edge: the IconButton's internal
      // padding alone leaves the icon only 12px from the edge, tighter than
      // every page gutter. 12px here lands the glyph on the 24px gutter.
      actionsPadding: EdgeInsetsDirectional.only(end: 12),
      titleTextStyle: TextStyle(
        fontFamily: fontFamily,
        fontFamilyFallback: fontFamilyFallback,
        color: textLight,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    textTheme: _textLightTheme,
    iconTheme: const IconThemeData(color: textMutedLight),
    dividerTheme: DividerThemeData(
      color: Colors.black.withValues(alpha: 0.06),
      thickness: 1,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: onAccent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(16)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      // White on a white sheet hides the field; a faint ink tint keeps it
      // visible without turning it into a second surface colour.
      fillColor: Colors.black.withValues(alpha: 0.03),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.14)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.14)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      labelStyle: const TextStyle(color: textMutedLight),
      hintStyle: const TextStyle(color: textMutedLight),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: onAccent,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontFamily: fontFamily,
          fontFamilyFallback: fontFamilyFallback,
          fontWeight: FontWeight.w600,
          fontSize: 15,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: textLight,
        side: BorderSide(color: Colors.black.withValues(alpha: 0.12)),
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
  ).copyWith(
    extensions: [
      const AppSpacing.defaults(),
      const AppRadii.defaults(),
      const AppSizes.defaults(),
      AppInsets.fromSpacing(const AppSpacing.defaults()),
    ],
  );
}

extension GlassBuildContext on BuildContext {
  BoxDecoration get glassCard => AppThemes.glassCard(this);

  BoxDecoration get institutionalZincCard =>
      AppThemes.institutionalZincCard(this);

  BoxDecoration get glassBottomSheet => AppThemes.glassBottomSheet(this);

  Widget glassWrap({required Widget child, EdgeInsetsGeometry? padding}) =>
      GlassCard(padding: padding ?? const EdgeInsets.all(16), child: child);

  Brightness get brightness => Theme.of(this).brightness;
}
