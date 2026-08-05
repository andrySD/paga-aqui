part of 'map_bloc.dart';

@freezed
abstract class MapState with _$MapState {
  const factory MapState({
    @Default([]) List<GeoPoint> points,
    @Default(false) bool isLoadingPoints,
    @Default(false) bool isSavingPoint,
    @Default(false) bool mapReady,
    @Default(false) bool tileError,
    @Default(0) int tileLayerKey,
    @Default(false) bool loadError,
    @Default(false) bool saveError,
  }) = _MapState;
}
