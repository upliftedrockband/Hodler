import 'package:flutter/material.dart';

/// Supported locales in the application.
/// This enum eliminates magic strings and provides type safety for language codes.
enum SupportedLocale {
  english('en', 'English', 'English', '🇬🇧'),
  german('de', 'German', 'Deutsch', '🇩🇪'),
  spanish('es', 'Spanish', 'Español', '🇪🇸'),
  persian('fa', 'Persian', 'فارسی', '🇮🇷'),
  arabic('ar', 'Arabic', 'العربية', '🇪🇬');

  const SupportedLocale(
    this.code,
    this.name,
    this.nativeName,
    this.flag,
  );

  final String code;
  final String name;
  final String nativeName;
  final String flag;

  /// Get the Locale object for this supported locale
  Locale get locale => Locale(code);

  /// Get a SupportedLocale from a language code string
  /// Returns null if the code is not supported
  static SupportedLocale? fromCode(String code) {
    try {
      return SupportedLocale.values.firstWhere((locale) => locale.code == code);
    } catch (e) {
      return null;
    }
  }

  /// Get a SupportedLocale from a Locale object
  /// Returns null if the locale is not supported
  static SupportedLocale? fromLocale(Locale locale) {
    return fromCode(locale.languageCode);
  }

  /// Default locale (English)
  static SupportedLocale get defaultLocale => SupportedLocale.english;

  /// Get all supported locales as Locale objects
  static List<Locale> get supportedLocales =>
      SupportedLocale.values.map((e) => e.locale).toList();
}
