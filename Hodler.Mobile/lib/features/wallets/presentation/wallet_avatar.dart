import 'package:flutter/material.dart';
import 'package:hodler/core/utils/wallet_icons.dart';

/// The wallet's avatar, in one place so the connect sheet, the avatar picker
/// and the wallet list never disagree.
///
/// Wallets imported from a hardware device default to the brand's official
/// mark on a white plate (dark artwork stays legible on the dark theme);
/// custom avatars are a tinted circle with the chosen glyph.
class WalletAvatar extends StatelessWidget {
  const WalletAvatar({
    super.key,
    required this.icon,
    required this.color,
    this.size = 44,
  });

  /// Stored avatar value: an icon index or a `brand:` code.
  final String icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final brandAsset = WalletIcons.brandAsset(icon);
    if (brandAsset != null) {
      final theme = Theme.of(context);
      return Container(
        width: size,
        height: size,
        padding: EdgeInsets.all(size * 0.16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(size * 0.27),
          // The plate stays white in both themes, so it always carries a
          // hairline to separate it from a light card.
          border: Border.all(
            color: theme.colorScheme.outline.withValues(alpha: 0.18),
          ),
        ),
        child: Image.asset(
          brandAsset,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
        ),
      );
    }

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Icon(
        WalletIcons.fromCodePoint(icon),
        size: size * 0.45,
        color: Colors.white,
      ),
    );
  }
}
