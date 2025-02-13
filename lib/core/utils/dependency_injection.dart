import 'package:get_it/get_it.dart';
import 'package:identity_demo/features/auth/data/auth_service.dart';

import '../../features/auth/application/auth_bloc.dart';
import '../../features/dashboard/application/portfolio_bloc.dart';
import '../../features/dashboard/data/portfolio_service.dart';

final getIt = GetIt.instance;

void registerServices() {
  registerAuthServices();
  registerPortfolioServices();
}

void registerPortfolioServices() {
  getIt.registerSingleton<PortfolioService>(PortfolioService());
  getIt.registerFactory<PortfolioBloc>(
    () => PortfolioBloc(portfolioService: getIt<PortfolioService>()),
  );
}

void registerAuthServices() {
  getIt.registerSingleton<AuthService>(AuthService());
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(authService: getIt<AuthService>()),
  );
}
