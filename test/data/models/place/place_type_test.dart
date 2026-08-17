import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/models/place/place.dart';
import 'package:paga_aqui/data/models/place/place_type.dart';

Map<String, dynamic> _placeJson({Object? types}) => {
  'id': 'p1',
  'title': 'Cafe',
  'description': 'd',
  'lat': 23.1,
  'lng': -82.4,
  'created_at': '2026-01-01T00:00:00.000Z',
  if (types != null) 'types': types,
};

void main() {
  test('fromJson missing types becomes empty list', () {
    final place = Place.fromJson(_placeJson());
    expect(place.types, isEmpty);
  });

  test('fromJson null types becomes empty list', () {
    final place = Place.fromJson(_placeJson(types: null));
    expect(place.types, isEmpty);
  });

  test('fromJson drops unknown values and duplicates', () {
    final place = Place.fromJson(
      _placeJson(types: ['cafe', 'spaceship', 'cafe', 'fast_food', 12]),
    );
    expect(place.types, [PlaceType.cafe, PlaceType.fastFood]);
  });

  test('fromJson remaps retired store, general_commerce, and services tags', () {
    final place = Place.fromJson(
      _placeJson(
        types: ['store', 'general_commerce', 'services', 'bar', 'pharmacy'],
      ),
    );
    expect(place.types, [
      PlaceType.generalStore,
      PlaceType.otherServices,
      PlaceType.bar,
      PlaceType.pharmacy,
    ]);
  });

  test('toJson writes unique wire values', () {
    final json = Place(
      id: 'p1',
      title: 'Cafe',
      description: 'd',
      lat: 23.1,
      lng: -82.4,
      createdAt: DateTime.utc(2026, 1, 1),
      types: const [
        PlaceType.generalStore,
        PlaceType.generalStore,
        PlaceType.cafe,
      ],
    ).toJson();
    expect(json['types'], ['general_store', 'cafe']);
  });

  test('round-trips every catalog wire value', () {
    expect(PlaceType.values, hasLength(27));
    for (final type in PlaceType.values) {
      expect(PlaceType.tryParse(type.wireValue), type);
    }
    expect(PlaceType.tryParse('fast_food'), PlaceType.fastFood);
    expect(PlaceType.tryParse('bar'), PlaceType.bar);
    expect(PlaceType.tryParse('lodging'), PlaceType.lodging);
  });

  test('tryParse rejects unknown wire values', () {
    expect(PlaceType.tryParse('cafe'), PlaceType.cafe);
    expect(PlaceType.tryParse('hotel'), isNull);
    expect(PlaceType.tryParse(null), isNull);
  });

  test('inCategory splits the catalog without overlap or leftovers', () {
    expect(PlaceType.inCategory(PlaceTypeCategory.food), hasLength(7));
    expect(PlaceType.inCategory(PlaceTypeCategory.shopping), hasLength(11));
    expect(PlaceType.inCategory(PlaceTypeCategory.services), hasLength(9));
    expect({
      ...PlaceType.inCategory(PlaceTypeCategory.food),
      ...PlaceType.inCategory(PlaceTypeCategory.shopping),
      ...PlaceType.inCategory(PlaceTypeCategory.services),
    }, unorderedEquals(PlaceType.values));
  });
}
