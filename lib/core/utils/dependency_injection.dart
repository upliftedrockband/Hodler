import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:get_it/get_it.dart';
import '../../features/auth/application/auth_bloc.dart';
import '../../features/dashboard/application/portfolio_bloc.dart';
import '../../features/dashboard/data/portfolio_service.dart';
import 'package:path_provider/path_provider.dart';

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

  registerAuthServices();
  registerPortfolioServices();
}

void registerPortfolioServices() {
  getIt.registerSingleton<PortfolioService>(PortfolioService(getIt<Dio>()));
  getIt.registerFactory<PortfolioBloc>(
    () => PortfolioBloc(getIt<PortfolioService>()),
  );
}

void registerAuthServices() {
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(getIt<Dio>(), getIt<PersistCookieJar>()),
  );
}
