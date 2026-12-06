import '../../domain/index.dart';

extension RecipeCategoryToString on RecipeCategory {
  String get toBackendId => switch (this) {
    .all => 'Semua',
    .breakfast => 'Sarapan',
    .lunch => 'Makan Siang',
    .dinner => 'Makan Malam',
    .snack => 'Camilan',
    .drink => 'Minuman',
  };
}

RecipeCategory recipeCategoryFromString(String category) => switch (category) {
  'Semua' => .all,
  'Sarapan' => .breakfast,
  'Makan Siang' => .lunch,
  'Makan Malam' => .dinner,
  'Camilan' => .snack,
  'Minuman' => .drink,
  _ => .all,
};
