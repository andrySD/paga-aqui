part of 'map_bloc.dart';

@freezed
abstract class MapState with _$MapState {
  const factory MapState({
    @Default([]) List<Place> places,
    @Default(UnionState<List<Place>>.initial())
    UnionState<List<Place>> placesLoad,
    @Default(UnionState<List<Place>>.initial())
    UnionState<List<Place>> placesRefresh,
    @Default(UnionState<Place>.initial()) UnionState<Place> placeSave,
    @Default(false) bool mapReady,
    @Default(false) bool basemapLoading,
    @Default(false) bool basemapError,
    @Default('mapTileLoadError') String basemapErrorCode,
    @Default(false) bool showPlacesRefreshHint,
    String? selectedPlaceId,

    /// When true, MapPage should center the camera on [selectedPlace] without
    /// opening the details dialog (e.g. favorite → map navigation).
    @Default(false) bool centerOnSelection,
    @Default([]) List<PlaceType> typeFilter,
    PlaceMapPatch? lastPatch,
  }) = _MapState;

  const MapState._();

  bool get isTypeFilterActive => typeFilter.isNotEmpty;

  List<Place> get placesForMap {
    final filter = typeFilter;
    if (filter.isEmpty) return places;
    return [
      for (final place in places)
        if (place.id == MapBloc.createDraftPlaceId ||
            place.types.any(filter.contains))
          place,
    ];
  }

  Place? get selectedPlace {
    final id = selectedPlaceId;
    if (id == null) return null;
    for (final place in places) {
      if (place.id == id) return place;
    }
    return null;
  }
}
