import 'package:resepku_app/dependencies/dependencies.dart';

import 'index.dart';

part 'recipe.freezed.dart';

@freezed
class Recipe({
  required final String id,
  required final String userId,
  required final String title,
  required final String description,
  required final RecipeCategory category,
  required final Duration prepTime,
  required final Duration cookTime,
  required final int defaultServings,
  required final String imageUrl,
  required final bool isFavorite,
  required final List<Ingredient> ingredients,
  required final List<Step> steps,
}) with _$Recipe;
