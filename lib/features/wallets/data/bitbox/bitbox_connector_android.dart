import 'package:bitbox_flutter/bitbox_flutter.dart';
import 'package:flutter/foundation.dart';

import '../../domain/wallet_connector_exception.dart';
import 'bitbox_connector_base.dart';

/// BIP84 account-level prefix for native segwit (bc1...) addresses.
const _bip84Account = "m/84'/0'/0'";
const _bip84FirstReceive = "$_bip84Account/0/0";

class AndroidBitBoxConnector implements BitBoxConnector {
  const AndroidBitBoxConnector();

  @override
  Future<List<String>> getBitcoinAddress({
    void Function(String code)? onPairingCode,
  }) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      throw const WalletConnectorException(WalletConnectorFailure.unsupported);
    }

    String? serialNumber;
    var opened = false;
    try {
      await BitBoxFlutterApi.initialize();

      final devices = await BitBoxFlutterApi.scanDevices();
      if (devices.isEmpty) {
        throw const WalletConnectorException(WalletConnectorFailure.noDevice);
      }

      final device = devices.first;
      serialNumber = device.serialNumber;

      final granted = await BitBoxFlutterApi.requestPermission(
        device.deviceName,
      );
      if (!granted) {
        throw const WalletConnectorException(
          WalletConnectorFailure.permissionDenied,
        );
      }

      opened = await BitBoxFlutterApi.openDevice(
        device.deviceName,
        device.serialNumber,
      );
      if (!opened) {
        throw const WalletConnectorException(
          WalletConnectorFailure.unavailable,
        );
      }

      // `startPairing` returns the code shown on the device (null when the
      // device is already paired) and `confirmPairing` waits for the user to
      // confirm it there.
      final pairingCode = await BitBoxFlutterApi.startPairing(
        device.serialNumber,
      );
      final code = pairingCode?.trim();
      if (code != null && code.isNotEmpty) {
        onPairingCode?.call(code);
      }

      final confirmed = await BitBoxFlutterApi.confirmPairing(
        device.serialNumber,
      );
      if (!confirmed) {
        throw const WalletConnectorException(
          WalletConnectorFailure.pairingRejected,
        );
      }

      // `verifyAddress` displays the address on the device and returns it
      // after the user confirms. Native segwit is the default account layout
      // used by the BitBoxApp.
      final address = await BitBoxFlutterApi.verifyAddress(
        serialNumber: device.serialNumber,
        keypath: _bip84FirstReceive,
      );
      if (address.trim().isEmpty) {
        throw const WalletConnectorException(WalletConnectorFailure.noAddress);
      }
      return [address.trim()];
    } on WalletConnectorException {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('BitBox Android connection failed: $error\n$stackTrace');
      throw WalletConnectorException(WalletConnectorFailure.unavailable, error);
    } finally {
      if (opened && serialNumber != null) {
        try {
          await BitBoxFlutterApi.closeDevice(serialNumber);
        } catch (_) {
          // The device may already be gone; nothing left to clean up.
        }
      }
    }
  }
}

BitBoxConnector createPlatformBitBoxConnector() =>
    const AndroidBitBoxConnector();
