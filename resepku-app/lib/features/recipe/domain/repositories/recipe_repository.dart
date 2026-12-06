import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

import '../models/index.dart';

abstract class RecipeRepository {
  Future<Either<BaseException, List<Recipe>>> getRecipes({
    String? search,
    RecipeCategory? category,
    Duration? maxCookTime,
  });
}
