import 'package:flutter/material.dart';

/// The horizontal lockup (mark beside the wordmark), kept for wide, low-height
/// placements. Spacious screens use [HodlerLogoStacked] instead.
///
/// The wordmark is light (it is cut from the dark app-icon canvas), so it only
/// belongs on dark surfaces. App bars pair [HodlerLogoMark] with the themed
/// product name instead.
class HodlerLogoLockup extends StatelessWidget {
  final double height;

  const HodlerLogoLockup({super.key, this.height = 80});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Hodler',
      image: true,
      child: Image.asset(
        'assets/logo/hodler_logo.png',
        height: height,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

/// The vertical lockup — mark above the wordmark — for spacious surfaces such
/// as the auth screens and the README hero.
///
/// Like [HodlerLogoLockup] the wordmark is light, so this belongs only on dark
/// surfaces. Light surfaces get the app bar treatment (mark plus themed text)
/// or the `hodler-lockup-stacked-on-light` artwork.
class HodlerLogoStacked extends StatelessWidget {
  final double height;

  const HodlerLogoStacked({super.key, this.height = 140});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Hodler',
      image: true,
      child: Image.asset(
        'assets/logo/hodler_logo_stacked.png',
        height: height,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

/// The square app mark: the orange tile with the dark "H".
class HodlerLogoMark extends StatelessWidget {
  final double size;

  const HodlerLogoMark({super.key, this.size = 30});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/logo/hodler_mark.png',
      width: size,
      height: size,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}
