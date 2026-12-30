import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/auth/application/auth_bloc.dart';
import 'package:hodler/features/auth/application/auth_event.dart';
import 'package:hodler/features/auth/application/auth_state.dart';
import 'package:hodler/features/auth/domain/auth_error_keys.dart';

class _Adapter implements HttpClientAdapter {
  _Adapter(this.body);

  final ResponseBody Function() body;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return body();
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

ResponseBody _text(String body, int status) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: ['text/plain; charset=utf-8'],
  },
);

Future<(AuthBloc, _Adapter)> _register(ResponseBody Function() response) async {
  final adapter = _Adapter(response);
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'))
    ..httpClientAdapter = adapter;
  final bloc = AuthBloc(dio, null);
  bloc.add(
    const RegisterEvent(email: 'new@example.com', password: 'weakpassword'),
  );
  await bloc.stream.firstWhere(
    (state) => state is AuthUserCreated || state is AuthError,
  );
  return (bloc, adapter);
}

void main() {
  test('a rejected password surfaces the server reason', () async {
    final (bloc, adapter) = await _register(
      () => _text(
        'Passwords must have at least one non alphanumeric character.',
        400,
      ),
    );

    final error = bloc.state as AuthError;
    expect(error.message, AuthErrorKeys.registrationFailed);
    expect(
      error.serverMessage,
      'Passwords must have at least one non alphanumeric character.',
    );
    expect(adapter.requests.single.path, '/api/Auth/register');
    await bloc.close();
  });

  test('model validation errors surface the first failing field', () async {
    final (bloc, _) = await _register(
      () => _json({
        'title': 'One or more validation errors occurred.',
        'errors': {
          'Email': ['The Email field is not a valid e-mail address.'],
        },
      }, status: 400),
    );

    final error = bloc.state as AuthError;
    expect(error.message, AuthErrorKeys.registrationFailed);
    expect(
      error.serverMessage,
      'The Email field is not a valid e-mail address.',
    );
    await bloc.close();
  });

  test('a 400 without a body keeps the generic registration error', () async {
    final (bloc, _) = await _register(() => _text('', 400));

    final error = bloc.state as AuthError;
    expect(error.message, AuthErrorKeys.registrationFailed);
    expect(error.serverMessage, isNull);
    await bloc.close();
  });

  test('rate limiting still maps to the readable retry message', () async {
    final (bloc, _) = await _register(() => _text('', 429));

    final error = bloc.state as AuthError;
    expect(error.message, AuthErrorKeys.tooManyAttempts);
    expect(error.serverMessage, isNull);
    await bloc.close();
  });

  test('a successful registration reports the account created', () async {
    final (bloc, _) = await _register(() => _json({'status': 'authenticated'}));

    expect(bloc.state, isA<AuthUserCreated>());
    await bloc.close();
  });
}
