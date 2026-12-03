import 'package:flutter/material.dart';
import 'package:world_flags/world_flags.dart';

class FlagIcon extends StatelessWidget {
  final String countryCode;
  final double size;

  const FlagIcon({super.key, required this.countryCode, this.size = 24});

  @override
  Widget build(BuildContext context) {
    // The euro is a currency union, not a country, so it maps to the European
    // Union flag rather than to a member state's national flag.
    if (countryCode.toUpperCase() == 'EU') {
      return ClipOval(
        child: SizedBox.square(
          dimension: size,
          child: const MultiElementFlag(flagEurProperties),
        ),
      );
    }
    final country = switch (countryCode.toUpperCase()) {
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
      'NO' => const CountryNor(),
      'RO' => const CountryRou(),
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
