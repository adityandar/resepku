import 'package:resepku_app/core/index.dart';

import '../index.dart';

class RemoteRecipeService {
  final AppApiClient _client;

  const RemoteRecipeService(this._client);

  Future<List<RecipeModel>> getRecipes({
    String? search,
    String? category,
    int? maxCookTimeMinutes,
  }) async {
    final res = await _client.get(
      'recipes',
      queryParameters: {
        'search': search,
        'category': category,
        'maxCookTime': maxCookTimeMinutes,
      },
    );

    return res.listMapData!.map(RecipeModel.fromJson).toList();
  }
}
