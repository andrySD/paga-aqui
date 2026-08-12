// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'places_sync_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PlacesSyncResult _$PlacesSyncResultFromJson(Map<String, dynamic> json) =>
    _PlacesSyncResult(
      upserts: _placesFromJson(json['upserts']),
      deletedIds: _deletedIdsFromJson(json['deleted_ids']),
      serverTime: DateTime.parse(json['server_time'] as String),
    );

Map<String, dynamic> _$PlacesSyncResultToJson(_PlacesSyncResult instance) =>
    <String, dynamic>{
      'upserts': instance.upserts,
      'deleted_ids': instance.deletedIds,
      'server_time': instance.serverTime.toIso8601String(),
    };
