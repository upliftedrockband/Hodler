import 'package:flutter/material.dart';
import 'package:hodler/core/utils/theme.dart';

/// The one way an exchange brand mark is drawn: the connect sheet's picker and
/// configuration step, the connected-exchange row, the exchange details page
/// and the landing integration rail all use it.
///
/// A mark is an app icon. It fills a white plate edge to edge, so artwork that
/// carries its own dark background stays legible in the dark theme and the
/// exchange is recognised by its real icon rather than a padded badge.
class ExchangeLogo extends StatelessWidget {
  const ExchangeLogo({
    super.key,
    required this.logoPath,
    required this.name,
    this.size = 44,
  });

  /// The bundled square mark. Empty falls back to the initials.
  final String logoPath;

  /// Used for the initials fallback and for the semantics label of the mark.
  final String name;

  final double size;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final radius = BorderRadius.circular(size * 0.24);
    final fallback = ExchangeLogoInitials(name: name, size: size);

    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppThemes.surfaceLight,
        borderRadius: radius,
      ),
      // The hairline that keeps a white plate apart from a light card is drawn
      // over the mark, never as the decoration's own border: a decoration
      // border insets its child, which exposed a hairline of the plate around
      // every mark that already carries a dark background of its own.
      foregroundDecoration: isDark
          ? null
          : BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: theme.colorScheme.outline),
            ),
      child: logoPath.isEmpty
          ? fallback
          : Image.asset(
              logoPath,
              fit: BoxFit.cover,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
              errorBuilder: (context, error, stackTrace) => fallback,
            ),
    );
  }
}

/// Draws an exchange's initials on the plate for the few marks the app cannot
/// load. The ink is the contrast-safe orange for white surfaces, because the
/// plate is white in both themes.
class ExchangeLogoInitials extends StatelessWidget {
  const ExchangeLogoInitials({super.key, required this.name, this.size = 44});

  final String name;
  final double size;

  String get _initials {
    final letters = name.replaceAll(RegExp(r'[^A-Za-z0-9]'), '');
    if (letters.isEmpty) return '?';

    final buffer = StringBuffer(letters[0].toUpperCase());
    for (var index = 1; index < letters.length; index++) {
      final character = letters[index];
      if (character.toUpperCase() == character &&
          character.toLowerCase() != character) {
        buffer.write(character);
        break;
      }
    }

    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        _initials,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: AppThemes.fontFamily,
          color: AppThemes.primaryOnLight,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.32,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
