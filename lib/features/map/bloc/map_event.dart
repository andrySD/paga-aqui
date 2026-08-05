part of 'map_bloc.dart';

@freezed
class MapEvent with _$MapEvent {
  const factory MapEvent.started() = _MapEventStarted;
  const factory MapEvent.mapReady() = _MapEventMapReady;
  const factory MapEvent.mapTapped({
    required double lat,
    required double lng,
  }) = _MapEventMapTapped;
  const factory MapEvent.tileErrorReported() = _MapEventTileErrorReported;
  const factory MapEvent.retryPressed() = _MapEventRetryPressed;
}
