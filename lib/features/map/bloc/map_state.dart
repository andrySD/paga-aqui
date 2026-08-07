part of 'map_bloc.dart';

@freezed
abstract class MapState with _$MapState {
  const factory MapState({
    @Default([]) List<Place> places,
    @Default(UnionState<List<Place>>.initial())
    UnionState<List<Place>> placesLoad,
    @Default(UnionState<Place>.initial()) UnionState<Place> placeSave,
    @Default(false) bool mapReady,
    @Default(false) bool basemapLoading,
    @Default(false) bool basemapError,
    @Default('mapTileLoadError') String basemapErrorCode,
    String? selectedPlaceId,
  }) = _MapState;

  const MapState._();

  Place? get selectedPlace {
    final id = selectedPlaceId;
    if (id == null) return null;
    for (final place in places) {
      if (place.id == id) return place;
    }
    return null;
  }
}
