import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/interceptors/auth_interceptor.dart';
import 'package:hodler/features/auth/application/auth_state.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';

void main() {
  test('a 401 with credentials on a protected route ends the session', () {
    expect(
      shouldLogoutOnUnauthorized(
        path: '/api/Portfolio/summary',
        state: const AuthAuthenticated(accountKey: 'alice@example.com'),
        hadCredentials: true,
      ),
      isTrue,
    );
  });

  test('a background 401 during a 2FA challenge does not end the session', () {
    expect(
      shouldLogoutOnUnauthorized(
        path: '/api/Portfolio/summary',
        state: const AuthTwoFactorRequired(
          token: 'challenge',
          methods: [TwoFactorMethod.totp],
        ),
        hadCredentials: false,
      ),
      isFalse,
    );
  });

  test('a 401 without credentials does not end the session', () {
    expect(
      shouldLogoutOnUnauthorized(
        path: '/api/Portfolio/summary',
        state: const AuthAuthenticated(accountKey: 'alice@example.com'),
        hadCredentials: false,
      ),
      isFalse,
    );
  });

  test('auth and 2FA routes never trigger a logout', () {
    for (final path in [
      '/api/Auth/login',
      '/api/Auth/logout',
      '/api/Auth/register',
      '/api/Auth/2fa/verify',
    ]) {
      expect(
        shouldLogoutOnUnauthorized(
          path: path,
          state: const AuthAuthenticated(accountKey: 'alice@example.com'),
          hadCredentials: true,
        ),
        isFalse,
        reason: path,
      );
    }
  });

  test('an already signed-out state ignores 401s', () {
    for (final state in <AuthState>[
      AuthInitial(),
      AuthUnauthenticated(),
    ]) {
      expect(
        shouldLogoutOnUnauthorized(
          path: '/api/Portfolio/summary',
          state: state,
          hadCredentials: true,
        ),
        isFalse,
      );
    }
  });
}
