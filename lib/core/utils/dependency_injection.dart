import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:get_it/get_it.dart';
import 'package:hodler/features/dashboard/application/exchange/exchange_bloc.dart';
import 'package:hodler/features/transactions/application/transaction_bloc.dart';
import '../../features/auth/application/auth_bloc.dart';
import '../../features/dashboard/application/portfolio/portfolio_bloc.dart';
import '../../features/dashboard/data/portfolio_service.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../features/server_selection/application/server_bloc.dart';
import '../../features/settings/application/settings_bloc.dart';
import '../../features/settings/data/settings_service.dart';
import '../../features/transactions/data/transaction_service.dart';
import '../services/notification_service.dart';
import '../services/locale_storage_service.dart';
import '../services/server_storage_service.dart';
import '../application/locale_bloc.dart';

// Conditional import for path_provider (not available on web)
import 'package:path_provider/path_provider.dart'
    if (dart.library.html) 'path_provider_stub.dart';

final getIt = GetIt.instance;

Future<void> registerServices() async {
  CookieJar? cookieJar;

  // Read persisted server URI so Dio starts with the correct base URL.
  final serverStorageService = ServerStorageServiceImpl();
  final serverUri = await serverStorageService.getServerUri();

  // Base Dio configuration – baseUrl is set from persisted server URI (may be
  // empty on first launch; it will be updated when the user selects a server).
  final dio = Dio(BaseOptions(
    baseUrl: serverUri ?? '',
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
    // CRITICAL: This enables credentials (cookies) for web
    extra: kIsWeb ? {'withCredentials': true} : {},
  ));

  // todo: redirect to login on unauthorized interceptor

  if (kIsWeb) {
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // Ensure credentials are sent with EVERY request
        options.extra['withCredentials'] = true;
        return handler.next(options);
      },
      onResponse: (response, handler) => handler.next(response),
      onError: (error, handler) => handler.next(error),
    ));
  } else {
    // Mobile configuration with persistent cookies
    final directory = await getApplicationDocumentsDirectory();
    cookieJar = PersistCookieJar(
      storage: FileStorage('${directory.path}/cookies'),
      ignoreExpires: false, // Respect cookie expiration
    );

    dio.interceptors.add(CookieManager(cookieJar));
  }

  getIt.registerSingleton<Dio>(dio);
  if (!kIsWeb && cookieJar != null) {
    getIt.registerSingleton<CookieJar>(cookieJar);
  }

  getIt.registerSingleton<NotificationService>(NotificationService());
  getIt.registerSingleton<ServerStorageService>(serverStorageService);

  registerLocaleServices();
  registerServerServices();
  registerAuthServices();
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
  getIt.registerSingleton<LocaleStorageService>(LocaleStorageServiceImpl());
  getIt
      .registerSingleton<LocaleBloc>(LocaleBloc(getIt<LocaleStorageService>()));
}

void registerServerServices() {
  getIt.registerSingleton<ServerBloc>(
    ServerBloc(getIt<ServerStorageService>(), getIt<Dio>()),
  );
}

void registerAuthServices() {
  getIt.registerSingleton<AuthBloc>(
    AuthBloc(
      getIt<Dio>(),
      kIsWeb ? null : getIt<CookieJar>(),
    ),
  );
}
