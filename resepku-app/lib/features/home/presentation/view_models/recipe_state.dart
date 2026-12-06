part of 'recipe_cubit.dart';

@freezed
class RecipeState({
  required final List<Recipe> recipes,
  required final DataState<List<Recipe>> loadState,
}) with _$RecipeState;
