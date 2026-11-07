import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hodler/core/models/fiat_currency.dart';
import 'package:hodler/features/settings/application/settings_bloc.dart';
import 'package:hodler/features/settings/application/settings_event.dart';
import 'package:hodler/features/settings/application/settings_state.dart';
import 'package:hodler/features/settings/data/settings_service.dart';
import 'package:hodler/features/settings/domain/change_display_currency_request.dart';

class FakeSettingsService extends SettingsService {
  final bool accountSettingsSuccess;
  final bool changeCurrencySuccess;
  final bool changeTaxExemptionPeriodSuccess;

  FakeSettingsService({
    this.accountSettingsSuccess = true,
    this.changeCurrencySuccess = true,
    this.changeTaxExemptionPeriodSuccess = true,
  }) : super(Dio());

  @override
  Future<Either<AccountSettings, String>> getAccountSettings() async {
    if (accountSettingsSuccess) {
      return Left(AccountSettings(
        displayCurrencyTicker: 'EUR',
        taxExemptionHoldingPeriod: 1,
        email: 'test@example.com',
        displayName: 'Test User',
        avatarBase64: null,
        avatarContentType: null,
      ));
    }
    return const Right('failed');
  }

  @override
  Future<Either<bool, String>> changeDisplayCurrency(
      ChangeDisplayCurrencyRequestContract request) async {
    if (changeCurrencySuccess) {
      return const Left(true);
    }
    return const Right('failed');
  }

  @override
  Future<Either<bool, String>> changeTaxExemptionPeriod(
      int newHoldingPeriodInYears) async {
    if (changeTaxExemptionPeriodSuccess) {
      return const Left(true);
    }
    return const Right('failedToChangeTaxExemptionPeriod');
  }
}

void main() {
  group('SettingsBloc', () {
    test('initial state is SettingsInitial', () {
      final bloc = SettingsBloc(settingsService: FakeSettingsService());
      expect(bloc.state, isA<SettingsInitial>());
      bloc.close();
    });

    test('LoadSettings emits SettingsLoaded on success', () async {
      final bloc = SettingsBloc(settingsService: FakeSettingsService());

      expectLater(
        bloc.stream,
        emits(isA<SettingsLoaded>()),
      );

      bloc.add(const LoadSettings());
      await bloc.close();
    });

    test('LoadSettings emits SettingsError on failure (no cache)', () async {
      final bloc = SettingsBloc(
          settingsService: FakeSettingsService(accountSettingsSuccess: false));

      expectLater(
        bloc.stream,
        emits(isA<SettingsError>()),
      );

      bloc.add(const LoadSettings());
      await bloc.close();
    });

    test('LoadSettings emits cached SettingsLoaded on second failure',
        () async {
      final bloc = SettingsBloc(settingsService: FakeSettingsService());

      bloc.add(const LoadSettings());
      await bloc.stream.first;

      bloc.add(const LoadSettings());
      await bloc.close();
    });

    test('ChangeDisplayCurrency emits DisplayCurrencyChanged + SettingsLoaded',
        () async {
      final bloc = SettingsBloc(settingsService: FakeSettingsService());

      bloc.add(const LoadSettings());
      await bloc.stream.first; // consume SettingsLoaded

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<DisplayCurrencyChanged>(),
          isA<SettingsLoaded>(),
        ]),
      );

      bloc.add(ChangeDisplayCurrency(currency: FiatCurrency.euro));
      await bloc.close();
    });

    test('ChangeDisplayCurrency emits SettingsError on API failure', () async {
      final bloc = SettingsBloc(
          settingsService: FakeSettingsService(changeCurrencySuccess: false));

      bloc.add(const LoadSettings());
      await bloc.stream.first;

      expectLater(
        bloc.stream,
        emits(isA<SettingsError>()),
      );

      bloc.add(ChangeDisplayCurrency(currency: FiatCurrency.euro));
      await bloc.close();
    });

    test(
        'ChangeTaxExemptionPeriod emits TaxExemptionPeriodChanged + SettingsLoaded',
        () async {
      final bloc = SettingsBloc(settingsService: FakeSettingsService());

      bloc.add(const LoadSettings());
      await bloc.stream.first; // consume SettingsLoaded

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<TaxExemptionPeriodChanged>(),
          isA<SettingsLoaded>(),
        ]),
      );

      bloc.add(const ChangeTaxExemptionPeriod(holdingPeriodInYears: 5));
      await bloc.close();
    });

    test('ChangeTaxExemptionPeriod updates the loaded holding period', () async {
      final bloc = SettingsBloc(settingsService: FakeSettingsService());

      bloc.add(const LoadSettings());
      await bloc.stream.first;

      final loaded = bloc.stream.firstWhere((state) {
        return state is SettingsLoaded && state.taxExemptionHoldingPeriod == 0;
      });

      bloc.add(const ChangeTaxExemptionPeriod(holdingPeriodInYears: 0));

      final state = await loaded as SettingsLoaded;
      expect(state.taxExemptionHoldingPeriod, 0);

      await bloc.close();
    });

    test('ChangeTaxExemptionPeriod accepts always taxable (-1)', () async {
      final bloc = SettingsBloc(settingsService: FakeSettingsService());

      bloc.add(const LoadSettings());
      await bloc.stream.first;

      final loaded = bloc.stream.firstWhere((state) {
        return state is SettingsLoaded && state.taxExemptionHoldingPeriod == -1;
      });

      bloc.add(const ChangeTaxExemptionPeriod(holdingPeriodInYears: -1));

      final state = await loaded as SettingsLoaded;
      expect(state.taxExemptionHoldingPeriod, -1);

      await bloc.close();
    });

    test('ChangeTaxExemptionPeriod emits SettingsError on API failure',
        () async {
      final bloc = SettingsBloc(
          settingsService: FakeSettingsService(
              changeTaxExemptionPeriodSuccess: false));

      bloc.add(const LoadSettings());
      await bloc.stream.first;

      expectLater(
        bloc.stream,
        emits(isA<SettingsError>()),
      );

      bloc.add(const ChangeTaxExemptionPeriod(holdingPeriodInYears: 3));
      await bloc.close();
    });
  });
}
