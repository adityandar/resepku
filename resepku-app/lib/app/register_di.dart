import 'package:resepku_app/core/index.dart';

class RegisterDi {
  static Future<void> init() async {
    await _initCore();
    await _initCubit();
  }

  static Future<void> _initCore() async {
    di.registerLazySingleton<LocalStorage>(SharedPreferencesLocalStorage.new);
  }

  static Future<void> _initCubit() async {
    di.registerSingleton(SessionCubit());
  }
}
