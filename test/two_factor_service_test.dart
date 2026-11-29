import 'dart:convert';
import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/auth/data/two_factor_service.dart';
import 'package:hodler/features/auth/domain/two_factor.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.handler);

  final ResponseBody Function(RequestOptions options) handler;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

ResponseBody _json(Object data, {int status = 200}) => ResponseBody.fromString(
  jsonEncode(data),
  status,
  headers: {
    Headers.contentTypeHeader: [Headers.jsonContentType],
  },
);

ResponseBody _text(String data, {required int status}) =>
    ResponseBody.fromString(
      data,
      status,
      headers: {
        Headers.contentTypeHeader: ['text/plain'],
      },
    );

TwoFactorService _serviceWith(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return TwoFactorService(dio);
}

void main() {
  test('verifyCode returns issued tokens', () async {
    final adapter = _Adapter(
      (_) => _json({
        'status': 'authenticated',
        'accessToken': 'access',
        'refreshToken': 'refresh',
      }),
    );
    final result = await _serviceWith(adapter).verifyCode(
      token: 'challenge',
      code: '123456',
      method: TwoFactorMethod.totp,
    );

    expect(result.isLeft(), isTrue);
    expect(
      result
          .fold((value) => value, (_) => throw StateError('no tokens'))
          .accessToken,
      'access',
    );
    final body = adapter.requests.single.data as Map;
    expect(body['twoFactorToken'], 'challenge');
    expect(body['code'], '123456');
    expect(body['method'], 'totp');
  });

  test('verifyCode maps a 401 to the invalid-code key', () async {
    final adapter = _Adapter(
      (_) => _text('Invalid verification code.', status: 401),
    );
    final result = await _serviceWith(adapter).verifyCode(
      token: 'challenge',
      code: '000000',
      method: TwoFactorMethod.totp,
    );

    expect(
      result,
      const Right<IssuedTokens, String>(TwoFactorErrorKeys.invalidCode),
    );
  });

  test('verifyCode maps a 429 to the rate-limit key', () async {
    final adapter = _Adapter((_) => _text('Too many requests', status: 429));
    final result = await _serviceWith(adapter).verifyCode(
      token: 'challenge',
      code: '123456',
      method: TwoFactorMethod.totp,
    );

    expect(
      result,
      const Right<IssuedTokens, String>(TwoFactorErrorKeys.tooManyAttempts),
    );
  });

  test('verifyCode recognizes an expired challenge', () async {
    final adapter = _Adapter(
      (_) => _text('The verification session has expired.', status: 401),
    );
    final result = await _serviceWith(adapter).verifyCode(
      token: 'challenge',
      code: '123456',
      method: TwoFactorMethod.totp,
    );

    expect(
      result,
      const Right<IssuedTokens, String>(TwoFactorErrorKeys.challengeExpired),
    );
  });

  test('getStatus parses enabled state and methods', () async {
    final adapter = _Adapter(
      (_) => _json({
        'totpEnabled': true,
        'recoveryCodesRemaining': 7,
        'methods': ['totp', 'recoveryCode'],
      }),
    );
    final result = await _serviceWith(adapter).getStatus();

    expect(result.isLeft(), isTrue);
    final status = result.fold(
      (value) => value,
      (_) => throw StateError('no status'),
    );
    expect(status.totpEnabled, isTrue);
    expect(status.recoveryCodesRemaining, 7);
    expect(status.methods, [
      TwoFactorMethod.totp,
      TwoFactorMethod.recoveryCode,
    ]);
  });

  test('startTotpSetup parses the key and URI', () async {
    final adapter = _Adapter(
      (_) => _json({
        'sharedKey': 'ABCDEF',
        'authenticatorUri': 'otpauth://totp/Hodler:user?secret=ABCDEF',
      }),
    );
    final result = await _serviceWith(adapter).startTotpSetup();

    expect(result.isLeft(), isTrue);
    final setup = result.fold(
      (value) => value,
      (_) => throw StateError('no setup'),
    );
    expect(setup.sharedKey, 'ABCDEF');
    expect(setup.authenticatorUri, contains('otpauth://totp/'));
  });

  test('enableTotp returns recovery codes', () async {
    final adapter = _Adapter(
      (_) => _json({
        'recoveryCodes': ['one', 'two'],
      }),
    );
    final result = await _serviceWith(adapter).enableTotp('123456');

    expect(result.fold((value) => value, (_) => throw StateError('no codes')), [
      'one',
      'two',
    ]);
  });

  test('disable succeeds on 204', () async {
    final adapter = _Adapter((_) => _text('', status: 204));
    final result = await _serviceWith(
      adapter,
    ).disable(password: 'password', code: '123456');

    expect(result, const Left<bool, String>(true));
  });

  test('regenerateRecoveryCodes returns new codes', () async {
    final adapter = _Adapter(
      (_) => _json({
        'recoveryCodes': ['new-one', 'new-two'],
      }),
    );
    final result = await _serviceWith(
      adapter,
    ).regenerateRecoveryCodes('123456');

    expect(result.fold((value) => value, (_) => throw StateError('no codes')), [
      'new-one',
      'new-two',
    ]);
  });
}
