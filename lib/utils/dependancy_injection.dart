import 'package:get_it/get_it.dart';
import 'package:identity_demo/features/auth/auth_service.dart';

void registerServices() {
  GetIt.I.registerLazySingleton<AuthService>(() => AuthService());
}
