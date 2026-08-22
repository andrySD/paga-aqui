import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/places_change.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/map/bloc/place_report_cubit.dart';

Place _place() => Place(
  id: 'p1',
  title: 'A',
  description: '',
  lat: 1,
  lng: 2,
  createdAt: DateTime.utc(2026, 1, 1),
);

class _FakePlacesRepository implements PlacesRepository {
  int reportCalls = 0;
  UnionState<Place> next = UnionState.data(_place().copyWith(reportCount: 1));
  Completer<void>? gate;

  @override
  Stream<PlacesChange> get changes => const Stream.empty();

  @override
  Future<List<Place>> loadCached() async => const [];

  @override
  bool get isRefreshHintSeen => true;

  @override
  Future<void> markRefreshHintSeen() async {}

  @override
  Future<UnionState<List<Place>>> sync({bool forceFull = false}) async =>
      const UnionState.empty();

  @override
  Future<UnionState<List<Place>>> fetchAll() async => const UnionState.empty();

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async => const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> update({
    required String id,
    required String title,
    required String description,
    required double lat,
    required double lng,
    List<PlaceType> types = const [],
  }) async => const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> hide(String id) async =>
      const UnionState.error(code: 'unused', message: '');

  @override
  Future<UnionState<Place>> report(String placeId) async {
    reportCalls++;
    final g = gate;
    if (g != null) await g.future;
    return next;
  }

  @override
  Future<void> hideOwnedInCache(String userId) async {}
}

void main() {
  test('report success emits data', () async {
    final repo = _FakePlacesRepository();
    final cubit = PlaceReportCubit(repo);

    await cubit.report('p1');

    expect(cubit.state.report.isData, isTrue);
    expect(cubit.state.report.data.reportCount, 1);
    expect(repo.reportCalls, 1);
    await cubit.close();
  });

  test('ignores second report while loading', () async {
    final repo = _FakePlacesRepository()..gate = Completer<void>();
    final cubit = PlaceReportCubit(repo);

    final first = cubit.report('p1');
    await pumpEventQueue();
    expect(cubit.state.report.isLoading, isTrue);

    await cubit.report('p1');
    expect(repo.reportCalls, 1);

    repo.gate!.complete();
    await first;
    expect(repo.reportCalls, 1);
    await cubit.close();
  });

  test('report error preserves error code', () async {
    final repo = _FakePlacesRepository()
      ..next = const UnionState.error(code: 'already_reported', message: 'dup');
    final cubit = PlaceReportCubit(repo);

    await cubit.report('p1');

    expect(cubit.state.report.isError, isTrue);
    expect(cubit.state.report.errorCode, 'already_reported');
    await cubit.close();
  });
}
