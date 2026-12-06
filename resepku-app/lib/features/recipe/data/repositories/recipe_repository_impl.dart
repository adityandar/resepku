import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

import '../../domain/index.dart';
import '../index.dart';

class RecipeRepositoryImpl implements RecipeRepository {
  final RemoteRecipeService _service;
  const RecipeRepositoryImpl(this._service);

  @override
  Future<Either<BaseException, List<Recipe>>> getRecipes({
    String? search,
    RecipeCategory? category,
    Duration? maxCookTime,
  }) async {
    return Either.tryCatchAsync(
      action: () async {
        final recipesModel = await _service.getRecipes(
          search: search,
          category: category?.toBackendId,
          maxCookTimeMinutes: maxCookTime?.inMinutes,
        );

        return recipesModel.map((r) => r.toRecipe()).toList();
      },
      errorMapper: ExceptionWrapper().call,
    );
  }
}
