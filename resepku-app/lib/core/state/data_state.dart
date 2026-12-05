import 'package:freezed_annotation/freezed_annotation.dart';

part 'data_state.freezed.dart';

/// Generic state for loading a piece of data (or running an action).
///
/// An empty list is just `success([])`; an action without a result is
/// `DataState<void>.success(null)`.
///
/// This is *state*: what the screen shows now (spinner, data, inline error,
/// banner). One-time events (toast, pop, push, haptic) are not state, emit them
/// as a presentation effect with `bloc_presentation`.
@freezed
sealed class DataState<T> with _$DataState<T> {
  const DataState._();

  const factory DataState.initial() = DataInitial<T>;

  /// [previous] keeps the last loaded data so the UI can show it while refreshing.
  const factory DataState.loading({@Default('') String message, T? previous}) =
      DataLoading<T>;

  const factory DataState.success(T data) = DataSuccess<T>;

  const factory DataState.failure({@Default('') String message}) =
      DataFailure<T>;

  bool get isLoading => this is DataLoading<T>;
  bool get isSuccess => this is DataSuccess<T>;
  bool get isFailure => this is DataFailure<T>;

  T? get dataOrNull => switch (this) {
    DataSuccess<T>(:final data) => data,
    DataLoading<T>(:final previous) => previous,
    _ => null,
  };

  String? get errorOrNull => switch (this) {
    DataFailure<T>(:final message) => message,
    _ => null,
  };
}
