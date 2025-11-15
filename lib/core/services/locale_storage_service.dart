import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for persisting locale/language selection across platforms.
/// - On mobile: Uses FlutterSecureStorage (Keychain on iOS, KeyStore on Android)
/// - On web: Uses SharedPreferences (localStorage) since SecureStorage uses localStorage anyway
/// - On desktop: Uses FlutterSecureStorage (platform-specific secure storage)
///
/// Note: Language preference is not sensitive data, so using localStorage on web is acceptable.
abstract class LocaleStorageService {
  Future<String?> getLanguageCode();
  Future<void> setLanguageCode(String languageCode);
  Future<void> clearLanguageCode();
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
  Future<String?> getLanguageCode() async {
    try {
      if (_isWeb) {
        await _initSharedPreferences();
        return _sharedPreferences?.getString(_languageKey);
      } else {
        return await _secureStorage?.read(key: _languageKey);
      }
    } catch (e) {
      // Return null on error, will use default locale
      return null;
    }
  }

  @override
  Future<void> setLanguageCode(String languageCode) async {
    try {
      if (_isWeb) {
        await _initSharedPreferences();
        await _sharedPreferences?.setString(_languageKey, languageCode);
      } else {
        await _secureStorage?.write(key: _languageKey, value: languageCode);
      }
    } catch (e) {
      // Silently fail, language will not persist
    }
  }

  @override
  Future<void> clearLanguageCode() async {
    try {
      if (_isWeb) {
        await _initSharedPreferences();
        await _sharedPreferences?.remove(_languageKey);
      } else {
        await _secureStorage?.delete(key: _languageKey);
      }
    } catch (e) {
      // Silently fail
    }
  }
}
