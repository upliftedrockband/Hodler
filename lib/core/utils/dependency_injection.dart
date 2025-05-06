import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:get_it/get_it.dart';
import 'package:identity_demo/features/dashboard/application/exchange/exchange_bloc.dart';
import 'package:identity_demo/features/transactions/application/transaction_bloc.dart';
import '../../features/auth/application/auth_bloc.dart';
import '../../features/dashboard/application/portfolio/portfolio_bloc.dart';
import '../../features/dashboard/data/portfolio_service.dart';
import 'package:path_provider/path_provider.dart';

import '../../features/settings/application/settings_bloc.dart';
import '../../features/transactions/data/transaction_service.dart';
import '../services/notification_service.dart';

final getIt = GetIt.instance;

Future<void> registerServices() async {
  // Register Dio and CookieJar
  final directory = await getApplicationDocumentsDirectory();
  final cookieJar = PersistCookieJar(
    storage: FileStorage('${directory.path}/cookies'),
  );
  final dio = Dio()..interceptors.add(CookieManager(cookieJar));

  getIt.registerSingleton<Dio>(dio);
  getIt.registerSingleton<PersistCookieJar>(cookieJar);

  getIt.registerSingleton<NotificationService>(NotificationService());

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

  getIt.registerSingleton<ExchangeBloc>(ExchangeBloc(getIt<Dio>()));
}

void registerTransactionServices() {
  getIt.registerSingleton<TransactionService>(TransactionService(getIt<Dio>()));

  getIt.registerFactory<TransactionBloc>(
    () => TransactionBloc(getIt<TransactionService>()),
  );
}

void registerSettingsServices() {
  getIt.registerSingleton<SettingsBloc>(SettingsBloc());
}

void registerAuthServices() {
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(getIt<Dio>(), getIt<PersistCookieJar>()),
  );
}
