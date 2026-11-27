import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hodler/core/services/media_query_service.dart';
import 'package:hodler/core/theme/app_theme_extensions.dart';
import 'package:hodler/core/utils/theme.dart';

class MetricEntry {
  final String label;
  final String value;
  final IconData? icon;
  final Color? color;
  final Widget? subtitle;
  final VoidCallback? onTap;

  const MetricEntry(
    this.label,
    this.value, {
    this.icon,
    this.color,
    this.subtitle,
    this.onTap,
  });
}

class MetricsGrid extends StatelessWidget {
  final List<MetricEntry> metrics;
  final int Function(double width) columnsForWidth;

  const MetricsGrid({
    super.key,
    required this.metrics,
    this.columnsForWidth = _defaultColumns,
  });

  static int _defaultColumns(double w) =>
      w < MediaQueryService.breakpointCompact
          ? 2
          : w < MediaQueryService.breakpointMedium
              ? 3
              : 6;

  @override
  Widget build(BuildContext context) {
    final outline = Theme.of(context).colorScheme.outline;
    return LayoutBuilder(builder: (context, constraints) {
      final cols = columnsForWidth(constraints.maxWidth);
      final rows = (metrics.length / cols).ceil();
      return Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(context.radii.md),
          border: Border.all(color: outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (int r = 0; r < rows; r++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _buildRow(
                  row: r,
                  cols: cols,
                  rows: rows,
                  outlineColor: outline,
                ),
              ),
            ),
        ]),
      );
    });
  }

  List<Widget> _buildRow({
    required int row,
    required int cols,
    required int rows,
    required Color outlineColor,
  }) {
    final start = row * cols;
    final end = math.min(start + cols, metrics.length);
    final rowMetrics = metrics.sublist(start, end);

    return [
      for (int i = 0; i < rowMetrics.length; i++)
        Expanded(
          child: _Tile(
            rowMetrics[i],
            showRight: i < rowMetrics.length - 1,
            showBottom: row < rows - 1,
            outlineColor: outlineColor,
          ),
        ),
    ];
  }
}

class _Tile extends StatelessWidget {
  final MetricEntry metric;
  final bool showRight, showBottom;
  final Color outlineColor;

  const _Tile(this.metric,
      {required this.showRight,
      required this.showBottom,
      required this.outlineColor});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final spacing = context.spacing;
    final isDark = theme.brightness == Brightness.dark;
    return Material(
      color: isDark ? AppThemes.surfaceDark : AppThemes.surfaceLight,
      child: InkWell(
        hoverColor: cs.onSurface.withValues(alpha: 0.06),
        splashColor: cs.onSurface.withValues(alpha: 0.1),
        onTap: metric.onTap,
        child: Container(
          padding: EdgeInsets.fromLTRB(
            spacing.lg,
            spacing.md,
            spacing.lg,
            spacing.lg,
          ),
          decoration: BoxDecoration(
            border: Border(
              right:
                  showRight ? BorderSide(color: outlineColor) : BorderSide.none,
              bottom: showBottom
                  ? BorderSide(color: outlineColor)
                  : BorderSide.none,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Expanded(
                  child: Text(
                    metric.label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.12,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                ),
                if (metric.icon != null)
                  Icon(
                    metric.icon,
                    size: 14,
                    color: cs.onSurface.withValues(alpha: 0.4),
                  ),
              ]),
              spacing.gapSm,
              Text(
                metric.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  letterSpacing: -0.5,
                  color: metric.color ?? cs.onSurface,
                ),
              ),
              if (metric.subtitle != null) ...[
                spacing.gapXs,
                DefaultTextStyle(
                  style: AppThemes.mono(11, cs.onSurfaceVariant),
                  child: metric.subtitle!,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
