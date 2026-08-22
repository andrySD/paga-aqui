import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/profile/bloc/creator_alerts_cubit.dart';

Place _place({
  required String id,
  String createdBy = 'u1',
  int reportCount = 0,
  bool isHidden = false,
}) =>
    Place(
      id: id,
      title: id,
      description: '',
      lat: 23,
      lng: -82,
      createdAt: DateTime.utc(2026, 1, 1),
      createdBy: createdBy,
      reportCount: reportCount,
      isHidden: isHidden,
    );

class _FakePlacesRepository implements PlacesRepository {
  _FakePlacesRepository(this.cached);

  List<Place> cached;
  final _changes = StreamController<PlacesChange>.broadcast();

  void emit(PlacesChange change) => _changes.add(change);

  @override
  Stream<PlacesChange> get changes => _changes.stream;

  @override
  Future<List<Place>> loadCached() async => List<Place>.from(cached);

  @override
  bool get isRefreshHintSeen => true;

  @override
  Future<void> markRefreshHintSeen() async {}

  @override
  Future<UnionState<List<Place>>> sync({bool forceFull = false}) async =>
      const UnionState.empty();

  @override
  Future<UnionState<List<Place>>> fetchAll() async =>
      const UnionState.empty();

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> hide(String id) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> report(String placeId) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<void> hideOwnedInCache(String userId) async {}

  void dispose() => _changes.close();
}

void main() {
  test('needsCreatorAttention is false at 10 and true at 11', () {
    expect(_place(id: 'a', reportCount: 10).needsCreatorAttention, isFalse);
    expect(_place(id: 'b', reportCount: 11).needsCreatorAttention, isTrue);
  });

  test('hasAttention false when owned place is at threshold edge (10)',
      () async {
    final repo = _FakePlacesRepository([
      _place(id: 'a', reportCount: 10),
    ]);
    final cubit = CreatorAlertsCubit(repo)..authChanged(userId: 'u1');
    await pumpEventQueue();

    expect(cubit.state.hasAttention, isFalse);
    await cubit.close();
    repo.dispose();
  });

  test('hasAttention true when owned place exceeds threshold', () async {
    final repo = _FakePlacesRepository([
      _place(id: 'a', reportCount: 11),
      _place(id: 'b', createdBy: 'other', reportCount: 99),
    ]);
    final cubit = CreatorAlertsCubit(repo)..authChanged(userId: 'u1');
    await pumpEventQueue();

    expect(cubit.state.hasAttention, isTrue);
    await cubit.close();
    repo.dispose();
  });

  test('ignores hidden owned places above threshold', () async {
    final repo = _FakePlacesRepository([
      _place(id: 'a', reportCount: 11, isHidden: true),
    ]);
    final cubit = CreatorAlertsCubit(repo)..authChanged(userId: 'u1');
    await pumpEventQueue();

    expect(cubit.state.hasAttention, isFalse);
    await cubit.close();
    repo.dispose();
  });

  test('clears attention when auth signed out', () async {
    final repo = _FakePlacesRepository([
      _place(id: 'a', reportCount: 11),
    ]);
    final cubit = CreatorAlertsCubit(repo)..authChanged(userId: 'u1');
    await pumpEventQueue();
    expect(cubit.state.hasAttention, isTrue);

    cubit.authChanged();
    expect(cubit.state.hasAttention, isFalse);
    expect(cubit.state.userId, isNull);

    await cubit.close();
    repo.dispose();
  });

  test('refresh after places change clears badge when count drops', () async {
    final place = _place(id: 'a', reportCount: 11);
    final repo = _FakePlacesRepository([place]);
    final cubit = CreatorAlertsCubit(repo)..authChanged(userId: 'u1');
    await pumpEventQueue();
    expect(cubit.state.hasAttention, isTrue);

    repo.cached = [place.copyWith(reportCount: 0)];
    repo.emit(PlacesChange.upserted(place: repo.cached.single));
    await pumpEventQueue();

    expect(cubit.state.hasAttention, isFalse);
    await cubit.close();
    repo.dispose();
  });
}
