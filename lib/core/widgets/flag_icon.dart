import 'package:flutter/material.dart';
import 'package:world_flags/world_flags.dart';

class FlagIcon extends StatelessWidget {
  final String countryCode;
  final double size;

  const FlagIcon({super.key, required this.countryCode, this.size = 24});

  @override
  Widget build(BuildContext context) {
    final country = switch (countryCode.toUpperCase()) {
      'EU' => const CountryDeu(),
      'DE' => const CountryDeu(),
      'US' => const CountryUsa(),
      'CH' => const CountryChe(),
      'GB' => const CountryGbr(),
      'TR' => const CountryTur(),
      'PL' => const CountryPol(),
      'HU' => const CountryHun(),
      'CZ' => const CountryCze(),
      'SE' => const CountrySwe(),
      'DK' => const CountryDnk(),
      'ES' => const CountryEsp(),
      'EG' => const CountryEgy(),
      'IR' => const CountryIrn(),
      _ => null,
    };
    if (country == null) return const SizedBox.shrink();
    return ClipOval(
      child: CountryFlag.simplified(country, height: size, width: size),
    );
  }
}
