import 'package:flutter/material.dart';

enum SupportedLocale {
  english('en', 'English', 'English', 'GB'),
  german('de', 'German', 'Deutsch', 'DE'),
  spanish('es', 'Spanish', 'Español', 'ES'),
  persian('fa', 'Persian', 'فارسی', 'IR'),
  arabic('ar', 'Arabic', 'العربية', 'EG');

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
  Locale get locale => Locale(code);
  static SupportedLocale? fromCode(String code) {
    try {
      return SupportedLocale.values.firstWhere((locale) => locale.code == code);
    } catch (e) {
      return null;
    }
  }

  static SupportedLocale? fromLocale(Locale locale) {
    return fromCode(locale.languageCode);
  }

  static SupportedLocale get defaultLocale => SupportedLocale.english;
  static List<Locale> get supportedLocales =>
      SupportedLocale.values.map((e) => e.locale).toList();
}
