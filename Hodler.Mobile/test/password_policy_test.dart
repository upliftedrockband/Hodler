import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/auth/domain/password_policy.dart';

void main() {
  group('PasswordPolicy', () {
    test('requires at least 8 characters', () {
      expect(PasswordPolicy.isSatisfied('Ab1!xyz'), isFalse);
      expect(PasswordPolicy.isSatisfied('Ab1!xyz9'), isTrue);
    });

    test('requires uppercase, lowercase, digit and symbol', () {
      expect(PasswordPolicy.isSatisfied('abcdefg1!'), isFalse);
      expect(PasswordPolicy.isSatisfied('ABCDEFG1!'), isFalse);
      expect(PasswordPolicy.isSatisfied('Abcdefgh!'), isFalse);
      expect(PasswordPolicy.isSatisfied('Abcdefgh1'), isFalse);
      expect(PasswordPolicy.isSatisfied('Abcdefg1!'), isTrue);
    });
  });
}
