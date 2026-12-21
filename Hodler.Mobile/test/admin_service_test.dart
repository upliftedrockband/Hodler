import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/admin/application/admin_users_cubit.dart';
import 'package:hodler/features/admin/application/instance_settings_cubit.dart';
import 'package:hodler/features/admin/data/admin_service.dart';
import 'package:hodler/features/admin/domain/admin_user.dart';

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

ResponseBody _text(String body, int status) => ResponseBody.fromString(
  body,
  status,
  headers: {
    Headers.contentTypeHeader: ['text/plain; charset=utf-8'],
  },
);

ResponseBody _empty(int status) => ResponseBody.fromString('', status);

AdminService _serviceWith(_Adapter adapter) {
  final dio = Dio(BaseOptions(baseUrl: 'https://example.test'));
  dio.httpClientAdapter = adapter;
  return AdminService(dio);
}

const _users = [
  {
    'id': 'u-1',
    'email': 'admin@example.com',
    'displayName': 'Admin',
    'isAdmin': true,
    'mustChangePassword': false,
    'twoFactorEnabled': true,
    'createdAt': '2026-01-02T03:04:05Z',
    'isCurrentUser': true,
  },
  {
    'id': 'u-2',
    'email': 'bob@example.com',
    'displayName': null,
    'isAdmin': false,
    'mustChangePassword': true,
    'twoFactorEnabled': false,
    'createdAt': null,
    'isCurrentUser': false,
  },
];

void main() {
  group('AdminService', () {
    test('listUsers parses every field', () async {
      final adapter = _Adapter((_) => _json(_users));

      final result = await _serviceWith(adapter).listUsers();
      final users = result.fold((value) => value, (_) => <AdminUser>[]);

      expect(adapter.requests.single.method, 'GET');
      expect(adapter.requests.single.path, '/api/Admin/users');
      expect(users, hasLength(2));
      expect(users[0].id, 'u-1');
      expect(users[0].email, 'admin@example.com');
      expect(users[0].displayName, 'Admin');
      expect(users[0].isAdmin, isTrue);
      expect(users[0].twoFactorEnabled, isTrue);
      expect(users[0].isCurrentUser, isTrue);
      expect(users[0].createdAt, DateTime.utc(2026, 1, 2, 3, 4, 5));
      expect(users[1].displayName, isNull);
      expect(users[1].mustChangePassword, isTrue);
      expect(users[1].createdAt, isNull);
      expect(users[1].isCurrentUser, isFalse);
    });

    test('listUsers skips rows without an id or email', () async {
      final adapter = _Adapter(
        (_) => _json([
          {'id': 'u-1'},
          {'email': 'x@example.com'},
          _users[1],
        ]),
      );

      final result = await _serviceWith(adapter).listUsers();

      expect(result.fold((users) => users.map((u) => u.id), (_) => null), [
        'u-2',
      ]);
    });

    test('a 403 maps to the forbidden key', () async {
      final adapter = _Adapter((_) => _empty(403));

      final result = await _serviceWith(adapter).listUsers();

      expect(
        result.fold((_) => null, (error) => error),
        AdminErrorKeys.forbidden,
      );
    });

    test(
      'createUser posts the email and role and reads the password',
      () async {
        final adapter = _Adapter(
          (_) => _json({
            'id': 'u-3',
            'email': 'carol@example.com',
            'temporaryPassword': 'Temp#1234',
          }, status: 201),
        );

        final result = await _serviceWith(
          adapter,
        ).createUser(email: ' carol@example.com ', isAdmin: true);
        final created = result.fold((value) => value, (_) => null);

        final request = adapter.requests.single;
        expect(request.method, 'POST');
        expect(request.path, '/api/Admin/users');
        expect(request.data, {'email': 'carol@example.com', 'isAdmin': true});
        expect(created?.id, 'u-3');
        expect(created?.email, 'carol@example.com');
        expect(created?.temporaryPassword, 'Temp#1234');
      },
    );

    test('createUser returns the server message on 400', () async {
      final adapter = _Adapter(
        (_) => _text('The address is already in use.', 400),
      );

      final result = await _serviceWith(
        adapter,
      ).createUser(email: 'bob@example.com', isAdmin: false);

      expect(
        result.fold((_) => null, (error) => error),
        'The address is already in use.',
      );
    });

    test('resetPassword posts to the user and reads the password', () async {
      final adapter = _Adapter((_) => _json({'temporaryPassword': 'New#9876'}));

      final result = await _serviceWith(adapter).resetPassword('u-2');

      expect(adapter.requests.single.method, 'POST');
      expect(adapter.requests.single.path, '/api/Admin/users/u-2/password');
      expect(result.fold((value) => value, (_) => null), 'New#9876');
    });

    test('resetPassword without a password is a failure', () async {
      final adapter = _Adapter((_) => _json({}));

      final result = await _serviceWith(adapter).resetPassword('u-2');

      expect(
        result.fold((_) => null, (error) => error),
        AdminErrorKeys.actionFailed,
      );
    });

    test('setAdmin puts the flag and surfaces a refusal', () async {
      var status = 204;
      final adapter = _Adapter(
        (_) => status == 204
            ? _empty(204)
            : _text('At least one administrator must remain.', 400),
      );
      final service = _serviceWith(adapter);

      final granted = await service.setAdmin('u-2', true);
      status = 400;
      final refused = await service.setAdmin('u-1', false);

      expect(adapter.requests.first.method, 'PUT');
      expect(adapter.requests.first.path, '/api/Admin/users/u-2/admin');
      expect(adapter.requests.first.data, {'isAdmin': true});
      expect(granted.isLeft(), isTrue);
      expect(
        refused.fold((_) => null, (error) => error),
        'At least one administrator must remain.',
      );
    });

    test('deleteUser sends DELETE to the user', () async {
      final adapter = _Adapter((_) => _empty(204));

      final result = await _serviceWith(adapter).deleteUser('u 2');

      expect(adapter.requests.single.method, 'DELETE');
      expect(adapter.requests.single.path, '/api/Admin/users/u%202');
      expect(result.isLeft(), isTrue);
    });

    test('settings are read and written', () async {
      final adapter = _Adapter(
        (options) => options.method == 'GET'
            ? _json({'marketFeedsEnabled': true})
            : _json({'marketFeedsEnabled': false}),
      );
      final service = _serviceWith(adapter);

      final loaded = await service.getSettings();
      final saved = await service.updateSettings(
        const InstanceSettings(marketFeedsEnabled: false),
      );

      expect(adapter.requests[0].path, '/api/Admin/settings');
      expect(adapter.requests[1].method, 'PUT');
      expect(adapter.requests[1].data, {'marketFeedsEnabled': false});
      expect(loaded.fold((s) => s.marketFeedsEnabled, (_) => null), isTrue);
      expect(saved.fold((s) => s.marketFeedsEnabled, (_) => null), isFalse);
    });

    test('a malformed settings payload is a failure', () async {
      final adapter = _Adapter((_) => _json({'marketFeedsEnabled': 'yes'}));

      final result = await _serviceWith(adapter).getSettings();

      expect(
        result.fold((_) => null, (error) => error),
        AdminErrorKeys.loadSettingsFailed,
      );
    });
  });

  group('AdminUsersCubit', () {
    test('reloads the list after a successful change', () async {
      final adapter = _Adapter(
        (options) => options.method == 'GET' ? _json(_users) : _empty(204),
      );
      final cubit = AdminUsersCubit(_serviceWith(adapter));

      await cubit.load();
      final result = await cubit.deleteUser('u-2');

      expect(result.isLeft(), isTrue);
      expect(adapter.requests.map((r) => r.method), ['GET', 'DELETE', 'GET']);
      expect(cubit.state.status, AdminUsersStatus.loaded);
      expect(cubit.state.busy, isFalse);
      await cubit.close();
    });

    test('a failed load reports the error', () async {
      final adapter = _Adapter((_) => _empty(500));
      final cubit = AdminUsersCubit(_serviceWith(adapter));

      await cubit.load();

      expect(cubit.state.status, AdminUsersStatus.failure);
      expect(cubit.state.error, AdminErrorKeys.loadUsersFailed);
      await cubit.close();
    });
  });

  group('InstanceSettingsCubit', () {
    test('a failed save restores the previous value', () async {
      final adapter = _Adapter(
        (options) => options.method == 'GET'
            ? _json({'marketFeedsEnabled': true})
            : _empty(500),
      );
      final cubit = InstanceSettingsCubit(_serviceWith(adapter));

      await cubit.load();
      final error = await cubit.setMarketFeedsEnabled(false);

      expect(error, AdminErrorKeys.saveSettingsFailed);
      expect(cubit.state.settings?.marketFeedsEnabled, isTrue);
      expect(cubit.state.saving, isFalse);
      await cubit.close();
    });
  });
}
