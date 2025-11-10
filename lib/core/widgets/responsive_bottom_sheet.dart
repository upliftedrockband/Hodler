import 'package:flutter/material.dart';
import 'package:identity_demo/core/theme/app_theme_extensions.dart';
import 'package:identity_demo/core/widgets/responsive_max_width.dart';
import 'package:identity_demo/core/widgets/section_header.dart';

/// A responsive bottom sheet wrapper that provides consistent styling
/// and responsive max width for better display on larger screens
class ResponsiveBottomSheet extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;
  final bool isScrollable;
  final double? maxWidth;

  const ResponsiveBottomSheet({
    super.key,
    required this.title,
    required this.icon,
    required this.child,
    this.isScrollable = false,
    this.maxWidth = 600,
  });

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.radii.lg),
        ),
      ),
      child: SafeArea(
        child: ResponsiveMaxWidth(
          maxWidth: maxWidth,
          child: _buildContent(context),
        ),
      ),
    );

    return content;
  }

  Widget _buildContent(BuildContext context) {
    if (isScrollable) {
      return DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            child: _buildInnerContent(context),
          );
        },
      );
    }

    return _buildInnerContent(context);
  }

  Widget _buildInnerContent(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(context.spacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          context.spacing.gapLg,
          // Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SectionHeader(
                title: title,
                icon: icon,
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: Icon(Icons.close_rounded, size: context.sizes.iconLg),
              ),
            ],
          ),
          context.spacing.gapLg,
          // Content
          child,
          context.spacing.gapLg,
        ],
      ),
    );
  }
}
