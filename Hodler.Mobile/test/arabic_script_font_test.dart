import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/theme.dart';

/// Inter has no Arabic glyphs and the web CSP blocks Flutter's runtime Noto
/// fallback, so the Arabic and Persian locales depend on the bundled
/// NotoSansArabic family reaching every text style.
void main() {
  for (final entry in {
    'dark': AppThemes.darkTheme,
    'light': AppThemes.lightTheme,
  }.entries) {
    final theme = entry.value;

    test('${entry.key}: every text theme style falls back to NotoSansArabic',
        () {
      final styles = <String, TextStyle?>{
        'displayLarge': theme.textTheme.displayLarge,
        'headlineMedium': theme.textTheme.headlineMedium,
        'titleMedium': theme.textTheme.titleMedium,
        'titleSmall': theme.textTheme.titleSmall,
        'bodyLarge': theme.textTheme.bodyLarge,
        'bodyMedium': theme.textTheme.bodyMedium,
        'bodySmall': theme.textTheme.bodySmall,
        'labelLarge': theme.textTheme.labelLarge,
        'labelSmall': theme.textTheme.labelSmall,
      };
      for (final style in styles.entries) {
        expect(
          style.value?.fontFamilyFallback,
          contains('NotoSansArabic'),
          reason: style.key,
        );
      }
    });

    test('${entry.key}: styles applied without merging keep the fallback', () {
      expect(
        theme.appBarTheme.titleTextStyle?.fontFamilyFallback,
        contains('NotoSansArabic'),
      );
      expect(
        theme.elevatedButtonTheme.style?.textStyle
            ?.resolve(<WidgetState>{})
            ?.fontFamilyFallback,
        contains('NotoSansArabic'),
      );
    });
  }

  test('monospace figures fall back to NotoSansArabic too', () {
    expect(
      AppThemes.mono(12, Colors.white).fontFamilyFallback,
      contains('NotoSansArabic'),
    );
  });

  test('the NotoSansArabic family is bundled with every weight it declares',
      () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('family: NotoSansArabic'));
    for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
      final asset = 'assets/fonts/NotoSansArabic-$weight.ttf';
      expect(pubspec, contains(asset));
      expect(File(asset).existsSync(), isTrue, reason: asset);
    }
  });
}
