import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:hodler/l10n/app_localizations.dart';

@immutable
class AppSpacing extends ThemeExtension<AppSpacing> {
  final double xs;
  final double sm;
  final double md;
  final double lg;
  final double xl;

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

@immutable
class AppRadii extends ThemeExtension<AppRadii> {
  final double sm;
  final double md;
  final double lg;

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

@immutable
class AppInsets extends ThemeExtension<AppInsets> {
  final EdgeInsets none;
  final EdgeInsets xs;
  final EdgeInsets sm;
  final EdgeInsets md;
  final EdgeInsets lg;
  final EdgeInsets xl;
  final EdgeInsets hSm;
  final EdgeInsets hMd;
  final EdgeInsets hLg;
  final EdgeInsets vSm;
  final EdgeInsets vMd;
  final EdgeInsets vLg;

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

@immutable
class AppSizes extends ThemeExtension<AppSizes> {
  final double iconSm;
  final double iconMd;
  final double iconLg;
  final double inputHeight;
  final int sliderDivisions;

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

  AppLocalizations get l10n => AppLocalizations.of(this)!;

  AppSpacing get spacing => theme.spacing;

  AppRadii get radii => theme.radii;

  AppInsets get insets => theme.insets;

  AppSizes get sizes => theme.sizes;
}

extension SpacingGaps on AppSpacing {
  SizedBox get gapXs => SizedBox(height: xs);

  SizedBox get gapSm => SizedBox(height: sm);

  SizedBox get gapMd => SizedBox(height: md);

  SizedBox get gapLg => SizedBox(height: lg);

  SizedBox get gapXl => SizedBox(height: xl);

  SizedBox get gapWXs => SizedBox(width: xs);

  SizedBox get gapWSm => SizedBox(width: sm);

  SizedBox get gapWMd => SizedBox(width: md);

  SizedBox get gapWLg => SizedBox(width: lg);

  SizedBox get gapWXl => SizedBox(width: xl);
}
