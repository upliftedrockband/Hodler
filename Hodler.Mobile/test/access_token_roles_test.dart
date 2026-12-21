import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/utils/access_token_roles.dart';

String _jwt(Map<String, Object?> claims) {
  String encode(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${encode({'alg': 'none', 'typ': 'JWT'})}.${encode(claims)}.sig';
}

const _msRoleClaim =
    'http://schemas.microsoft.com/ws/2008/06/identity/claims/role';

void main() {
  test('a single role string under "role" is an administrator', () {
    expect(isAdminFromAccessToken(_jwt({'sub': 'a', 'role': 'Admin'})), isTrue);
  });

  test('a role list under the schema claim is an administrator', () {
    final token = _jwt({
      'sub': 'a',
      _msRoleClaim: ['User', 'Admin'],
    });

    expect(isAdminFromAccessToken(token), isTrue);
    expect(rolesFromAccessToken(token), {'User', 'Admin'});
  });

  test('the schema claim as a single string is read', () {
    expect(isAdminFromAccessToken(_jwt({_msRoleClaim: 'Admin'})), isTrue);
  });

  test('a token without the Admin role is not an administrator', () {
    expect(isAdminFromAccessToken(_jwt({'sub': 'a', 'role': 'User'})), isFalse);
    expect(
      isAdminFromAccessToken(
        _jwt({
          'role': ['User'],
        }),
      ),
      isFalse,
    );
    expect(isAdminFromAccessToken(_jwt({'sub': 'a'})), isFalse);
  });

  test('a role that only contains the word is not an administrator', () {
    expect(isAdminFromAccessToken(_jwt({'role': 'NotAdmin'})), isFalse);
  });

  test('missing or malformed tokens are not administrators', () {
    expect(isAdminFromAccessToken(null), isFalse);
    expect(isAdminFromAccessToken(''), isFalse);
    expect(isAdminFromAccessToken('not-a-jwt'), isFalse);
    expect(rolesFromAccessToken('a.b.c'), isEmpty);
  });
}
