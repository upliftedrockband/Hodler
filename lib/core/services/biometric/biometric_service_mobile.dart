import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:local_auth/local_auth.dart';

import 'biometric_service_contract.dart';

BiometricService createPlatformBiometricService() => MobileBiometricService();

class MobileBiometricService implements BiometricService {
  static const String _enabledKey = 'biometric_login_enabled';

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
  Future<bool> isEnabled() async {
    try {
      return await _storage.read(key: _enabledKey) == 'true';
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> enable({required String reason}) async {
    if (!await isSupported()) {
      return false;
    }
    if (!await authenticate(reason: reason)) {
      return false;
    }
    await _setEnabled(true);
    return true;
  }

  @override
  Future<void> disable() => _setEnabled(false);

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

  Future<void> _setEnabled(bool enabled) async {
    try {
      if (enabled) {
        await _storage.write(key: _enabledKey, value: 'true');
      } else {
        await _storage.delete(key: _enabledKey);
      }
    } catch (_) {
      // A storage failure must not crash the settings screen.
    }
  }
}
