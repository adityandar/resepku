import 'package:flutter/material.dart';
import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';
import 'package:resepku_app/shared/index.dart';

import '../../../index.dart';
import '../view_models/index.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => di<RecipeCubit>()..load(),
      child: HomeView(),
    );
  }
}

class HomeView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Home')),
      bottomNavigationBar: AppVersionText.bottomScreen(),
      body: BlocBuilder<RecipeCubit, RecipeState>(
        builder: (context, state) {
          final recipes = state.recipes;

          return DataStateMultiItemBuilder.nonLazyLoad(
            dataState: state.loadState,
            datas: recipes,
            onRefresh: context.read<RecipeCubit>().load,
            itemBuilder: (context, index) {
              final recipe = recipes[index];

              return ListTile(
                titleAlignment: .top,
                leading: recipe.imageUrl.isNotEmpty
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          recipe.imageUrl,
                          width: 75,
                          height: 75,
                          fit: BoxFit.cover,
                        ),
                      )
                    : null,
                title: Text(recipe.title),
                subtitle: Column(
                  crossAxisAlignment: .start,
                  mainAxisAlignment: .start,
                  children: [
                    Row(
                      children: [
                        Chip(
                          padding: AppSpacing.allSm,
                          label: Text(recipe.category.text),
                        ),
                        Gap(AppSpacing.sm),
                        Chip(
                          label: Row(
                            children: [
                              Icon(Icons.timer),
                              Gap(AppSpacing.xs),
                              Text(
                                (recipe.cookTime.inMinutes +
                                        recipe.prepTime.inMinutes)
                                    .toString(),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Text(recipe.description),
                  ],
                ),
                trailing: IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.favorite_border),
                ),
              );
            },
            separatorBuilder: (_, _) => Gap(AppSpacing.lg),
          );
        },
      ),
    );
  }
}
