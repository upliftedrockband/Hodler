import 'package:flutter/material.dart';
import 'package:world_flags/world_flags.dart';

class FlagIcon extends StatelessWidget {
  final String countryCode;
  final double size;

  const FlagIcon({super.key, required this.countryCode, this.size = 24});

  @override
  Widget build(BuildContext context) {
    // The euro is not a country, so it gets its own currency disc instead of a
    // national flag (which is what the package would otherwise give us).
    if (countryCode.toUpperCase() == 'EU') {
      return _EuroDisc(size: size);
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

/// A circular euro mark sized to match the flags beside it.
class _EuroDisc extends StatelessWidget {
  final double size;

  const _EuroDisc({required this.size});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: colors.outline),
      ),
      child: Text(
        '€',
        style: TextStyle(
          fontSize: size * 0.55,
          fontWeight: FontWeight.w700,
          height: 1,
          color: colors.onSurface,
        ),
      ),
    );
  }
}
