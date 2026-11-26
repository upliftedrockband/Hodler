/// Platform-specific BitBox02 address reader.
abstract class BitBoxConnector {
  /// Connects to a BitBox02 and returns the public addresses it exposes.
  ///
  /// [onPairingCode] receives the code shown on the device when the wallet is
  /// not paired yet, so the UI can display it for comparison. The user still
  /// confirms the pairing on the device itself.
  Future<List<String>> getBitcoinAddress({
    void Function(String code)? onPairingCode,
  });
}
