import 'package:flutter/material.dart';

class WalletIcons {
  const WalletIcons._();

  static const List<IconData> _walletIcons = [
    Icons.currency_bitcoin,
    Icons.account_balance_wallet,
    Icons.pets,
    Icons.auto_awesome,
    Icons.workspace_premium,
    Icons.local_pizza,
    Icons.lunch_dining,
    Icons.fastfood,
    Icons.donut_large,
    Icons.icecream,
    Icons.local_dining,
    Icons.diamond,
    Icons.rocket_launch,
    Icons.favorite,
    Icons.local_fire_department,
    Icons.bolt,
    Icons.account_balance,
    Icons.monetization_on,
    Icons.key,
    Icons.lock,
    Icons.notifications,
    Icons.credit_card,
    Icons.emoji_events,
    Icons.palette,
    Icons.smart_toy,
    Icons.dark_mode,
  ];

  /// A wallet without a brand mark (manual address entry) starts on the
  /// Bitcoin glyph; hardware wallets default to their own brand mark instead.
  static const IconData defaultIcon = Icons.currency_bitcoin;

  /// [defaultIcon]'s stored representation, since the backend keeps the icon
  /// as an index into [_walletIcons].
  static const String defaultCodePoint = '0';

  /// Prefix for icon values that name a wallet brand rather than an icon
  /// index, e.g. `brand:bitbox`. Brand avatars render the official mark.
  static const String brandPrefix = 'brand:';

  static const Map<String, String> _brandAssets = {
    'brand:bitbox': 'assets/images/wallets/bitbox.png',
    'brand:coldcard': 'assets/images/wallets/coldcard.png',
    'brand:ledger': 'assets/images/wallets/ledger.png',
    'brand:trezor': 'assets/images/wallets/trezor.png',
    'brand:keystone': 'assets/images/wallets/keystone.png',
    'brand:liana': 'assets/images/wallets/liana.png',
  };

  static List<IconData> get allIcons => List.unmodifiable(_walletIcons);

  static String toCodePoint(int index) => index.toString();

  /// The stored icon value for a wallet brand, or null when the brand has no
  /// official mark in the app.
  static String? brandCode(String brand) {
    final code = '$brandPrefix$brand';
    return _brandAssets.containsKey(code) ? code : null;
  }

  /// The brand mark for a stored icon value, or null for a custom icon.
  static String? brandAsset(String icon) => _brandAssets[icon];

  static bool isBrand(String icon) => _brandAssets.containsKey(icon);

  static IconData fromCodePoint(String icon) {
    if (icon.isEmpty) return defaultIcon;
    final index = int.tryParse(icon);
    if (index != null) {
      return _walletIcons[index % _walletIcons.length];
    }
    if (icon.startsWith(brandPrefix)) return defaultIcon;
    final hashCode = icon.codeUnits.fold<int>(0, (sum, c) => sum + c);
    return _walletIcons[hashCode % _walletIcons.length];
  }
}
