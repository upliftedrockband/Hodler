import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/features/settings/application/settings_bloc.dart';
import 'package:hodler/features/settings/application/settings_event.dart';
import 'package:hodler/features/settings/application/settings_state.dart';
import 'package:hodler/features/settings/data/settings_service.dart';

class MockSettingsService extends SettingsService {
  final bool shouldSucceed;
  final Uint8List? mockBackupBytes;

  MockSettingsService({
    this.shouldSucceed = true,
    this.mockBackupBytes,
  }) : super(Dio());

  @override
  Future<Either<Uint8List, String>> exportPortfolio({
    String? encryptionKey,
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
      final bloc = SettingsBloc(settingsService: MockSettingsService());
      expect(bloc.state, isA<SettingsInitial>());
      bloc.close();
    });

    test('emits [SettingsLoading, PortfolioBackupCompleted] on success',
        () async {
      final mockBytes = Uint8List.fromList([10, 20, 30]);
      final bloc = SettingsBloc(
        settingsService: MockSettingsService(mockBackupBytes: mockBytes),
      );

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<SettingsLoading>(),
          isA<PortfolioBackupCompleted>()
              .having((s) => s.bytes, 'bytes', mockBytes),
        ]),
      );

      bloc.add(const BackupPortfolio());
      await bloc.close();
    });

    test('emits [SettingsLoading, SettingsError] on failure', () async {
      final bloc = SettingsBloc(
        settingsService: MockSettingsService(shouldSucceed: false),
      );

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<SettingsLoading>(),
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

    test('emits SettingsError when service is null', () async {
      final bloc = SettingsBloc();

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<SettingsError>().having(
            (s) => s.message,
            'message',
            SettingsErrorKeys.serviceNotAvailable,
          ),
        ]),
      );

      bloc.add(const BackupPortfolio());
      await bloc.close();
    });
  });

  group('SettingsBloc - RestorePortfolio', () {
    test('emits [SettingsLoading, PortfolioRestoreCompleted] on success',
        () async {
      final bloc = SettingsBloc(
        settingsService: MockSettingsService(),
      );

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<SettingsLoading>(),
          isA<PortfolioRestoreCompleted>(),
        ]),
      );

      bloc.add(
        RestorePortfolio(fileBytes: Uint8List.fromList([1, 2, 3])),
      );
      await bloc.close();
    });

    test('emits [SettingsLoading, SettingsError] on failure', () async {
      final bloc = SettingsBloc(
        settingsService: MockSettingsService(shouldSucceed: false),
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

      bloc.add(
        RestorePortfolio(fileBytes: Uint8List.fromList([1, 2, 3])),
      );
      await bloc.close();
    });

    test('emits SettingsError when service is null', () async {
      final bloc = SettingsBloc();

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<SettingsError>().having(
            (s) => s.message,
            'message',
            SettingsErrorKeys.serviceNotAvailable,
          ),
        ]),
      );

      bloc.add(
        RestorePortfolio(fileBytes: Uint8List.fromList([1, 2, 3])),
      );
      await bloc.close();
    });
  });

  group('SettingsErrorKeys', () {
    test('error keys are correctly defined', () {
      expect(SettingsErrorKeys.serviceNotAvailable,
          'settingsServiceNotAvailable');
      expect(SettingsErrorKeys.failedToChangeDisplayCurrency,
          'failedToChangeDisplayCurrency');
      expect(
          SettingsErrorKeys.failedToBackupPortfolio, 'failedToBackupPortfolio');
      expect(SettingsErrorKeys.failedToRestorePortfolio,
          'failedToRestorePortfolio');
    });
  });
}
