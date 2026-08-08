import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/data/models/place/place.dart';

part 'places_change.freezed.dart';

/// Incremental places mutation for map / list consumers.
@freezed
sealed class PlacesChange with _$PlacesChange {
  /// Place is no longer visible on the map (soft-hidden).
  const factory PlacesChange.removed({required String placeId}) =
      PlacesChangeRemoved;

  /// Place inserted or updated and still visible.
  const factory PlacesChange.upserted({required Place place}) =
      PlacesChangeUpserted;

  /// Full visible list replaced (after fetchAll).
  const factory PlacesChange.replaced({required List<Place> places}) =
      PlacesChangeReplaced;
}
