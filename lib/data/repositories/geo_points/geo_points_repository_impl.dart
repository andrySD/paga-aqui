import 'package:paga_aqui/data/models/geo_point/geo_point.dart';
import 'package:paga_aqui/data/providers/geo_points/geo_points_provider.dart';
import 'package:paga_aqui/data/repositories/geo_points/geo_points_repository.dart';

class GeoPointsRepositoryImpl implements GeoPointsRepository {
  GeoPointsRepositoryImpl(this._provider);

  final GeoPointsProvider _provider;

  @override
  Future<List<GeoPoint>> fetchAll() async {
    final rows = await _provider.fetchAll();
    return rows.map(GeoPoint.fromJson).toList();
  }

  @override
  Future<GeoPoint> insert({
    required double lat,
    required double lng,
  }) async {
    final row = await _provider.insert(lat: lat, lng: lng);
    return GeoPoint.fromJson(row);
  }
}
