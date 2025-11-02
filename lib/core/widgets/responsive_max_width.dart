import 'package:flutter/widgets.dart';
import 'package:identity_demo/core/constants/ui_constants.dart';
import 'package:identity_demo/core/services/media_query_service.dart';

/// A simple wrapper that constrains its child to a responsive maximum width
/// derived from screen size, and optionally centers it.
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
