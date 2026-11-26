import 'dart:js_interop';

import 'package:flutter/foundation.dart';

import '../../domain/wallet_connector_exception.dart';
import 'bitbox_connector_base.dart';

/// The small Promise API exposed by `web/bitbox02_bridge.js`.
extension type _BitBoxBridge._(JSObject _) implements JSObject {
  external JSPromise<_BitBoxResult> getBitcoinAddress(JSFunction onPairingCode);
}

extension type _BitBoxResult._(JSObject _) implements JSObject {
  external JSArray<JSString>? get addresses;
  external _BitBoxError? get error;
}

extension type _BitBoxError._(JSObject _) implements JSObject {
  external String? get code;
  external String? get message;
}

@JS('HodlerBitBox')
external _BitBoxBridge? get _bitBoxBridge;

class WebBitBoxConnector implements BitBoxConnector {
  const WebBitBoxConnector();

  @override
  Future<List<String>> getBitcoinAddress({
    void Function(String code)? onPairingCode,
  }) async {
    final bridge = _bitBoxBridge;
    if (bridge == null) {
      throw const WalletConnectorException(WalletConnectorFailure.unavailable);
    }

    final onCode = ((JSString code) {
      onPairingCode?.call(code.toDart);
    }).toJS;

    try {
      // The bridge resolves with either `addresses` or a structured `error`,
      // so JS exceptions never lose their failure reason in interop.
      final result = await bridge.getBitcoinAddress(onCode).toDart;
      final error = result.error;
      if (error != null) {
        throw WalletConnectorException(_failureFor(error.code), error.message);
      }

      final addresses =
          result.addresses?.toDart
              .map((address) => address.toDart.trim())
              .where((address) => address.isNotEmpty)
              .toList(growable: false) ??
          const <String>[];
      if (addresses.isEmpty) {
        throw const WalletConnectorException(WalletConnectorFailure.noAddress);
      }
      return List.unmodifiable(addresses);
    } on WalletConnectorException {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('BitBox web connection failed: $error\n$stackTrace');
      throw WalletConnectorException(WalletConnectorFailure.unavailable, error);
    }
  }

  static WalletConnectorFailure _failureFor(String? code) {
    switch (code) {
      case 'unsupported':
        return WalletConnectorFailure.unsupported;
      case 'no-device':
        return WalletConnectorFailure.noDevice;
      case 'blocked':
        return WalletConnectorFailure.blockedByBrowser;
      case 'permission-denied':
        return WalletConnectorFailure.permissionDenied;
      case 'pairing-rejected':
        return WalletConnectorFailure.pairingRejected;
      case 'no-address':
        return WalletConnectorFailure.noAddress;
      default:
        return WalletConnectorFailure.unavailable;
    }
  }
}

BitBoxConnector createPlatformBitBoxConnector() => const WebBitBoxConnector();
