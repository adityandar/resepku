import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';

import '../../../index.dart';

part 'recipe_cubit.freezed.dart';
part 'recipe_state.dart';

class RecipeCubit extends Cubit<RecipeState> {
  RecipeCubit(this._repository)
    : super(RecipeState(recipes: const [], loadState: DataInitial()));

  final RecipeRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(loadState: DataState.loading(), recipes: const []));
    final recipes = await _repository.getRecipes();
    recipes.fold(
      ifLeft: (l) =>
          emit(state.copyWith(loadState: DataFailure(message: l.message))),
      ifRight: (r) {
        emit(state.copyWith(loadState: DataSuccess(r), recipes: r));
      },
    );
  }
}
