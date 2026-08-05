part of 'map_bloc.dart';

@freezed
abstract class MapState with _$MapState {
  const factory MapState({
    @Default([]) List<Place> places,
    @Default(UnionState<List<Place>>.initial())
    UnionState<List<Place>> placesLoad,
    @Default(UnionState<Place>.initial()) UnionState<Place> placeSave,
    @Default(false) bool mapReady,
    @Default(false) bool tileError,
    @Default(0) int tileLayerKey,
  }) = _MapState;
}
