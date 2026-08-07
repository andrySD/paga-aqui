import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';
import 'package:paga_aqui/features/map/bloc/map_bloc.dart';

class _FakePlacesRepository implements PlacesRepository {
  @override
  Future<UnionState<List<Place>>> fetchAll() async {
    return const UnionState.data([]);
  }

  @override
  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
  }) async {
    return UnionState.data(
      Place(
        id: 'new',
        title: title,
        description: description,
        lat: lat,
        lng: lng,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    );
  }
}

void main() {
  test('starts with basemap loading', () {
    final bloc = MapBloc(_FakePlacesRepository());
    expect(bloc.state.basemapLoading, isTrue);
    expect(bloc.state.mapReady, isFalse);
    bloc.close();
  });

  test('mapReady clears loading and error flags', () async {
    final bloc = MapBloc(_FakePlacesRepository());
    bloc.add(const MapEvent.mapReady());
    await expectLater(
      bloc.stream,
      emits(
        isA<MapState>()
            .having((s) => s.mapReady, 'mapReady', isTrue)
            .having((s) => s.basemapLoading, 'basemapLoading', isFalse)
            .having((s) => s.basemapError, 'basemapError', isFalse),
      ),
    );
    await bloc.close();
  });

  test('mapErrorReported marks basemap error', () async {
    final bloc = MapBloc(_FakePlacesRepository());
    bloc.add(const MapEvent.mapErrorReported(code: 'mapTileLoadError'));
    await expectLater(
      bloc.stream,
      emits(
        isA<MapState>()
            .having((s) => s.basemapError, 'basemapError', isTrue)
            .having((s) => s.basemapLoading, 'basemapLoading', isFalse)
            .having((s) => s.mapReady, 'mapReady', isFalse),
      ),
    );
    await bloc.close();
  });

  test('markerSelected and cleared update selection', () async {
    final bloc = MapBloc(_FakePlacesRepository());

    bloc.add(
      const MapEvent.savePlaceRequested(
        title: 'Cafe',
        description: 'x',
        lat: 23.1,
        lng: -82.4,
      ),
    );
    await bloc.stream.firstWhere((s) => s.places.isNotEmpty);

    bloc.add(const MapEvent.markerSelected(placeId: 'new'));
    await expectLater(
      bloc.stream,
      emits(
        isA<MapState>().having((s) => s.selectedPlaceId, 'id', 'new'),
      ),
    );

    bloc.add(const MapEvent.markerSelectionCleared());
    await expectLater(
      bloc.stream,
      emits(
        isA<MapState>().having((s) => s.selectedPlaceId, 'id', isNull),
      ),
    );
    await bloc.close();
  });
}
