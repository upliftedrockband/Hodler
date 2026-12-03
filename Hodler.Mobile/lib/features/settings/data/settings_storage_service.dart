import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The subset of account settings that is cached locally so the app can apply
/// the user's preferences before (or without) an authenticated session.
class CachedSettings {
  final ThemeMode themeMode;
  final String languageCode;
  final String displayCurrencyCode;
  final int taxExemptionHoldingPeriod;

  const CachedSettings({
    required this.themeMode,
    required this.languageCode,
    required this.displayCurrencyCode,
    required this.taxExemptionHoldingPeriod,
  });

  static const CachedSettings defaults = CachedSettings(
    themeMode: ThemeMode.dark,
    languageCode: 'en',
    displayCurrencyCode: 'USD',
    taxExemptionHoldingPeriod: 1,
  );

  CachedSettings copyWith({
    ThemeMode? themeMode,
    String? languageCode,
    String? displayCurrencyCode,
    int? taxExemptionHoldingPeriod,
  }) {
    return CachedSettings(
      themeMode: themeMode ?? this.themeMode,
      languageCode: languageCode ?? this.languageCode,
      displayCurrencyCode: displayCurrencyCode ?? this.displayCurrencyCode,
      taxExemptionHoldingPeriod:
          taxExemptionHoldingPeriod ?? this.taxExemptionHoldingPeriod,
    );
  }

  factory CachedSettings.fromJson(Map<String, dynamic> json) {
    return CachedSettings(
      themeMode: _parseTheme(json['theme'] as String?),
      languageCode: json['language'] as String? ?? defaults.languageCode,
      displayCurrencyCode:
          json['displayCurrency'] as String? ?? defaults.displayCurrencyCode,
      taxExemptionHoldingPeriod:
          json['taxExemptionHoldingPeriod'] as int? ??
          defaults.taxExemptionHoldingPeriod,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'theme': _themeName(themeMode),
      'language': languageCode,
      'displayCurrency': displayCurrencyCode,
      'taxExemptionHoldingPeriod': taxExemptionHoldingPeriod,
    };
  }

  static ThemeMode _parseTheme(String? theme) => switch (theme) {
    'Light' => ThemeMode.light,
    'Dark' => ThemeMode.dark,
    'System' => ThemeMode.system,
    _ => defaults.themeMode,
  };

  static String _themeName(ThemeMode theme) => switch (theme) {
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
    ThemeMode.system => 'System',
  };
}

abstract class SettingsStorageService {
  Future<CachedSettings?> getSettings();
  Future<void> saveSettings(CachedSettings settings);
  Future<void> clearSettings();
}

class SettingsStorageServiceImpl implements SettingsStorageService {
  static const String _settingsKey = 'cached_account_settings';
  final FlutterSecureStorage _secureStorage;

  SettingsStorageServiceImpl() : _secureStorage = const FlutterSecureStorage();

  @override
  Future<CachedSettings?> getSettings() async {
    try {
      final raw = await _secureStorage.read(key: _settingsKey);
      if (raw == null || raw.isEmpty) {
        return null;
      }
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      return CachedSettings.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> saveSettings(CachedSettings settings) async {
    try {
      await _secureStorage.write(
        key: _settingsKey,
        value: jsonEncode(settings.toJson()),
      );
    } catch (_) {
      // A storage failure must not break the settings update itself.
    }
  }

  @override
  Future<void> clearSettings() async {
    try {
      await _secureStorage.delete(key: _settingsKey);
    } catch (_) {
      // Ignore storage failures.
    }
  }
}
