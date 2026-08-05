import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/core/union_state/union_state_constants.dart';

part 'union_state.freezed.dart';
part 'union_state.g.dart';

@Freezed(
  genericArgumentFactories: true,
  unionKey: unionKey,
  unionValueCase: FreezedUnionCase.none,
)
sealed class UnionState<T> with _$UnionState {
  const UnionState._();

  const factory UnionState.initial() = UnionStateInitial;

  const factory UnionState.loading() = UnionStateLoading;

  const factory UnionState.error({
    String? code,
    String? message,
    @Default(0) int count,
  }) = UnionStateError;

  const factory UnionState.data(T data) = UnionStateData;

  const factory UnionState.empty() = UnionStateEmpty;

  /// Returns true if the object is of type [UnionStateData].
  bool get isData => this is UnionStateData;

  /// Returns true if the object is of type [UnionStateError].
  bool get isError => this is UnionStateError;

  /// Returns true if the object is of type [UnionStateEmpty].
  bool get isEmpty => this is UnionStateEmpty;

  /// Returns true if the object is of type [UnionStateInitial].
  bool get isInitial => this is UnionStateInitial;

  /// Returns true if the object is of type [UnionStateLoading].
  bool get isLoading => this is UnionStateLoading;

  /// Returns the error count if the object is of type [UnionStateError], otherwise returns 0.
  int get errorCount =>
      this is UnionStateError ? (this as UnionStateError).count : 0;

  /// Returns the error code if the object is of type [UnionStateError], otherwise returns an empty string.
  String get errorCode =>
      this is UnionStateError ? (this as UnionStateError).code ?? '' : '';

  /// Returns the error message if the object is of type [UnionStateError], otherwise returns null.
  String? get errorMessage =>
      this is UnionStateError ? (this as UnionStateError).message : null;

  /// Returns the error information if the object is of type [UnionStateError], otherwise returns null.
  (String?, String?, int)? get errorOrNull {
    if (this is UnionStateError) {
      final error = this as UnionStateError;
      return (error.code, error.message, error.count);
    }
    return null;
  }

  /// Returns the data if the object is of type [UnionStateData].
  T get data {
    return (this as UnionStateData).data;
  }

  /// Returns the data if the object is of type [UnionStateData], otherwise returns null.
  T? get dataOrNull {
    if (this is UnionStateData) {
      return (this as UnionStateData).data;
    }
    return null;
  }

  factory UnionState.fromJson(
    Map<String, dynamic> json,
    T Function(Object? json) fromJsonT,
  ) =>
      _$UnionStateFromJson(json, fromJsonT);
}
