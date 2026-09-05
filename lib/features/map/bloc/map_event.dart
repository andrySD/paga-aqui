part of 'map_bloc.dart';

@freezed
class MapEvent with _$MapEvent {
  const factory MapEvent.started() = _MapEventStarted;
  const factory MapEvent.placesRefreshRequested() =
      _MapEventPlacesRefreshRequested;
  const factory MapEvent.placesRefreshHintDismissed() =
      _MapEventPlacesRefreshHintDismissed;
  const factory MapEvent.mapReady() = _MapEventMapReady;
  const factory MapEvent.mapErrorReported({
    @Default('mapTileLoadError') String code,
    @Default('') String message,
  }) = _MapEventMapErrorReported;
  const factory MapEvent.savePlaceRequested({
    required String title,
    required String description,
    required double lat,
    required double lng,
    @Default([]) List<PlaceType> types,
  }) = _MapEventSavePlaceRequested;
  const factory MapEvent.typeFilterToggled({required PlaceType type}) =
      _MapEventTypeFilterToggled;
  const factory MapEvent.typeFilterCleared() = _MapEventTypeFilterCleared;
  const factory MapEvent.searchQueryChanged({required String query}) =
      _MapEventSearchQueryChanged;
  const factory MapEvent.savePlaceHandled() = _MapEventSavePlaceHandled;
  const factory MapEvent.placesChanged({required PlacesChange change}) =
      _MapEventPlacesChanged;
  const factory MapEvent.markerSelected({required String placeId}) =
      _MapEventMarkerSelected;
  const factory MapEvent.markerSelectionCleared() =
      _MapEventMarkerSelectionCleared;
  const factory MapEvent.focusPlaceRequested({required String placeId}) =
      _MapEventFocusPlaceRequested;
  const factory MapEvent.createDraftStarted({
    required double lat,
    required double lng,
  }) = _MapEventCreateDraftStarted;
  const factory MapEvent.createDraftCleared() = _MapEventCreateDraftCleared;
  const factory MapEvent.retryPressed() = _MapEventRetryPressed;
}
