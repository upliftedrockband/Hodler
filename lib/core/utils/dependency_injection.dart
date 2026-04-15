import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hodler/features/dashboard/application/exchange/exchange_bloc.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import '../../features/auth/application/auth_bloc.dart';
import '../../features/dashboard/application/portfolio/portfolio_bloc.dart';
import '../../features/dashboard/data/portfolio_service.dart';
import '../../features/server_selection/application/server_bloc.dart';
import '../../features/settings/application/settings_bloc.dart';
import '../../features/settings/data/settings_service.dart';
import '../../features/transactions/data/transaction_service.dart';
import '../services/notification_service.dart';
import '../services/locale_storage_service.dart';
import '../services/server_storage_service.dart';
import '../services/token_storage_service.dart';
import '../application/locale_bloc.dart';

final getIt = GetIt.instance;

Future<void> registerServices() async {
  await registerAuthServices();

  registerLocaleServices();
  registerServerServices();
  registerPortfolioServices();
  registerTransactionServices();
  registerSettingsServices();
}

void registerPortfolioServices() {
  getIt.registerSingleton<PortfolioService>(PortfolioService(getIt<Dio>()));

  getIt.registerFactory<PortfolioBloc>(
    () => PortfolioBloc(getIt<PortfolioService>()),
  );

  getIt.registerSingleton<ExchangeBloc>(
    ExchangeBloc(getIt<Dio>(), getIt<PortfolioBloc>()),
  );
}

void registerTransactionServices() {
  getIt.registerSingleton<TransactionService>(TransactionService(getIt<Dio>()));

  getIt.registerFactory<TransactionBloc>(
    () => TransactionBloc(getIt<TransactionService>()),
  );
}

void registerSettingsServices() {
  getIt.registerSingleton<SettingsService>(SettingsService(getIt<Dio>()));
  getIt.registerSingleton<SettingsBloc>(
      SettingsBloc(settingsService: getIt<SettingsService>()));
}

void registerLocaleServices() {
  getIt.registerSingleton<NotificationService>(NotificationService());

  getIt.registerSingleton<LocaleStorageService>(LocaleStorageServiceImpl());
  getIt
      .registerSingleton<LocaleBloc>(LocaleBloc(getIt<LocaleStorageService>()));
}

void registerServerServices() {
  getIt.registerSingleton<ServerBloc>(
    ServerBloc(getIt<ServerStorageService>(), getIt<Dio>()),
  );
}

Future<void> registerAuthServices() async {
  final serverStorageService = ServerStorageServiceImpl();
  final serverUri = await serverStorageService.getServerUri();
  final tokenStorageService = TokenStorageServiceImpl();

  final dio = Dio(BaseOptions(
    baseUrl: serverUri ?? '',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  // todo: redirect to login on unauthorized interceptor

  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) async {
      var token = await tokenStorageService.getAccessToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      return handler.next(options);
    },
    onResponse: (response, handler) => handler.next(response),
    onError: (error, handler) => handler.next(error),
  ));

  getIt.registerSingleton<Dio>(dio);

  getIt.registerSingleton<TokenStorageService>(tokenStorageService);
  getIt.registerSingleton<ServerStorageService>(serverStorageService);

  getIt.registerSingleton<AuthBloc>(
    AuthBloc(
      getIt<Dio>(),
      getIt<TokenStorageService>(), // both platforms
    ),
  );
}
