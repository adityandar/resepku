import 'package:resepku_app/core/index.dart';

import 'data/index.dart';
import 'domain/index.dart';

class RecipeInjection {
  const RecipeInjection._();

  static Future<void> init() async {
    await _initServices();
    await _initRepositories();
  }

  static Future<void> _initServices() async {
    di.registerLazySingleton(() => RemoteRecipeService(di()));
  }

  static Future<void> _initRepositories() async {
    di.registerLazySingleton<RecipeRepository>(
      () => RecipeRepositoryImpl(di()),
    );
  }
}
