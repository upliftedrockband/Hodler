import 'package:flutter/widgets.dart';
import 'package:hodler/core/constants/ui_constants.dart';
import 'package:hodler/core/services/media_query_service.dart';

class ResponsiveMaxWidth extends StatelessWidget {
  final Widget child;
  final double ratio;
  final double? maxWidth;
  final Alignment alignment;
  const ResponsiveMaxWidth({
    super.key,
    required this.child,
    this.ratio = UiConstants.chartWidthRatio,
    this.maxWidth,
    this.alignment = Alignment.center,
  });
  @override
  Widget build(BuildContext context) {
    final width = MediaQueryService.contentMaxWidth(
      context,
      ratio: ratio,
      maxWidth: maxWidth,
    );
    return Align(
      alignment: alignment,
      child: SizedBox(width: width, child: child),
    );
  }
}
