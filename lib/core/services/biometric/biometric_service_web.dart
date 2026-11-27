import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'biometric_service_contract.dart';

BiometricService createPlatformBiometricService() => WebBiometricService();

/// Web implementation backed by the WebAuthn platform authenticator (Touch ID,
/// Windows Hello, Android biometrics, ...).
///
/// This is a local convenience gate equivalent to `local_auth` on mobile: the
/// credential never reaches the backend, so it does not replace the API token
/// checks. It only works in a secure context (HTTPS or localhost).
class WebBiometricService implements BiometricService {
  static const String _enabledKey = 'biometric_login_enabled';
  static const String _credentialKey = 'biometric_login_credential_id';
  static const int _timeoutMs = 60000;

  final FlutterSecureStorage _storage;

  WebBiometricService({
    FlutterSecureStorage storage = const FlutterSecureStorage(),
  }) : _storage = storage;

  @override
  Future<bool> isSupported() async {
    try {
      if (!_window.isSecureContext) {
        return false;
      }
      if (!globalContext.has('PublicKeyCredential')) {
        return false;
      }
      final container = _window.navigator.credentials;
      if (container == null) {
        return false;
      }
      final constructor = globalContext['PublicKeyCredential'];
      if (constructor == null) {
        return false;
      }
      final available = await (constructor as JSObject)
          .callMethod<JSPromise<JSBoolean>>(
            'isUserVerifyingPlatformAuthenticatorAvailable'.toJS,
          )
          .toDart;
      return available.toDart;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> isEnabled() async {
    try {
      final enabled = await _storage.read(key: _enabledKey) == 'true';
      if (!enabled) {
        return false;
      }
      // Without a credential the flag cannot be honoured, so treat it as off.
      return (await _storage.read(key: _credentialKey))?.isNotEmpty ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> enable({required String reason}) async {
    if (!await isSupported()) {
      return false;
    }
    final credential = await _storage.read(key: _credentialKey);
    final authenticated = credential == null
        ? await _registerCredential()
        : await authenticate(reason: reason);
    if (!authenticated) {
      return false;
    }
    try {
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
      await _storage.delete(key: _credentialKey);
    } catch (_) {
      // Ignore storage failures.
    }
  }

  @override
  Future<bool> authenticate({required String reason}) async {
    try {
      final stored = await _storage.read(key: _credentialKey);
      if (stored == null || stored.isEmpty) {
        return false;
      }
      final credentialId = base64Url.decode(stored);
      final options =
          <String, Object?>{
                'publicKey': <String, Object?>{
                  'challenge': _randomBytes(32).toJS,
                  'timeout': _timeoutMs,
                  'rpId': Uri.base.host,
                  'allowCredentials': <Object?>[
                    <String, Object?>{
                      'type': 'public-key',
                      'id': credentialId.toJS,
                    },
                  ],
                  'userVerification': 'required',
                },
              }.jsify()
              as JSObject;

      final result = await _window.navigator.credentials!.get(options).toDart;
      return result != null;
    } catch (_) {
      return false;
    }
  }

  Future<bool> _registerCredential() async {
    try {
      final options =
          <String, Object?>{
                'publicKey': <String, Object?>{
                  'challenge': _randomBytes(32).toJS,
                  'rp': <String, Object?>{
                    'name': 'Hodler',
                    'id': Uri.base.host,
                  },
                  'user': <String, Object?>{
                    'id': _randomBytes(16).toJS,
                    'name': 'hodler-user',
                    'displayName': 'Hodler user',
                  },
                  'pubKeyCredParams': <Object?>[
                    <String, Object?>{'type': 'public-key', 'alg': -7},
                    <String, Object?>{'type': 'public-key', 'alg': -257},
                  ],
                  'timeout': _timeoutMs,
                  'attestation': 'none',
                  'authenticatorSelection': <String, Object?>{
                    'authenticatorAttachment': 'platform',
                    'userVerification': 'required',
                    'residentKey': 'preferred',
                  },
                },
              }.jsify()
              as JSObject;

      final result = await _window.navigator.credentials!
          .create(options)
          .toDart;
      if (result == null) {
        return false;
      }
      final rawId = (result as _Credential).rawId;
      final bytes = _rawIdBytes(rawId);
      if (bytes == null || bytes.isEmpty) {
        return false;
      }
      await _storage.write(key: _credentialKey, value: base64Url.encode(bytes));
      return true;
    } catch (_) {
      return false;
    }
  }

  static Uint8List? _rawIdBytes(JSAny? rawId) {
    if (rawId == null) {
      return null;
    }
    if (rawId.isA<JSArrayBuffer>()) {
      return (rawId as JSArrayBuffer).toDart.asUint8List();
    }
    if (rawId.isA<JSUint8Array>()) {
      return (rawId as JSUint8Array).toDart;
    }
    return null;
  }

  static Uint8List _randomBytes(int length) {
    final random = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => random.nextInt(256)),
    );
  }
}

@JS('window')
external _Window get _window;

extension type _Window(JSObject _) implements JSObject {
  external _Navigator get navigator;
  external bool get isSecureContext;
}

extension type _Navigator(JSObject _) implements JSObject {
  external _CredentialsContainer? get credentials;
}

extension type _CredentialsContainer(JSObject _) implements JSObject {
  external JSPromise<JSObject?> create(JSObject options);
  external JSPromise<JSObject?> get(JSObject options);
}

extension type _Credential(JSObject _) implements JSObject {
  external JSAny? get rawId;
}
