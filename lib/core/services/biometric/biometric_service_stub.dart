import 'biometric_service_contract.dart';

BiometricService createPlatformBiometricService() =>
    _UnsupportedBiometricService();

class _UnsupportedBiometricService implements BiometricService {
  @override
  Future<bool> isSupported() async => false;

  @override
  Future<bool> isEnabled() async => false;

  @override
  Future<bool> enable({required String reason}) async => false;

  @override
  Future<void> disable() async {}

  @override
  Future<bool> authenticate({required String reason}) async => false;
}
