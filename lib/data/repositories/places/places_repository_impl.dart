import 'dart:async';

import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/providers/places/places_local_cache.dart';
import 'package:paga_aqui/data/providers/places/places_provider.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';

class PlacesRepositoryImpl implements PlacesRepository {
  PlacesRepositoryImpl(this._provider, this._localCache);

  final PlacesProvider _provider;
  final PlacesLocalCache _localCache;
  final _changesController = StreamController<PlacesChange>.broadcast();

  @override
  Stream<PlacesChange> get changes => _changesController.stream;

  @override
  Future<List<Place>> loadCached() async {
    await _localCache.bindBackend();
    return _localCache.read();
  }

  @override
  bool get isRefreshHintSeen => _localCache.isRefreshHintSeen;

  @override
  Future<void> markRefreshHintSeen() => _localCache.markRefreshHintSeen();

  @override
  Future<UnionState<List<Place>>> fetchAll() => sync(forceFull: true);

  @override
  Future<UnionState<List<Place>>> sync({bool forceFull = false}) async {
    try {
      await _localCache.bindBackend();
      if (forceFull) {
        await _localCache.writeLastSyncedAt(null);
      }
      final cursor = _localCache.readLastSyncedAt();
      var syncSince = cursor;
      var fullSnapshot = forceFull || cursor == null;
      if (!fullSnapshot) {
        final snapshot = await _localCache.readSnapshot();
        if (!snapshot.isValid) {
          // Heal missing/corrupt cache without clearing the persisted cursor
          // until the replacement write succeeds.
          fullSnapshot = true;
          syncSince = null;
        }
      }
      final result = await _provider.syncSince(syncSince);
      final visibleUpserts = result.upserts
          .where((p) => !p.isHidden)
          .toList(growable: false);

      final List<Place> merged;
      if (fullSnapshot) {
        // Full snapshot: cache becomes exactly the visible remote set.
        // Soft-hidden / deleted places are absent → dropped from disk.
        merged = visibleUpserts;
        await _localCache.write(merged);
      } else {
        merged = await _localCache.applySyncDelta(
          upserts: visibleUpserts,
          deletedIds: result.deletedIds,
        );
      }
      await _localCache.writeLastSyncedAt(result.serverTime);

      if (fullSnapshot) {
        _changesController.add(PlacesChange.replaced(places: merged));
      } else {
        for (final id in result.deletedIds) {
          _changesController.add(PlacesChange.removed(placeId: id));
        }
        for (final place in visibleUpserts) {
          _changesController.add(PlacesChange.upserted(place: place));
        }
      }

      if (merged.isEmpty) {
        return const UnionState.empty();
      }
      return UnionState.data(merged);
    } catch (e) {
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    }
  }

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async {
    try {
      final row = await _provider.insert(
        title: title,
        description: description,
        lat: lat,
        lng: lng,
        types: types,
      );
      final place = Place.fromJson(row);
      await _localCache.upsert(place);
      if (!place.isHidden) {
        _changesController.add(PlacesChange.upserted(place: place));
      }
      return UnionState.data(place);
    } catch (e) {
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    }
  }

  @override
  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async {
    try {
      final row = await _provider.update(
        id: id,
        title: title,
        description: description,
        lat: lat,
        lng: lng,
        types: types,
      );
      final place = Place.fromJson(row);
      await _localCache.upsert(place);
      if (place.isHidden) {
        _changesController.add(PlacesChange.removed(placeId: place.id));
      } else {
        _changesController.add(PlacesChange.upserted(place: place));
      }
      return UnionState.data(place);
    } catch (e) {
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    }
  }

  @override
  Future<UnionState<Place>> hide(String id) async {
    try {
      final row = await _provider.hide(id);
      final place = Place.fromJson(row);
      await _localCache.upsert(place);
      _changesController.add(PlacesChange.removed(placeId: place.id));
      return UnionState.data(place);
    } catch (e) {
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    }
  }

  @override
  Future<void> hideOwnedInCache(String userId) async {
    final current = await _localCache.read();
    final next = [
      for (final place in current)
        if (place.createdBy != userId) place,
    ];
    await _localCache.write(next);
    final visible = next
        .where((place) => !place.isHidden)
        .toList(growable: false);
    _changesController.add(PlacesChange.replaced(places: visible));
  }

  @override
  Future<UnionState<Place>> report(String placeId) async {
    try {
      final row = await _provider.report(placeId);
      final place = Place.fromJson(row);
      await _localCache.upsert(place);
      if (place.isHidden) {
        _changesController.add(PlacesChange.removed(placeId: place.id));
      } else {
        _changesController.add(PlacesChange.upserted(place: place));
      }
      return UnionState.data(place);
    } catch (e) {
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    }
  }
}
