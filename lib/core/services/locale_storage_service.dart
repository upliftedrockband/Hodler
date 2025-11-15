import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/supported_locale.dart';

/// Service for persisting locale/language selection across platforms.
/// - On mobile: Uses FlutterSecureStorage (Keychain on iOS, KeyStore on Android)
/// - On web: Uses SharedPreferences (localStorage) since SecureStorage uses localStorage anyway
/// - On desktop: Uses FlutterSecureStorage (platform-specific secure storage)
///
/// Note: Language preference is not sensitive data, so using localStorage on web is acceptable.
abstract class LocaleStorageService {
  Future<SupportedLocale?> getLocale();
  Future<void> setLocale(SupportedLocale locale);
  Future<void> clearLocale();
}

class LocaleStorageServiceImpl implements LocaleStorageService {
  static const String _languageKey = 'selected_language';
  
  // For web, use SharedPreferences (which uses localStorage)
  // For mobile/desktop, use FlutterSecureStorage
  final bool _isWeb = kIsWeb;
  FlutterSecureStorage? _secureStorage;
  SharedPreferences? _sharedPreferences;

  LocaleStorageServiceImpl() {
    if (!_isWeb) {
      _secureStorage = const FlutterSecureStorage();
    }
  }

  Future<void> _initSharedPreferences() async {
    if (_isWeb && _sharedPreferences == null) {
      _sharedPreferences = await SharedPreferences.getInstance();
    }
  }

  @override
  Future<SupportedLocale?> getLocale() async {
    try {
      String? languageCode;
      if (_isWeb) {
        await _initSharedPreferences();
        languageCode = _sharedPreferences?.getString(_languageKey);
      } else {
        if (_secureStorage == null) {
          throw Exception('Secure storage not initialized');
        }
        languageCode = await _secureStorage!.read(key: _languageKey);
      }
      
      if (languageCode != null && languageCode.isNotEmpty) {
        return SupportedLocale.fromCode(languageCode);
      }
      return null;
    } catch (e) {
      // Return null on error, will use default locale
      return null;
    }
  }

  @override
  Future<void> setLocale(SupportedLocale locale) async {
    try {
      if (_isWeb) {
        await _initSharedPreferences();
        if (_sharedPreferences == null) {
          throw Exception('SharedPreferences not initialized');
        }
        await _sharedPreferences!.setString(_languageKey, locale.code);
      } else {
        if (_secureStorage == null) {
          throw Exception('Secure storage not initialized');
        }
        await _secureStorage!.write(key: _languageKey, value: locale.code);
      }
    } catch (e) {
      // Rethrow to allow error handling in bloc
      rethrow;
    }
  }

  @override
  Future<void> clearLocale() async {
    try {
      if (_isWeb) {
        await _initSharedPreferences();
        if (_sharedPreferences == null) {
          throw Exception('SharedPreferences not initialized');
        }
        await _sharedPreferences!.remove(_languageKey);
      } else {
        if (_secureStorage == null) {
          throw Exception('Secure storage not initialized');
        }
        await _secureStorage!.delete(key: _languageKey);
      }
    } catch (e) {
      // Rethrow to allow error handling in bloc
      rethrow;
    }
  }
}
