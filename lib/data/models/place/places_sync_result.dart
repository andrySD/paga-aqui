import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:paga_aqui/data/models/place/place.dart';

part 'places_sync_result.freezed.dart';
part 'places_sync_result.g.dart';

List<Place> _placesFromJson(Object? json) {
  if (json is! List) return const [];
  return json
      .map((e) => Place.fromJson(Map<String, dynamic>.from(e as Map)))
      .toList(growable: false);
}

List<String> _deletedIdsFromJson(Object? json) {
  if (json is! List) return const [];
  return json.map((e) => e.toString()).toList(growable: false);
}

@freezed
abstract class PlacesSyncResult with _$PlacesSyncResult {
  const factory PlacesSyncResult({
    @JsonKey(fromJson: _placesFromJson) required List<Place> upserts,
    @JsonKey(name: 'deleted_ids', fromJson: _deletedIdsFromJson)
    required List<String> deletedIds,
    @JsonKey(name: 'server_time') required DateTime serverTime,
  }) = _PlacesSyncResult;

  factory PlacesSyncResult.fromJson(Map<String, dynamic> json) =>
      _$PlacesSyncResultFromJson(json);
}
