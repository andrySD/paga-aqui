part of 'my_places_bloc.dart';

@freezed
abstract class MyPlacesState with _$MyPlacesState {
  const factory MyPlacesState({
    @Default([]) List<Place> places,
    @Default([]) List<Place> filteredPlaces,
    @Default('') String query,
    @Default(UnionState<List<Place>>.initial())
    UnionState<List<Place>> load,
    @Default(UnionState<List<Place>>.initial())
    UnionState<List<Place>> refresh,
    @Default(UnionState<Place>.initial()) UnionState<Place> placeSave,
    @Default(UnionState<Place>.initial()) UnionState<Place> placeHide,
  }) = _MyPlacesState;
}
