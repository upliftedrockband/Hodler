import 'package:flutter/material.dart';
import 'package:world_flags/world_flags.dart';

class FlagIcon extends StatelessWidget {
  final String countryCode;
  final double size;

  const FlagIcon({super.key, required this.countryCode, this.size = 24});

  @override
  Widget build(BuildContext context) {
    final country = _countryFromCode(countryCode);
    if (country == null) return const SizedBox.shrink();
    return ClipOval(
      child: CountryFlag.simplified(
        country,
        height: size,
        width: size,
      ),
    );
  }

  static WorldCountry? _countryFromCode(String code) {
    switch (code.toUpperCase()) {
      case 'DE':
        return const CountryDeu();
      case 'US':
        return const CountryUsa();
      case 'CH':
        return const CountryChe();
      case 'GB':
        return const CountryGbr();
      case 'TR':
        return const CountryTur();
      case 'PL':
        return const CountryPol();
      case 'HU':
        return const CountryHun();
      case 'CZ':
        return const CountryCze();
      case 'SE':
        return const CountrySwe();
      case 'DK':
        return const CountryDnk();
      case 'ES':
        return const CountryEsp();
      case 'IR':
        return const CountryIrn();
      case 'EG':
        return const CountryEgy();
      default:
        return null;
    }
  }
}
