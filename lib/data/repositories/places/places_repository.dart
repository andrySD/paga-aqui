import 'package:paga_aqui/core/union_state/union_state.dart';
import 'package:paga_aqui/data/models/place/place.dart';

abstract class PlacesRepository {
  Future<UnionState<List<Place>>> fetchAll();

  Future<UnionState<Place>> insert({
    required String title,
    required String description,
    required double lat,
    required double lng,
  });
}
