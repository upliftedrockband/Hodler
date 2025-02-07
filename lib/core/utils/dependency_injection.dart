import 'package:get_it/get_it.dart';
import 'package:identity_demo/features/auth/application/auth_service.dart';

import '../../features/auth/application/auth_bloc.dart';

final getIt = GetIt.instance;

void registerServices() {
  registerAuthServices();
}

void registerAuthServices() {
  getIt.registerSingleton<AuthService>(AuthService());
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(authService: getIt<AuthService>()),
  );
}
