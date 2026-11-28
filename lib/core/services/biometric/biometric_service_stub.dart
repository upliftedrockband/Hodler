import 'biometric_service_contract.dart';

BiometricService createPlatformBiometricService() =>
    _UnsupportedBiometricService();

class _UnsupportedBiometricService implements BiometricService {
  @override
  bool get isAvailableOnPlatform => false;

  @override
  Future<bool> isSupported() async => false;

  @override
  Future<Set<String>> enrolledAccountKeys() async => <String>{};

  @override
  Future<bool> isEnabledFor(String accountKey) async => false;

  @override
  Future<BiometricEnableOutcome> enable({
    required String accountKey,
    required String reason,
  }) async => BiometricEnableOutcome.unsupported;

  @override
  Future<bool> disable(String accountKey) async => false;

  @override
  Future<bool> authenticate({required String reason}) async => false;
}
