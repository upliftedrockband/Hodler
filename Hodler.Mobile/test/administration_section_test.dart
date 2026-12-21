import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/admin/data/admin_service.dart';
import 'package:hodler/features/admin/domain/admin_user.dart';
import 'package:hodler/features/admin/presentation/admin_users_page.dart';
import 'package:hodler/features/admin/presentation/administration_section.dart';
import 'package:hodler/l10n/app_localizations.dart';

String _jwt(Map<String, Object?> claims) {
  String encode(Object value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');
  return '${encode({'alg': 'none', 'typ': 'JWT'})}.${encode(claims)}.sig';
}

class _FakeAdminService extends AdminService {
  _FakeAdminService({this.users = const []}) : super(Dio());

  final List<AdminUser> users;
  int settingsReads = 0;

  @override
  Future<Either<InstanceSettings, String>> getSettings() async {
    settingsReads++;
    return const Left(InstanceSettings(marketFeedsEnabled: true));
  }

  @override
  Future<Either<List<AdminUser>, String>> listUsers() async => Left(users);
}

Widget _app(Widget child) => MaterialApp(
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  group('AdministrationSection', () {
    testWidgets('is shown for an administrator token', (tester) async {
      final service = _FakeAdminService();
      await tester.pumpWidget(
        _app(
          AdministrationSection(
            accessTokenLoader: () async => _jwt({'sub': 'a', 'role': 'Admin'}),
            service: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('administrationSection')), findsOneWidget);
      expect(find.text('ADMINISTRATION'), findsOneWidget);
      expect(find.text('Users'), findsOneWidget);
      expect(find.text('News and fear & greed index'), findsOneWidget);
      expect(service.settingsReads, 1);
      final toggle = tester.widget<Switch>(find.byType(Switch));
      expect(toggle.value, isTrue);
    });

    testWidgets('is hidden for a regular user', (tester) async {
      final service = _FakeAdminService();
      await tester.pumpWidget(
        _app(
          AdministrationSection(
            accessTokenLoader: () async => _jwt({'sub': 'a', 'role': 'User'}),
            service: service,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('administrationSection')), findsNothing);
      expect(service.settingsReads, 0);
    });

    testWidgets('is hidden without a session', (tester) async {
      await tester.pumpWidget(
        _app(
          AdministrationSection(
            accessTokenLoader: () async => null,
            service: _FakeAdminService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('administrationSection')), findsNothing);
    });
  });

  group('AdminUsersPage', () {
    final users = [
      const AdminUser(
        id: 'u-1',
        email: 'admin@example.com',
        isAdmin: true,
        twoFactorEnabled: true,
        isCurrentUser: true,
      ),
      const AdminUser(
        id: 'u-2',
        email: 'bob@example.com',
        mustChangePassword: true,
      ),
    ];

    Widget page() => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: AdminUsersPage(service: _FakeAdminService(users: users)),
    );

    testWidgets('lists users with their badges', (tester) async {
      await tester.pumpWidget(page());
      await tester.pumpAndSettle();

      expect(find.text('admin@example.com'), findsOneWidget);
      expect(find.text('bob@example.com'), findsOneWidget);
      expect(find.text('You'), findsOneWidget);
      expect(find.text('Admin'), findsOneWidget);
      expect(find.text('2FA'), findsOneWidget);
      expect(find.text('Must change password'), findsOneWidget);
    });

    testWidgets('offers no delete for the current user', (tester) async {
      await tester.pumpWidget(page());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('adminUserActions-u-1')));
      await tester.pumpAndSettle();
      expect(find.text('Reset password'), findsOneWidget);
      expect(find.text('Remove administrator'), findsOneWidget);
      expect(find.text('Delete user'), findsNothing);

      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('adminUserActions-u-2')));
      await tester.pumpAndSettle();
      expect(find.text('Make administrator'), findsOneWidget);
      expect(find.text('Delete user'), findsOneWidget);
    });
  });
}
