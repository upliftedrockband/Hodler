import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hodler/core/interceptors/auth_interceptor.dart';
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

  var baseOptions = BaseOptions(
    baseUrl: serverUri ?? '',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  );

  final dio = Dio(baseOptions);

  // Create a separate Dio instance for auth operations (no interceptors)
  // This prevents infinite recursion when refreshing tokens
  // Copy baseOptions to maintain consistency
  final authDio = Dio(BaseOptions(
    baseUrl: baseOptions.baseUrl,
    connectTimeout: baseOptions.connectTimeout,
    receiveTimeout: baseOptions.receiveTimeout,
    headers: Map<String, dynamic>.from(baseOptions.headers),
  ));

  // Create and add the auth interceptor
  final authInterceptor = AuthInterceptor(
    tokenStorage: tokenStorageService,
    dio: dio,
    authDio: authDio, // Pass the separate Dio instance for auth calls
  );

  dio.interceptors.add(authInterceptor);
  
  // Add an interceptor to sync authDio baseUrl whenever dio baseUrl changes
  dio.interceptors.add(InterceptorsWrapper(
    onRequest: (options, handler) {
      // Sync authDio baseUrl if it differs from dio baseUrl
      if (authDio.options.baseUrl != dio.options.baseUrl) {
        authDio.options.baseUrl = dio.options.baseUrl;
      }
      return handler.next(options);
    },
  ));
  
  getIt.registerSingleton<Dio>(dio);

  getIt.registerSingleton<TokenStorageService>(tokenStorageService);
  getIt.registerSingleton<ServerStorageService>(serverStorageService);

  final authBloc = AuthBloc(
    getIt<Dio>(),
    getIt<TokenStorageService>(),
  );

  // Set the AuthBloc reference in the interceptor for automatic logout
  authInterceptor.setAuthBloc(authBloc);

  getIt.registerSingleton<AuthBloc>(authBloc);
}
