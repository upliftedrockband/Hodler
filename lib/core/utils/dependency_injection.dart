import 'package:get_it/get_it.dart';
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
  getIt.registerFactory<AuthBloc>(() => AuthBloc());
}
