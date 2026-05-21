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

  static const IconData defaultIcon = Icons.currency_bitcoin;

  static List<IconData> get allIcons => List.unmodifiable(_walletIcons);

  static String toCodePoint(int index) => index.toString();

  static IconData fromCodePoint(String icon) {
    if (icon.isEmpty) return defaultIcon;
    final index = int.tryParse(icon);
    if (index != null) {
      return _walletIcons[index % _walletIcons.length];
    }
    final hashCode = icon.codeUnits.fold<int>(0, (sum, c) => sum + c);
    return _walletIcons[hashCode % _walletIcons.length];
  }
}
