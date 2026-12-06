import 'package:flutter/material.dart';
import 'package:resepku_app/core/index.dart';
import 'package:resepku_app/dependencies/dependencies.dart';
import 'package:resepku_app/shared/index.dart';

class DataStateMultiItemBuilder<T> extends StatelessWidget {
  const new({
    super.key,
    required this.dataState,
    required this.datas,
    required this.hasReachedMax,
    required this.itemBuilder,
    required this.separatorBuilder,
    this.onFetchData,
    this.onRefresh,
  });

  const DataStateMultiItemBuilder.nonLazyLoad({
    super.key,
    required this.dataState,
    required this.datas,
    required this.itemBuilder,
    required this.separatorBuilder,
    this.onFetchData,
    this.onRefresh,
  }) : hasReachedMax = true;

  final DataState<T> dataState;
  final List<T> datas;
  final bool hasReachedMax;
  final IndexedWidgetBuilder itemBuilder;
  final IndexedWidgetBuilder separatorBuilder;
  final VoidCallback? onFetchData;
  final RefreshCallback? onRefresh;

  @override
  Widget build(BuildContext context) {
    if (datas.isNotEmpty) {
      return RefreshIndicator.adaptive(
        onRefresh: onRefresh ?? () async {},
        child: InfiniteList(
          itemCount: datas.length,
          onFetchData: onFetchData ?? () {},
          isLoading: dataState.isLoading,
          hasError: dataState.isFailure,
          itemBuilder: itemBuilder,
          centerEmpty: true,
          centerError: true,
          centerLoading: true,
          hasReachedMax: hasReachedMax,
          emptyBuilder: (context) => Column(
            mainAxisSize: .min,
            children: [
              Icon(Icons.inbox_outlined),
              Gap(AppSpacing.md),
              Text('No Data'),
            ],
          ),
          errorBuilder: (context) => Column(
            mainAxisSize: .min,
            children: [
              Icon(Icons.inbox_outlined),
              Gap(AppSpacing.md),
              Text('Error ${dataState.errorOrNull}'),
            ],
          ),
          loadingBuilder: (context) => CircularProgressIndicator.adaptive(),
          separatorBuilder: separatorBuilder,
        ),
      );
    }

    return Center(
      child: switch (dataState) {
        DataInitial() => const SizedBox.shrink(),
        DataLoading() => CircularProgressIndicator.adaptive(),
        DataSuccess() => Text(
          'Data successfully loaded but not shown, contact developer',
        ),
        DataFailure(:var errorOrNull) => Column(
          mainAxisSize: .min,
          children: [
            Icon(Icons.inbox_outlined),
            Gap(AppSpacing.md),
            Text('Error $errorOrNull'),
          ],
        ),
      },
    );
  }
}
