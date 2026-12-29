import 'dart:async';
import 'dart:convert';
import 'dart:io' show Platform;

import 'package:local_auth/local_auth.dart';

import 'biometric_service_contract.dart';
import 'secure_key_value_store.dart';

BiometricService createPlatformBiometricService() => MobileBiometricService();

class MobileBiometricService implements BiometricService {
  static const String _accountsKey = 'biometric_login_accounts';
  static const String _legacyEnabledKey = 'biometric_login_enabled';
  static const String _legacyAccountKey = 'biometric_login_account_key';

  final LocalAuthentication _auth;
  final SecureKeyValueStore _storage;
  final Future<bool> Function(String reason)? _authenticator;
  final Future<bool> Function()? _supportChecker;
  Future<void> _pendingWrite = Future.value();

  MobileBiometricService({
    LocalAuthentication? auth,
    SecureKeyValueStore? storage,
    Future<bool> Function(String reason)? authenticator,
    Future<bool> Function()? supportChecker,
  }) : _auth = auth ?? LocalAuthentication(),
       _storage = storage ?? const FlutterSecureKeyValueStore(),
       _authenticator = authenticator,
       _supportChecker = supportChecker;

  @override
  bool get isAvailableOnPlatform => Platform.isAndroid || Platform.isIOS;

  @override
  Future<bool> isSupported() async {
    final supportChecker = _supportChecker;
    if (supportChecker != null) {
      try {
        return await supportChecker();
      } catch (_) {
        return false;
      }
    }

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
  Future<Set<String>> enrolledAccountKeys() async {
    final accounts = await _readAccounts();
    await _deleteLegacyKeys();
    return accounts;
  }

  @override
  Future<bool> isEnabledFor(String accountKey) async {
    final key = _normalize(accountKey);
    if (key == null) {
      return false;
    }
    return (await enrolledAccountKeys()).contains(key);
  }

  @override
  Future<BiometricEnableOutcome> enable({
    required String accountKey,
    required String reason,
  }) async {
    final key = _normalize(accountKey);
    if (key == null) {
      return BiometricEnableOutcome.failed;
    }
    if (await isEnabledFor(key)) {
      return BiometricEnableOutcome.enabled;
    }
    if (!await isSupported()) {
      return BiometricEnableOutcome.unsupported;
    }
    if (!await authenticate(reason: reason)) {
      return BiometricEnableOutcome.cancelled;
    }

    try {
      await _serialized(() async {
        final accounts = await _readAccounts();
        accounts.add(key);
        await _writeAccounts(accounts);
      });
      return BiometricEnableOutcome.enabled;
    } catch (_) {
      return BiometricEnableOutcome.failed;
    }
  }

  @override
  Future<bool> disable(String accountKey) async {
    final key = _normalize(accountKey);
    if (key == null) {
      return false;
    }

    try {
      return await _serialized(() async {
        final accounts = await _readAccounts();
        if (!accounts.remove(key)) {
          return false;
        }
        await _writeAccounts(accounts);
        return true;
      });
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    final override = _authenticator;
    if (override != null) {
      try {
        return await override(reason);
      } catch (_) {
        return false;
      }
    }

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

  String? _normalize(String accountKey) {
    final key = accountKey.trim().toLowerCase();
    return key.isEmpty ? null : key;
  }

  Future<Set<String>> _readAccounts() async {
    try {
      final raw = await _storage.read(_accountsKey);
      if (raw == null || raw.isEmpty) {
        return <String>{};
      }
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        await _storage.delete(_accountsKey);
        return <String>{};
      }
      return decoded
          .whereType<String>()
          .map((value) => value.trim().toLowerCase())
          .where((value) => value.isNotEmpty)
          .toSet();
    } catch (_) {
      // A corrupt enrollment document must never crash the app or lock a
      // different account; start from an empty set.
      try {
        await _storage.delete(_accountsKey);
      } catch (_) {}
      return <String>{};
    }
  }

  Future<void> _writeAccounts(Set<String> accounts) async {
    if (accounts.isEmpty) {
      await _storage.delete(_accountsKey);
      return;
    }
    final sorted = accounts.toList()..sort();
    await _storage.write(_accountsKey, jsonEncode(sorted));
  }

  Future<void> _deleteLegacyKeys() async {
    try {
      await _storage.delete(_legacyEnabledKey);
      await _storage.delete(_legacyAccountKey);
    } catch (_) {
      // Best-effort cleanup only.
    }
  }

  Future<T> _serialized<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _pendingWrite = _pendingWrite.then((_) async {
      try {
        completer.complete(await action());
      } catch (error, stackTrace) {
        completer.completeError(error, stackTrace);
      }
    });
    return completer.future;
  }
}
