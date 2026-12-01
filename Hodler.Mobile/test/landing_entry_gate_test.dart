import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/services/biometric/biometric_service.dart';
import 'package:hodler/core/services/server_storage_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/core/widgets/app_wrapper.dart';
import 'package:hodler/features/landing/presentation/landing_page.dart';
import 'package:hodler/features/server_selection/application/server_bloc.dart';
import 'package:hodler/features/server_selection/application/server_event.dart';
import 'package:hodler/features/server_selection/presentation/server_selection_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

class _FakeServerStorage implements ServerStorageService {
  @override
  Future<String?> getServerUri() async => null;

  @override
  Future<void> setServerUri(String uri) async {}

  @override
  Future<void> clearServerUri() async {}
}

class _FakeBiometricService implements BiometricService {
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
  }) async =>
      BiometricEnableOutcome.enabled;

  @override
  Future<bool> disable(String accountKey) async => true;

  @override
  Future<bool> authenticate({required String reason}) async => true;
}

/// Widget tests run with `kIsWeb == false`, the same value the Android APK
/// compiles against, so this exercises the native startup path.
void main() {
  testWidgets('native builds open setup directly and never the landing page',
      (tester) async {
    getIt.registerSingleton<BiometricService>(_FakeBiometricService());
    addTearDown(getIt.reset);

    final serverBloc = ServerBloc(_FakeServerStorage(), Dio());
    addTearDown(serverBloc.close);
    serverBloc.add(const LoadServerUri());

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<ServerBloc>.value(
          value: serverBloc,
          child: const AppWrapper(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(LandingPage), findsNothing);
    expect(find.byType(ServerSelectionPage), findsOneWidget);
  });
}
