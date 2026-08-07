import 'package:paga_aqui/core/errors/app_error_mapper.dart';
import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/providers/places/places_provider.dart';
import 'package:paga_aqui/data/repositories/places/places_repository.dart';

class PlacesRepositoryImpl implements PlacesRepository {
  PlacesRepositoryImpl(this._provider);

  final PlacesProvider _provider;

  @override
  Future<UnionState<List<Place>>> fetchAll() async {
    try {
      final rows = await _provider.fetchAll();
      final places = rows.map(Place.fromJson).toList();
      if (places.isEmpty) {
        return const UnionState.empty();
      }
      return UnionState.data(places);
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
  }) async {
    try {
      final row = await _provider.insert(
        title: title,
        description: description,
        lat: lat,
        lng: lng,
      );
      return UnionState.data(Place.fromJson(row));
    } catch (e) {
      final appError = appErrorFromObject(e);
      return UnionState.error(code: appError.code, message: e.toString());
    }
  }
}
