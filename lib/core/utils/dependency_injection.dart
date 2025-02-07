import 'package:get_it/get_it.dart';
import 'package:identity_demo/features/auth/application/auth_service.dart';

void registerServices() {
  GetIt.I.registerSingleton<AuthService>(AuthService());
}
