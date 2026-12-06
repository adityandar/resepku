// Semua, Sarapan, Makan Siang, Makan Malam, Camilan, Minuman

enum RecipeCategory { all, breakfast, lunch, dinner, snack, drink }

extension RecipeCategoryExtension on RecipeCategory {
  String get text {
    return switch (this) {
      .all => 'All',
      .breakfast => 'Breakfast',
      .lunch => 'Lunch',
      .dinner => 'Dinner',
      .snack => 'Snack',
      .drink => 'Drink',
    };
  }
}
