import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/services/notification_service.dart';
import 'package:hodler/core/utils/dependency_injection.dart';
import 'package:hodler/features/settings/application/settings_bloc.dart';
import 'package:hodler/features/settings/application/settings_event.dart';
import 'package:hodler/features/settings/application/settings_state.dart';
import 'package:hodler/features/settings/data/settings_service.dart';
import 'package:hodler/features/settings/data/settings_storage_service.dart';
import 'package:hodler/features/settings/presentation/pages/backup_portfolio_page.dart';
import 'package:hodler/l10n/app_localizations.dart';

class FakeSettingsStorage implements SettingsStorageService {
  CachedSettings? settings;

  FakeSettingsStorage({this.settings});

  @override
  Future<CachedSettings?> getSettings() async => settings;

  @override
  Future<void> saveSettings(CachedSettings settings) async {
    this.settings = settings;
  }

  @override
  Future<void> clearSettings() async {
    settings = null;
  }
}

class MockSettingsService extends SettingsService {
  final bool shouldSucceed;
  final Uint8List? mockBackupBytes;

  MockSettingsService({this.shouldSucceed = true, this.mockBackupBytes})
    : super(Dio());

  @override
  Future<Either<Uint8List, String>> exportPortfolio({
    String? encryptionKey,
    bool acknowledgePlaintext = false,
  }) async {
    if (shouldSucceed) {
      return Left(mockBackupBytes ?? Uint8List.fromList([1, 2, 3]));
    }
    return const Right('portfolioBackupError');
  }

  @override
  Future<Either<bool, String>> importPortfolio(
    Uint8List fileBytes, {
    String? encryptionKey,
  }) async {
    if (shouldSucceed) {
      return const Left(true);
    }
    return const Right('portfolioRestoreError');
  }
}

void main() {
  group('SettingsBloc - BackupPortfolio', () {
    test('initial state is SettingsInitial', () {
      final bloc = SettingsBloc(
        settingsService: MockSettingsService(),
        settingsStorage: FakeSettingsStorage(),
      );
      expect(bloc.state, isA<SettingsInitial>());
      bloc.close();
    });

    test('emits [PortfolioBackupCompleted] on success', () async {
      final mockBytes = Uint8List.fromList([10, 20, 30]);
      final bloc = SettingsBloc(
        settingsService: MockSettingsService(mockBackupBytes: mockBytes),
        settingsStorage: FakeSettingsStorage(),
      );

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<PortfolioBackupCompleted>().having(
            (s) => s.bytes,
            'bytes',
            mockBytes,
          ),
        ]),
      );

      bloc.add(const BackupPortfolio());
      await bloc.close();
    });

    test('emits [SettingsError] on failure', () async {
      final bloc = SettingsBloc(
        settingsService: MockSettingsService(shouldSucceed: false),
        settingsStorage: FakeSettingsStorage(),
      );

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<SettingsError>().having(
            (s) => s.message,
            'message',
            'portfolioBackupError',
          ),
        ]),
      );

      bloc.add(const BackupPortfolio());
      await bloc.close();
    });
  });

  group('SettingsBloc - RestorePortfolio', () {
    test(
      'emits [SettingsLoading, PortfolioRestoreCompleted] on success',
      () async {
        final bloc = SettingsBloc(
          settingsService: MockSettingsService(),
          settingsStorage: FakeSettingsStorage(),
        );

        expectLater(
          bloc.stream,
          emitsInOrder([
            isA<SettingsLoading>(),
            isA<PortfolioRestoreCompleted>(),
          ]),
        );

        bloc.add(RestorePortfolio(fileBytes: Uint8List.fromList([1, 2, 3])));
        await bloc.close();
      },
    );

    test('emits [SettingsLoading, SettingsError] on failure', () async {
      final bloc = SettingsBloc(
        settingsService: MockSettingsService(shouldSucceed: false),
        settingsStorage: FakeSettingsStorage(),
      );

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<SettingsLoading>(),
          isA<SettingsError>().having(
            (s) => s.message,
            'message',
            'portfolioRestoreError',
          ),
        ]),
      );

      bloc.add(RestorePortfolio(fileBytes: Uint8List.fromList([1, 2, 3])));
      await bloc.close();
    });
  });

  testWidgets('backup page is JSON-only and no longer offers CSV', (
    tester,
  ) async {
    getIt.registerSingleton<NotificationService>(NotificationService());
    addTearDown(getIt.reset);

    final bloc = SettingsBloc(
      settingsService: MockSettingsService(),
      settingsStorage: FakeSettingsStorage(),
    );
    addTearDown(bloc.close);

    await tester.pumpWidget(
      BlocProvider<SettingsBloc>.value(
        value: bloc,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const BackupPortfolioPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SegmentedButton<String>), findsNothing);
    expect(find.text('CSV'), findsNothing);
    expect(find.text('Backup Portfolio'), findsWidgets);
  });

  group('SettingsErrorKeys', () {
    test('error keys are correctly defined', () {
      expect(
        SettingsErrorKeys.serviceNotAvailable,
        'settingsServiceNotAvailable',
      );
      expect(
        SettingsErrorKeys.failedToChangeDisplayCurrency,
        'failedToChangeDisplayCurrency',
      );
      expect(SettingsErrorKeys.failedToBackupPortfolio, 'portfolioBackupError');
      expect(
        SettingsErrorKeys.failedToRestorePortfolio,
        'portfolioRestoreError',
      );
    });
  });
}
