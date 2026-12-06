import 'package:resepku_app/dependencies/dependencies.dart';

part 'recipe_model.freezed.dart';
part 'recipe_model.g.dart';

@freezed
abstract class RecipeModel with _$RecipeModel {
  const RecipeModel._();

  factory RecipeModel({
    required String? id,
    required String? userId,
    required String? title,
    required String? description,
    required String? category,
    required int? prepTimeMinutes,
    required int? cookTimeMinutes,
    required int? defaultServings,
    required String? imageUrl,
    required bool? isPreSeeded,
    required bool? isFavorite,
    required DateTime? createdAt,
    required List<IngredientModel>? ingredients,
    required List<StepModel>? steps,
  }) = _RecipeModel;

  factory RecipeModel.fromJson(Map<String, dynamic> json) =>
      _$RecipeModelFromJson(json);
}

@freezed
abstract class IngredientModel with _$IngredientModel {
  const IngredientModel._();
  factory IngredientModel({
    required String? id,
    required String? name,
    required int? quantity,
    required String? unit,
  }) = _IngredientModel;

  factory IngredientModel.fromJson(Map<String, dynamic> json) =>
      _$IngredientModelFromJson(json);
}

@freezed
abstract class StepModel with _$StepModel {
  const StepModel._();

  factory StepModel({
    required String? id,
    required int? stepNumber,
    required String? instruction,
    required int? timerSeconds,
  }) = _StepModel;

  factory StepModel.fromJson(Map<String, dynamic> json) =>
      _$StepModelFromJson(json);
}
