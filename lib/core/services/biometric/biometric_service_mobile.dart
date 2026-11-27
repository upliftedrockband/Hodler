import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import 'biometric_service_contract.dart';

BiometricService createPlatformBiometricService() => MobileBiometricService();

class MobileBiometricService implements BiometricService {
  static const String _enabledKey = 'biometric_login_enabled';
  static const String _accountKey = 'biometric_login_account_key';

  final LocalAuthentication _auth;
  final FlutterSecureStorage _storage;

  MobileBiometricService({
    LocalAuthentication? auth,
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _auth = auth ?? LocalAuthentication(),
       _storage = storage;

  @override
  Future<bool> isSupported() async {
    try {
      if (!await _auth.isDeviceSupported()) {
        return false;
      }
      final enrolled = await _auth.getAvailableBiometrics();
      return enrolled.isNotEmpty;
    } on LocalAuthException {
      return false;
    } catch (_) {
      // Devices without a biometric plugin (desktop, tests) are unsupported.
      return false;
    }
  }

  @override
  Future<String?> boundAccountKey() async {
    try {
      final enabled = await _storage.read(key: _enabledKey) == 'true';
      if (!enabled) {
        return null;
      }
      final accountKey = await _storage.read(key: _accountKey);
      if (accountKey == null || accountKey.isEmpty) {
        // Older installs have the flag but no owner. Treat them as unenrolled
        // instead of applying the enrollment to whichever account logs in next.
        return null;
      }
      return accountKey;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> isEnabledFor(String accountKey) async {
    if (accountKey.isEmpty) {
      return false;
    }
    return await boundAccountKey() == accountKey;
  }

  @override
  Future<bool> enable({
    required String accountKey,
    required String reason,
  }) async {
    if (accountKey.isEmpty || !await isSupported()) {
      return false;
    }
    if (!await authenticate(reason: reason)) {
      return false;
    }
    try {
      await _storage.write(key: _accountKey, value: accountKey);
      await _storage.write(key: _enabledKey, value: 'true');
    } catch (_) {
      return false;
    }
    return true;
  }

  @override
  Future<void> disable() async {
    try {
      await _storage.delete(key: _enabledKey);
      await _storage.delete(key: _accountKey);
    } catch (_) {
      // A storage failure must not crash the settings screen.
    }
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    try {
      return await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );
    } on LocalAuthException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
