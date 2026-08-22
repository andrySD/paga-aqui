// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'place.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Place _$PlaceFromJson(Map<String, dynamic> json) => _Place(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String,
  lat: (json['lat'] as num).toDouble(),
  lng: (json['lng'] as num).toDouble(),
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: json['updated_at'] == null
      ? null
      : DateTime.parse(json['updated_at'] as String),
  createdBy: json['created_by'] as String?,
  isHidden: json['is_hidden'] as bool? ?? false,
  needsReview: json['needs_review'] as bool? ?? false,
  reportCount: (json['report_count'] as num?)?.toInt() ?? 0,
  reportThresholdAt: json['report_threshold_at'] == null
      ? null
      : DateTime.parse(json['report_threshold_at'] as String),
  types: json['types'] == null ? const [] : placeTypesFromJson(json['types']),
);

Map<String, dynamic> _$PlaceToJson(_Place instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'lat': instance.lat,
  'lng': instance.lng,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt?.toIso8601String(),
  'created_by': instance.createdBy,
  'is_hidden': instance.isHidden,
  'needs_review': instance.needsReview,
  'report_count': instance.reportCount,
  'report_threshold_at': instance.reportThresholdAt?.toIso8601String(),
  'types': placeTypesToJson(instance.types),
};
