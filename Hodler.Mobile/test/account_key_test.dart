import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/account_key.dart';

String _token(Map<String, dynamic> claims) {
  String encode(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${encode({'alg': 'none', 'typ': 'JWT'})}.${encode(claims)}.signature';
}

void main() {
  group('accountKeyFromEmail', () {
    test('normalizes casing and surrounding whitespace', () {
      expect(accountKeyFromEmail('  Alice@Example.COM '), 'alice@example.com');
    });

    test('returns null for empty or missing emails', () {
      expect(accountKeyFromEmail(null), isNull);
      expect(accountKeyFromEmail(''), isNull);
      expect(accountKeyFromEmail('   '), isNull);
    });

    test('keeps the same key regardless of typed casing', () {
      expect(
        accountKeyFromEmail('alice@example.com'),
        accountKeyFromEmail('ALICE@EXAMPLE.COM'),
      );
    });
  });

  group('accountKeyFromAccessToken', () {
    test('prefers the stable subject claim over the email claim', () {
      final token = _token({'sub': 'user-123', 'email': 'alice@example.com'});
      expect(accountKeyFromAccessToken(token), 'user-123');
    });

    test('falls back to the email claim', () {
      final token = _token({'email': 'Alice@Example.com'});
      expect(accountKeyFromAccessToken(token), 'alice@example.com');
    });

    test('returns null for missing or malformed tokens', () {
      expect(accountKeyFromAccessToken(null), isNull);
      expect(accountKeyFromAccessToken(''), isNull);
      expect(accountKeyFromAccessToken('not-a-jwt'), isNull);
    });
  });

  group('biometricEnrollmentMatches', () {
    test('locks a restored session for an enrolled account', () {
      expect(
        biometricEnrollmentMatches(
          enrolledAccountKeys: {'alice@example.com'},
          sessionAccountKey: 'alice@example.com',
          restored: true,
        ),
        isTrue,
      );
    });

    test('never locks an account that is not enrolled', () {
      expect(
        biometricEnrollmentMatches(
          enrolledAccountKeys: {'alice@example.com'},
          sessionAccountKey: 'bob@example.com',
          restored: true,
        ),
        isFalse,
      );
    });

    test('does not lock a fresh interactive login', () {
      expect(
        biometricEnrollmentMatches(
          enrolledAccountKeys: {'alice@example.com'},
          sessionAccountKey: 'alice@example.com',
          restored: false,
        ),
        isFalse,
      );
    });

    test('does not lock when either side has no account key', () {
      expect(
        biometricEnrollmentMatches(
          enrolledAccountKeys: <String>{},
          sessionAccountKey: 'alice@example.com',
          restored: true,
        ),
        isFalse,
      );
      expect(
        biometricEnrollmentMatches(
          enrolledAccountKeys: {'alice@example.com'},
          sessionAccountKey: null,
          restored: true,
        ),
        isFalse,
      );
    });
  });
}
