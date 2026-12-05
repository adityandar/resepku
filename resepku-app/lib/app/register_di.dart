import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/features/feature_injection.dart';

class RegisterDi {
  static Future<void> init() async {
    await _initCore();
    await FeatureInjection.init();
    await CubitInjection.init();
  }

  static Future<void> _initCore() async {
    di.registerLazySingleton<AppLocalStorage>(
      SharedPreferencesLocalStorage.new,
    );
    di.registerLazySingleton<AppPackageInfo>(AppPackageInfoPlus.new);
    di.registerLazySingleton(AppAlice.new);
    di.registerLazySingleton(AppApiClient.new);
  }
}
