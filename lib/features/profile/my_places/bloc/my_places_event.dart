part of 'my_places_bloc.dart';

@freezed
class MyPlacesEvent with _$MyPlacesEvent {
  const factory MyPlacesEvent.started() = _MyPlacesEventStarted;
  const factory MyPlacesEvent.refreshRequested() =
      _MyPlacesEventRefreshRequested;
  const factory MyPlacesEvent.searchQueryChanged({required String query}) =
      _MyPlacesEventSearchQueryChanged;
  const factory MyPlacesEvent.updatePlaceRequested({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    @Default([]) List<PlaceType> types,
  }) = _MyPlacesEventUpdatePlaceRequested;
  const factory MyPlacesEvent.updatePlaceHandled() =
      _MyPlacesEventUpdatePlaceHandled;
  const factory MyPlacesEvent.hidePlaceRequested({required String placeId}) =
      _MyPlacesEventHidePlaceRequested;
  const factory MyPlacesEvent.hidePlaceHandled() =
      _MyPlacesEventHidePlaceHandled;
  const factory MyPlacesEvent.placesChanged({required PlacesChange change}) =
      _MyPlacesEventPlacesChanged;
}
