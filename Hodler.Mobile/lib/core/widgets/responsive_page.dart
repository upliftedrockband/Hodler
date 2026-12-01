import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:hodler/core/services/media_query_service.dart';

/// A centered, width-capped page body shared by settings screens.
///
/// Content is centered horizontally (never left stranded against one edge of a
/// wide screen) and the available width grows with the breakpoint:
/// compact (< 600) uses 16 px gutters, medium (600–1023) uses 24 px and
/// expanded (>= 1024) uses 32 px. The content itself is capped at [maxWidth]
/// so it stays readable on very wide monitors while still filling laptops.
class ResponsivePageBody extends StatelessWidget {
  final Widget child;
  final double maxWidth;
  final EdgeInsets? padding;

  const ResponsivePageBody({
    super.key,
    required this.child,
    this.maxWidth = 1400,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewportWidth = constraints.maxWidth;
        final horizontal = viewportWidth >= MediaQueryService.breakpointMedium
            ? 32.0
            : viewportWidth >= MediaQueryService.breakpointCompact
                ? 24.0
                : 16.0;
        final effectivePadding =
            padding ?? EdgeInsets.symmetric(horizontal: horizontal);
        final availableWidth = viewportWidth - effectivePadding.horizontal;
        final contentWidth = availableWidth < 0
            ? 0.0
            : (availableWidth > maxWidth ? maxWidth : availableWidth);

        return Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: effectivePadding,
            child: SizedBox(width: contentWidth, child: child),
          ),
        );
      },
    );
  }
}

/// Arranges [children] into a responsive grid.
///
/// It renders one column on compact screens and [mediumColumns] /
/// [expandedColumns] side by side from the 600 px / 1024 px breakpoints.
///
/// Rows are filled left-to-right. When the final row is only partially filled,
/// its items expand to share the full width instead of leaving an empty cell —
/// a single trailing item spans the whole row, exactly like the metrics grid.
class ResponsiveColumns extends StatelessWidget {
  final List<Widget> children;
  final int compactColumns;
  final int mediumColumns;
  final int expandedColumns;
  final double spacing;

  const ResponsiveColumns({
    super.key,
    required this.children,
    this.compactColumns = 1,
    this.mediumColumns = 2,
    this.expandedColumns = 2,
    this.spacing = 16,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columnsCount = width >= MediaQueryService.breakpointMedium
            ? expandedColumns
            : width >= MediaQueryService.breakpointCompact
                ? mediumColumns
                : compactColumns;

        if (columnsCount <= 1 || children.length <= 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _spacedVertically(children),
          );
        }

        final rows = <Widget>[];
        for (var start = 0; start < children.length; start += columnsCount) {
          final end = math.min(start + columnsCount, children.length);
          final rowItems = children.sublist(start, end);
          rows.add(
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < rowItems.length; i++) ...[
                    if (i > 0) SizedBox(width: spacing),
                    // Each item shares the row width equally. A partial last
                    // row therefore stretches its single/remaining items.
                    Expanded(child: rowItems[i]),
                  ],
                ],
              ),
            ),
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: _spacedVertically(rows),
        );
      },
    );
  }

  List<Widget> _spacedVertically(List<Widget> items) {
    final result = <Widget>[];
    for (var i = 0; i < items.length; i++) {
      if (i > 0) result.add(SizedBox(height: spacing));
      result.add(items[i]);
    }
    return result;
  }
}
