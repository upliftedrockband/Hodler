import 'package:flutter/material.dart';

/// The Hodler brand artwork, bundled from `assets/logo`.
///
/// The lockup's wordmark is light (it is cut from the dark app-icon canvas), so
/// it only belongs on dark surfaces such as the auth screen. App bars pair
/// [HodlerLogoMark] with the themed product name instead.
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
