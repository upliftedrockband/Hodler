import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hodler/core/interceptors/auth_interceptor.dart';
import 'package:hodler/features/admin/application/admin_users_cubit.dart';
import 'package:hodler/features/admin/application/instance_settings_cubit.dart';
import 'package:hodler/features/admin/data/admin_service.dart';
import 'package:hodler/features/auth/data/registration_status_service.dart';
import 'package:hodler/features/auth/data/two_factor_service.dart';
import 'package:hodler/features/exchange/application/exchange_bloc.dart';
import 'package:hodler/features/settings/application/two_factor_bloc.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';

import '../../features/auth/application/auth_bloc.dart';
import '../../features/dashboard/application/portfolio/portfolio_bloc.dart';
import '../../features/dashboard/data/portfolio_cache_service.dart';
import '../../features/dashboard/data/portfolio_service.dart';
import '../../features/insights/data/insights_service.dart';
import '../../features/server_selection/application/server_bloc.dart';
import '../../features/settings/application/settings_bloc.dart';
import '../../features/settings/data/account_deletion_service.dart';
import '../../features/settings/data/settings_service.dart';
import '../../features/settings/data/settings_storage_service.dart';
import '../../features/transactions/data/transaction_service.dart';
import '../utils/embedded_server.dart';
import '../application/locale_bloc.dart';
import '../application/network_bloc.dart';
import '../application/privacy_cubit.dart';
import '../services/biometric/biometric_service.dart';
import '../services/locale_storage_service.dart';
import '../services/notification_service.dart';
import '../services/public_bitcoin_price_service.dart';
import '../services/server_storage_service.dart';
import '../services/token_storage_service.dart';

final getIt = GetIt.instance;

Future<void> registerServices() async {
  // AuthBloc depends on the biometric service, so it must be registered first.
  registerBiometricServices();
  await registerAuthServices();
  registerLocaleServices();
  registerPrivacyServices();
  registerServerServices();
  registerPortfolioServices();
  registerTransactionServices();
  registerInsightsServices();
  registerSettingsServices();
  registerMarketServices();
}

void registerBiometricServices() {
  getIt.registerSingleton<BiometricService>(createBiometricService());
}

void registerPortfolioServices() {
  getIt.registerSingleton<PortfolioService>(PortfolioService(getIt<Dio>()));
  getIt.registerSingleton<PortfolioCacheService>(
    PortfolioCacheServiceImpl(
      tokenStorage: getIt<TokenStorageService>(),
      serverStorage: getIt<ServerStorageService>(),
    ),
  );
  getIt.registerSingleton<PortfolioBloc>(
    PortfolioBloc(getIt<PortfolioService>(), getIt<PortfolioCacheService>()),
  );
  getIt.registerSingleton<ExchangeBloc>(
    ExchangeBloc(
      getIt<Dio>(),
      getIt<PortfolioBloc>(),
      getIt<PortfolioCacheService>(),
    ),
  );
}

void registerTransactionServices() {
  getIt.registerSingleton<TransactionService>(TransactionService(getIt<Dio>()));
  getIt.registerFactory<TransactionBloc>(
    () => TransactionBloc(getIt<TransactionService>()),
  );
}

/// The insights page reads the three point closes through the transaction
/// service, which owns the `/api/Portfolio/bitcoinPrice` lookup, and asks the
/// portfolio history and market endpoints for the chart, sentiment and
/// headlines itself.
void registerInsightsServices() {
  getIt.registerSingleton<InsightsService>(
    InsightsService(getIt<TransactionService>(), getIt<Dio>()),
  );
}

void registerSettingsServices() {
  getIt.registerSingleton<SettingsService>(SettingsService(getIt<Dio>()));
  getIt.registerSingleton<SettingsStorageService>(SettingsStorageServiceImpl());
  getIt.registerSingleton<SettingsBloc>(
    SettingsBloc(
      settingsService: getIt<SettingsService>(),
      settingsStorage: getIt<SettingsStorageService>(),
    ),
  );
  getIt.registerFactory<TwoFactorBloc>(
    () => TwoFactorBloc(getIt<TwoFactorService>()),
  );
  getIt.registerSingleton<AccountDeletionService>(
    AccountDeletionService(getIt<Dio>()),
  );
  registerAdminServices();
}

/// Administrator-only user management and instance switches. The settings
/// section that uses them is shown only for tokens with the Admin role.
void registerAdminServices() {
  getIt.registerSingleton<AdminService>(AdminService(getIt<Dio>()));
  getIt.registerFactory<AdminUsersCubit>(
    () => AdminUsersCubit(getIt<AdminService>()),
  );
  getIt.registerFactory<InstanceSettingsCubit>(
    () => InstanceSettingsCubit(getIt<AdminService>()),
  );
}

/// The landing page is signed out, so its donation presets price themselves
/// through the anonymous market route instead of a portfolio summary.
void registerMarketServices() {
  getIt.registerSingleton<PublicBitcoinPriceService>(
    PublicBitcoinPriceService(getIt<Dio>()),
  );
}

void registerLocaleServices() {
  getIt.registerSingleton<NotificationService>(NotificationService());
  getIt.registerSingleton<NetworkBloc>(NetworkBloc());
  getIt.registerSingleton<LocaleStorageService>(LocaleStorageServiceImpl());
  getIt.registerSingleton<LocaleBloc>(
    LocaleBloc(getIt<LocaleStorageService>()),
  );
}

void registerPrivacyServices() {
  getIt.registerSingleton<PrivacyCubit>(PrivacyCubit());
}

void registerServerServices() {
  getIt.registerSingleton<ServerBloc>(
    ServerBloc(getIt<ServerStorageService>(), getIt<Dio>()),
  );
}

Future<void> registerAuthServices() async {
  final serverStorageService = ServerStorageServiceImpl();
  final serverUri =
      embeddedServerUriOrNull() ?? await serverStorageService.getServerUri();
  final tokenStorageService = TokenStorageServiceImpl();
  var baseOptions = BaseOptions(
    baseUrl: serverUri ?? '',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
  );
  final dio = Dio(baseOptions);
  final authInterceptor = AuthInterceptor(
    tokenStorage: tokenStorageService,
    dio: dio,
  );
  dio.interceptors.add(authInterceptor);
  getIt.registerSingleton<Dio>(dio);
  getIt.registerSingleton<AuthInterceptor>(authInterceptor);
  getIt.registerSingleton<TokenStorageService>(tokenStorageService);
  getIt.registerSingleton<ServerStorageService>(serverStorageService);
  getIt.registerSingleton<TwoFactorService>(TwoFactorService(getIt<Dio>()));
  getIt.registerSingleton<RegistrationStatusService>(
    RegistrationStatusService(getIt<Dio>()),
  );
  final authBloc = AuthBloc(
    getIt<Dio>(),
    getIt<TokenStorageService>(),
    getIt<BiometricService>(),
    getIt<TwoFactorService>(),
  );
  authInterceptor.setAuthBloc(authBloc);
  getIt.registerSingleton<AuthBloc>(authBloc);
}
