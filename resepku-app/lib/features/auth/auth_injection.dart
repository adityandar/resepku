import 'package:resepku_app/core/index.dart';

import 'data/index.dart';
import 'domain/index.dart';

class AuthInjection {
  const AuthInjection._();

  static Future<void> init() async {
    await _initServices();
    await _initRepositories();
    await _initUsecases();
  }

  static Future<void> _initServices() async {
    di.registerLazySingleton(LocalAuthService.new);
  }

  static Future<void> _initRepositories() async {
    di.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(di()));
  }

  static Future<void> _initUsecases() async {
    di.registerLazySingleton<GetLocalUserAndToken>(
      () => GetLocalUserAndToken(di()),
    );
  }
}
