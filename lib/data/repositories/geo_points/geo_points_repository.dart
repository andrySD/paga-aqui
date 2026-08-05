import 'package:paga_aqui/data/models/geo_point/geo_point.dart';

abstract class GeoPointsRepository {
  Future<List<GeoPoint>> fetchAll();

  Future<GeoPoint> insert({
    required double lat,
    required double lng,
  });
}
