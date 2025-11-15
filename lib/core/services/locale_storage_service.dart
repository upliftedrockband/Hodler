import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/supported_locale.dart';

abstract class LocaleStorageService {
  Future<SupportedLocale?> getLocale();
  Future<void> setLocale(SupportedLocale locale);
  Future<void> clearLocale();
}

class LocaleStorageServiceImpl implements LocaleStorageService {
  static const String _languageKey = 'selected_language';
  final FlutterSecureStorage _secureStorage;

  LocaleStorageServiceImpl() 
      : _secureStorage = const FlutterSecureStorage();

  @override
  Future<SupportedLocale?> getLocale() async {
    try {
      final languageCode = await _secureStorage.read(key: _languageKey);
      
      if (languageCode != null && languageCode.isNotEmpty) {
        return SupportedLocale.fromCode(languageCode);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> setLocale(SupportedLocale locale) async {
    try {
      await _secureStorage.write(key: _languageKey, value: locale.code);
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> clearLocale() async {
    try {
      await _secureStorage.delete(key: _languageKey);
    } catch (e) {
      rethrow;
    }
  }
}
