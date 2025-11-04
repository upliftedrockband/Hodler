import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:identity_demo/core/theme/app_theme_extensions.dart';
import 'package:identity_demo/core/utils/theme.dart';

void main() {
  testWidgets('Theme extensions are available via Theme.of(context)',
      (tester) async {
    // Build a minimal app using the light theme
    await tester.pumpWidget(
      MaterialApp(
        theme: AppThemes.lightTheme,
        home: Builder(
          builder: (context) {
            final spacing = Theme.of(context).extension<AppSpacing>();
            final radii = Theme.of(context).extension<AppRadii>();
            final sizes = Theme.of(context).extension<AppSizes>();
            final insets = Theme.of(context).extension<AppInsets>();

            // Basic runtime checks
            expect(spacing, isNotNull);
            expect(radii, isNotNull);
            expect(sizes, isNotNull);
            expect(insets, isNotNull);

            // Use getters to ensure extensions are wired into ThemeData
            expect(context.spacing.md, greaterThan(0));
            expect(context.radii.md, greaterThan(0));
            expect(context.sizes.inputHeight, greaterThan(0));
            expect(context.insets.lg, isA<EdgeInsets>());

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  });
}
