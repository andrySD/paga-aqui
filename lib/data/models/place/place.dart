import 'package:freezed_annotation/freezed_annotation.dart';

part 'place.freezed.dart';
part 'place.g.dart';

@freezed
abstract class Place with _$Place {
  const Place._();

  const factory Place({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'updated_at') DateTime? updatedAt,
    @JsonKey(name: 'created_by') String? createdBy,
    @JsonKey(name: 'is_hidden') @Default(false) bool isHidden,
    @JsonKey(name: 'report_count') @Default(0) int reportCount,
    @JsonKey(name: 'report_threshold_at') DateTime? reportThresholdAt,
  }) = _Place;

  factory Place.fromJson(Map<String, dynamic> json) => _$PlaceFromJson(json);

  /// Creator warning / badge threshold: more than 10 reports.
  bool get needsCreatorAttention => reportCount > 10;
}
