import '../../domain/index.dart';
import '../models/index.dart';
import 'index.dart';

extension RecipeModelToRecipe on RecipeModel {
  Recipe toRecipe() {
    return Recipe(
      id: id ?? '',
      userId: userId ?? '',
      title: title ?? '',
      description: description ?? '',
      category: recipeCategoryFromString(category ?? ''),
      prepTime: Duration(minutes: prepTimeMinutes ?? 0),
      cookTime: Duration(minutes: cookTimeMinutes ?? 0),
      defaultServings: defaultServings ?? 1,
      imageUrl: imageUrl ?? '',
      isFavorite: isFavorite ?? false,
      ingredients:
          ingredients?.map((i) => i.toIngredient()).toList() ?? const [],
      steps: steps?.map((s) => s.toStep()).toList() ?? const [],
    );
  }
}

extension IngredientModelToIngredient on IngredientModel {
  Ingredient toIngredient() {
    return Ingredient(
      id: id ?? '',
      name: name ?? '',
      quantity: quantity ?? 1,
      unit: unit ?? '',
    );
  }
}

extension StepModelToStep on StepModel {
  Step toStep() {
    return Step(
      id: id ?? '',
      stepNumber: stepNumber ?? 1,
      instruction: instruction ?? '',
      timer: Duration(seconds: timerSeconds ?? 0),
    );
  }
}
