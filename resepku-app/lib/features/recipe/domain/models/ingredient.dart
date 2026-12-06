import 'package:resepku_app/dependencies/dependencies.dart';

part 'ingredient.freezed.dart';

@freezed
class Ingredient({
  required final String id,
  required final String name,
  required final int quantity,
  required final String unit,
}) with _$Ingredient;
