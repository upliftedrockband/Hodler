import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocaleProvider extends ChangeNotifier {
  Locale _locale = const Locale('en');
  final FlutterSecureStorage _storage = const FlutterSecureStorage();
  static const String _languageKey = 'selected_language';

  Locale get locale => _locale;

  LocaleProvider() {
    _loadLocale();
  }

  Future<void> _loadLocale() async {
    try {
      final languageCode = await _storage.read(key: _languageKey);
      if (languageCode != null && languageCode.isNotEmpty) {
        _locale = Locale(languageCode);
        notifyListeners();
      }
    } catch (e) {
      // If there's an error loading, use default locale
      _locale = const Locale('en');
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    
    _locale = locale;
    await _storage.write(key: _languageKey, value: locale.languageCode);
    notifyListeners();
  }

  void clearLocale() {
    _locale = const Locale('en');
    _storage.delete(key: _languageKey);
    notifyListeners();
  }
}
