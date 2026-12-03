import 'package:flutter/widgets.dart';
import 'package:hodler/core/constants/ui_constants.dart';

class MediaQueryService {
  static Size size(BuildContext context) => MediaQuery.of(context).size;
  static double width(BuildContext context) => size(context).width;
  static double height(BuildContext context) => size(context).height;
  static EdgeInsets padding(BuildContext context) =>
      MediaQuery.of(context).padding;
  static double devicePixelRatio(BuildContext context) =>
      MediaQuery.of(context).devicePixelRatio;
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

  static BoxConstraints centeredMaxWidthConstraints(
    BuildContext context, {
    double ratio = UiConstants.chartWidthRatio,
    double? maxWidth,
  }) {
    return BoxConstraints(
        maxWidth: contentMaxWidth(context, ratio: ratio, maxWidth: maxWidth));
  }

  static const double breakpointCompact = 600;
  static const double breakpointMedium = 1024;
  static bool isCompact(BuildContext context) =>
      width(context) < breakpointCompact;
  static bool isMedium(BuildContext context) =>
      width(context) >= breakpointCompact && width(context) < breakpointMedium;
  static bool isExpanded(BuildContext context) =>
      width(context) >= breakpointMedium;
  static T responsive<T>(BuildContext context,
      {required T compact, T? medium, T? expanded}) {
    if (isExpanded(context) && expanded != null) return expanded;
    if (isMedium(context) && medium != null) return medium;
    return compact;
  }
}
