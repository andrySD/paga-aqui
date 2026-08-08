part of 'favorites_bloc.dart';

@freezed
abstract class FavoritesState with _$FavoritesState {
  const factory FavoritesState({
    String? userId,
    @Default([]) List<String> favoritePlaceIds,
    @Default([]) List<Place> places,
    @Default(UnionState<List<String>>.initial())
    UnionState<List<String>> load,
    @Default(UnionState<List<String>>.initial())
    UnionState<List<String>> refresh,
    @Default(UnionState<bool>.initial()) UnionState<bool> toggle,
    String? togglingPlaceId,
    @Default(false) bool toggleAdded,
  }) = _FavoritesState;

  const FavoritesState._();

  bool isFavorite(String placeId) => favoritePlaceIds.contains(placeId);
}
