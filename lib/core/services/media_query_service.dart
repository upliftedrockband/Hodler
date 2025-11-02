import 'package:flutter/widgets.dart';
import 'package:identity_demo/core/constants/ui_constants.dart';

/// Centralized utilities around MediaQuery to drive responsive layouts.
/// Use these helpers instead of scattering MediaQuery logic and magic numbers.
class MediaQueryService {
  // Raw screen size helpers
  static Size size(BuildContext context) => MediaQuery.of(context).size;

  static double width(BuildContext context) => size(context).width;

  static double height(BuildContext context) => size(context).height;

  static EdgeInsets padding(BuildContext context) =>
      MediaQuery.of(context).padding;

  static double devicePixelRatio(BuildContext context) =>
      MediaQuery.of(context).devicePixelRatio;

  // Content width helpers
  /// Computes a max content width that occupies a ratio of the screen width,
  /// capped by a maximum width. Defaults align with UiConstants chart defaults
  /// but can be overridden per use-case.
  static double contentMaxWidth(
    BuildContext context, {
    double ratio = UiConstants.chartWidthRatio,
    double? maxWidth,
  }) {
    final screenW = width(context);
    final desired = screenW * ratio;
    final cap = maxWidth ?? UiConstants.chartMaxWidth;
    return desired > cap ? cap : desired;
  }

  /// Returns a centered BoxConstraints with a maxWidth computed from [contentMaxWidth].
  static BoxConstraints centeredMaxWidthConstraints(
    BuildContext context, {
    double ratio = UiConstants.chartWidthRatio,
    double? maxWidth,
  }) {
    return BoxConstraints(
        maxWidth: contentMaxWidth(context, ratio: ratio, maxWidth: maxWidth));
  }

  // Simple breakpoints (tweak as needed)
  static const double breakpointCompact = 600; // phones
  static const double breakpointMedium = 1024; // small tablets / landscape

  static bool isCompact(BuildContext context) =>
      width(context) < breakpointCompact;

  static bool isMedium(BuildContext context) =>
      width(context) >= breakpointCompact && width(context) < breakpointMedium;

  static bool isExpanded(BuildContext context) =>
      width(context) >= breakpointMedium;

  /// Returns one of the provided values based on size class.
  static T responsive<T>(BuildContext context,
      {required T compact, T? medium, T? expanded}) {
    if (isExpanded(context) && expanded != null) return expanded;
    if (isMedium(context) && medium != null) return medium;
    return compact;
  }
}
