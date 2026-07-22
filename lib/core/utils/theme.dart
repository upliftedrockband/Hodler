import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.07)
                : Colors.white.withValues(alpha: 0.85),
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
        ),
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
  static const textMutedDark = Color(0xFF71717C);

  // Light mode
  static const bgLight = Color(0xFFF8FAFC);
  static const surfaceLight = Color(0xFFFFFFFF);
  static const textLight = Color(0xFF020000);
  static const textMutedLight = Color(0xFF71717C);

  static const error = Color(0xFFEF4444);
  static const success = Color(0xFF22C55E);

  static TextStyle mono(double fontSize, Color color,
          {FontWeight? fontWeight, double? height, double? letterSpacing}) =>
      GoogleFonts.jetBrainsMono(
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
    return BoxDecoration(
      color: isDark
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.black.withValues(alpha: 0.04),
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
    bodyMedium: TextStyle(color: textMutedDark),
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
    titleSmall: TextStyle(color: textMutedLight, fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(color: textLight),
    bodyMedium: TextStyle(color: textMutedLight),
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
      centerTitle: true,
      iconTheme: IconThemeData(color: textDark),
      titleTextStyle: TextStyle(
        color: textDark,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    textTheme: GoogleFonts.interTextTheme(_textDarkTheme),
    iconTheme: const IconThemeData(color: textMutedDark),
    dividerTheme: DividerThemeData(
      color: Colors.white.withValues(alpha: 0.06),
      thickness: 1,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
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
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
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
      centerTitle: true,
      iconTheme: IconThemeData(color: textLight),
      titleTextStyle: TextStyle(
        color: textLight,
        fontSize: 18,
        fontWeight: FontWeight.w700,
      ),
    ),
    textTheme: GoogleFonts.interTextTheme(_textLightTheme),
    iconTheme: const IconThemeData(color: textMutedLight),
    dividerTheme: DividerThemeData(
      color: Colors.black.withValues(alpha: 0.06),
      thickness: 1,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primary,
      foregroundColor: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: glassBgLight(0.5),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.black.withValues(alpha: 0.08)),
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
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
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
