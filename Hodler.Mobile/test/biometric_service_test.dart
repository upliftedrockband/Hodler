import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/services/biometric/biometric_service_contract.dart';
import 'package:hodler/core/services/biometric/biometric_service_mobile.dart';
import 'package:hodler/core/services/biometric/secure_key_value_store.dart';

class FakeSecureKeyValueStore implements SecureKeyValueStore {
  final Map<String, String> values = <String, String>{};

  @override
  Future<String?> read(String key) async => values[key];

  @override
  Future<void> write(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> delete(String key) async {
    values.remove(key);
  }
}

class FakeBiometrics {
  bool supported = true;
  bool authenticationResult = true;
  int authenticationCalls = 0;
}

void main() {
  late FakeSecureKeyValueStore store;
  late FakeBiometrics biometrics;

  MobileBiometricService createService() => MobileBiometricService(
    storage: store,
    supportChecker: () async => biometrics.supported,
    authenticator: (reason) async {
      biometrics.authenticationCalls++;
      return biometrics.authenticationResult;
    },
  );

  setUp(() {
    store = FakeSecureKeyValueStore();
    biometrics = FakeBiometrics();
  });

  test('enabling A enrolls only A', () async {
    final service = createService();

    final outcome = await service.enable(
      accountKey: 'alice@example.com',
      reason: 'test',
    );

    expect(outcome, BiometricEnableOutcome.enabled);
    expect(await service.enrolledAccountKeys(), {'alice@example.com'});
    expect(await service.isEnabledFor('bob@example.com'), isFalse);
  });

  test('enabling B keeps A enrolled', () async {
    final service = createService();
    await service.enable(accountKey: 'alice@example.com', reason: 'test');
    await service.enable(accountKey: 'bob@example.com', reason: 'test');

    expect(await service.enrolledAccountKeys(), {
      'alice@example.com',
      'bob@example.com',
    });
  });

  test('disabling A leaves B enrolled', () async {
    final service = createService();
    await service.enable(accountKey: 'alice@example.com', reason: 'test');
    await service.enable(accountKey: 'bob@example.com', reason: 'test');

    expect(await service.disable('alice@example.com'), isTrue);
    expect(await service.isEnabledFor('alice@example.com'), isFalse);
    expect(await service.isEnabledFor('bob@example.com'), isTrue);
  });

  test('disabling an account that is not enrolled returns false', () async {
    final service = createService();
    expect(await service.disable('alice@example.com'), isFalse);
  });

  test('a cancelled prompt writes nothing', () async {
    biometrics.authenticationResult = false;
    final service = createService();

    final outcome = await service.enable(
      accountKey: 'alice@example.com',
      reason: 'test',
    );

    expect(outcome, BiometricEnableOutcome.cancelled);
    expect(await service.enrolledAccountKeys(), isEmpty);
  });

  test('an unsupported device writes nothing', () async {
    biometrics.supported = false;
    final service = createService();

    final outcome = await service.enable(
      accountKey: 'alice@example.com',
      reason: 'test',
    );

    expect(outcome, BiometricEnableOutcome.unsupported);
    expect(await service.enrolledAccountKeys(), isEmpty);
    expect(biometrics.authenticationCalls, 0);
  });

  test('an empty account key is rejected', () async {
    final service = createService();
    expect(
      await service.enable(accountKey: '   ', reason: 'test'),
      BiometricEnableOutcome.failed,
    );
    expect(await service.disable('   '), isFalse);
  });

  test('legacy device-wide keys are ignored and deleted', () async {
    store.values['biometric_login_enabled'] = 'true';
    store.values['biometric_login_account_key'] = 'alice@example.com';
    final service = createService();

    expect(await service.enrolledAccountKeys(), isEmpty);
    expect(store.values.containsKey('biometric_login_enabled'), isFalse);
    expect(store.values.containsKey('biometric_login_account_key'), isFalse);
  });

  test('malformed enrollment data resets to empty', () async {
    store.values['biometric_login_accounts'] = 'not-json';
    final service = createService();

    expect(await service.enrolledAccountKeys(), isEmpty);
    expect(store.values.containsKey('biometric_login_accounts'), isFalse);
  });
}
