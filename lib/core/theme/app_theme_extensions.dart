import 'package:flutter/material.dart';
import 'dart:ui' show lerpDouble;

/// Spacing scale used across the app (in logical pixels)
@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  final double xs; // 4
  final double sm; // 8
  final double md; // 12
  final double lg; // 16
  final double xl; // 24

  const AppSpacing({
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
  });

  const AppSpacing.defaults()
      : xs = 4,
        sm = 8,
        md = 12,
        lg = 16,
        xl = 24;

  @override
  AppSpacing copyWith(
      {double? xs, double? sm, double? md, double? lg, double? xl}) {
    return AppSpacing(
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
    );
  }

  @override
  AppSpacing lerp(ThemeExtension<AppSpacing>? other, double t) {
    if (other is! AppSpacing) return this;
    return AppSpacing(
      xs: lerpDouble(xs, other.xs, t)!,
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
      xl: lerpDouble(xl, other.xl, t)!,
    );
  }
}

/// Corner radii used across the app
@immutable
class AppRadii extends ThemeExtension<AppRadii> {
  final double sm; // 8
  final double md; // 12
  final double lg; // 20

  const AppRadii({
    required this.sm,
    required this.md,
    required this.lg,
  });

  const AppRadii.defaults()
      : sm = 8,
        md = 12,
        lg = 20;

  @override
  AppRadii copyWith({double? sm, double? md, double? lg}) {
    return AppRadii(
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
    );
  }

  @override
  AppRadii lerp(ThemeExtension<AppRadii>? other, double t) {
    if (other is! AppRadii) return this;
    return AppRadii(
      sm: lerpDouble(sm, other.sm, t)!,
      md: lerpDouble(md, other.md, t)!,
      lg: lerpDouble(lg, other.lg, t)!,
    );
  }
}

/// Insets (EdgeInsets presets) for common paddings
@immutable
class AppInsets extends ThemeExtension<AppInsets> {
  final EdgeInsets none;
  final EdgeInsets xs; // 4 all
  final EdgeInsets sm; // 8 all
  final EdgeInsets md; // 12 all
  final EdgeInsets lg; // 16 all
  final EdgeInsets xl; // 24 all

  final EdgeInsets hSm; // 8 horizontal
  final EdgeInsets hMd; // 12 horizontal
  final EdgeInsets hLg; // 16 horizontal

  final EdgeInsets vSm; // 8 vertical
  final EdgeInsets vMd; // 12 vertical
  final EdgeInsets vLg; // 16 vertical

  const AppInsets({
    required this.none,
    required this.xs,
    required this.sm,
    required this.md,
    required this.lg,
    required this.xl,
    required this.hSm,
    required this.hMd,
    required this.hLg,
    required this.vSm,
    required this.vMd,
    required this.vLg,
  });

  factory AppInsets.fromSpacing(AppSpacing s) {
    return AppInsets(
      none: EdgeInsets.zero,
      xs: EdgeInsets.all(s.xs),
      sm: EdgeInsets.all(s.sm),
      md: EdgeInsets.all(s.md),
      lg: EdgeInsets.all(s.lg),
      xl: EdgeInsets.all(s.xl),
      hSm: EdgeInsets.symmetric(horizontal: s.sm),
      hMd: EdgeInsets.symmetric(horizontal: s.md),
      hLg: EdgeInsets.symmetric(horizontal: s.lg),
      vSm: EdgeInsets.symmetric(vertical: s.sm),
      vMd: EdgeInsets.symmetric(vertical: s.md),
      vLg: EdgeInsets.symmetric(vertical: s.lg),
    );
  }

  @override
  AppInsets copyWith({
    EdgeInsets? none,
    EdgeInsets? xs,
    EdgeInsets? sm,
    EdgeInsets? md,
    EdgeInsets? lg,
    EdgeInsets? xl,
    EdgeInsets? hSm,
    EdgeInsets? hMd,
    EdgeInsets? hLg,
    EdgeInsets? vSm,
    EdgeInsets? vMd,
    EdgeInsets? vLg,
  }) {
    return AppInsets(
      none: none ?? this.none,
      xs: xs ?? this.xs,
      sm: sm ?? this.sm,
      md: md ?? this.md,
      lg: lg ?? this.lg,
      xl: xl ?? this.xl,
      hSm: hSm ?? this.hSm,
      hMd: hMd ?? this.hMd,
      hLg: hLg ?? this.hLg,
      vSm: vSm ?? this.vSm,
      vMd: vMd ?? this.vMd,
      vLg: vLg ?? this.vLg,
    );
  }

  @override
  AppInsets lerp(ThemeExtension<AppInsets>? other, double t) {
    if (other is! AppInsets) return this;
    return AppInsets(
      none: EdgeInsets.lerp(none, other.none, t)!,
      xs: EdgeInsets.lerp(xs, other.xs, t)!,
      sm: EdgeInsets.lerp(sm, other.sm, t)!,
      md: EdgeInsets.lerp(md, other.md, t)!,
      lg: EdgeInsets.lerp(lg, other.lg, t)!,
      xl: EdgeInsets.lerp(xl, other.xl, t)!,
      hSm: EdgeInsets.lerp(hSm, other.hSm, t)!,
      hMd: EdgeInsets.lerp(hMd, other.hMd, t)!,
      hLg: EdgeInsets.lerp(hLg, other.hLg, t)!,
      vSm: EdgeInsets.lerp(vSm, other.vSm, t)!,
      vMd: EdgeInsets.lerp(vMd, other.vMd, t)!,
      vLg: EdgeInsets.lerp(vLg, other.vLg, t)!,
    );
  }
}

/// Misc component sizes
@immutable
class AppSizes extends ThemeExtension<AppSizes> {
  final double iconSm; // 16
  final double iconMd; // 20
  final double iconLg; // 24

  final double inputHeight; // 50
  final int sliderDivisions; // 100

  const AppSizes({
    required this.iconSm,
    required this.iconMd,
    required this.iconLg,
    required this.inputHeight,
    required this.sliderDivisions,
  });

  const AppSizes.defaults()
      : iconSm = 16,
        iconMd = 20,
        iconLg = 24,
        inputHeight = 50,
        sliderDivisions = 100;

  @override
  AppSizes copyWith({
    double? iconSm,
    double? iconMd,
    double? iconLg,
    double? inputHeight,
    int? sliderDivisions,
  }) {
    return AppSizes(
      iconSm: iconSm ?? this.iconSm,
      iconMd: iconMd ?? this.iconMd,
      iconLg: iconLg ?? this.iconLg,
      inputHeight: inputHeight ?? this.inputHeight,
      sliderDivisions: sliderDivisions ?? this.sliderDivisions,
    );
  }

  @override
  AppSizes lerp(ThemeExtension<AppSizes>? other, double t) {
    if (other is! AppSizes) return this;
    return AppSizes(
      iconSm: lerpDouble(iconSm, other.iconSm, t)!,
      iconMd: lerpDouble(iconMd, other.iconMd, t)!,
      iconLg: lerpDouble(iconLg, other.iconLg, t)!,
      inputHeight: lerpDouble(inputHeight, other.inputHeight, t)!,
      sliderDivisions:
          (sliderDivisions + (other.sliderDivisions - sliderDivisions) * t)
              .round(),
    );
  }
}

// Convenience getters
extension ThemeDataTokens on ThemeData {
  AppSpacing get spacing =>
      extension<AppSpacing>() ?? const AppSpacing.defaults();

  AppRadii get radii => extension<AppRadii>() ?? const AppRadii.defaults();

  AppInsets get insets =>
      extension<AppInsets>() ??
      AppInsets.fromSpacing(const AppSpacing.defaults());

  AppSizes get sizes => extension<AppSizes>() ?? const AppSizes.defaults();
}

extension BuildContextTokens on BuildContext {
  ThemeData get theme => Theme.of(this);

  AppSpacing get spacing => theme.spacing;

  AppRadii get radii => theme.radii;

  AppInsets get insets => theme.insets;

  AppSizes get sizes => theme.sizes;
}

// Gap helpers generated from spacing
extension SpacingGaps on AppSpacing {
  // Vertical gaps
  SizedBox get gapXs => SizedBox(height: xs);

  SizedBox get gapSm => SizedBox(height: sm);

  SizedBox get gapMd => SizedBox(height: md);

  SizedBox get gapLg => SizedBox(height: lg);

  SizedBox get gapXl => SizedBox(height: xl);

  // Horizontal gaps
  SizedBox get gapWXs => SizedBox(width: xs);

  SizedBox get gapWSm => SizedBox(width: sm);

  SizedBox get gapWMd => SizedBox(width: md);

  SizedBox get gapWLg => SizedBox(width: lg);

  SizedBox get gapWXl => SizedBox(width: xl);
}
