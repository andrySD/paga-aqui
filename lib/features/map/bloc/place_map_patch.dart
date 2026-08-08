part of 'map_bloc.dart';

@freezed
sealed class PlaceMapPatch with _$PlaceMapPatch {
  const factory PlaceMapPatch.removed({required String placeId}) =
      PlaceMapPatchRemoved;
  const factory PlaceMapPatch.upserted({required Place place}) =
      PlaceMapPatchUpserted;
  const factory PlaceMapPatch.replaced({required List<Place> places}) =
      PlaceMapPatchReplaced;
}
