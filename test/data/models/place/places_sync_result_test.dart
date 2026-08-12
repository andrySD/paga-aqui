import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/data/models/place/places_sync_result.dart';

void main() {
  test('fromJson parses bootstrap payload', () {
    final result = PlacesSyncResult.fromJson({
      'upserts': [
        {
          'id': 'p1',
          'title': 'Cafe',
          'description': 'd',
          'lat': 23.1,
          'lng': -82.4,
          'created_at': '2026-01-01T00:00:00.000Z',
          'is_hidden': false,
          'report_count': 0,
        },
      ],
      'deleted_ids': [],
      'server_time': '2026-03-01T00:00:00.000Z',
    });

    expect(result.upserts, hasLength(1));
    expect(result.upserts.single.title, 'Cafe');
    expect(result.deletedIds, isEmpty);
    expect(result.serverTime, DateTime.utc(2026, 3, 1));
  });

  test('fromJson parses incremental payload with deletions', () {
    final result = PlacesSyncResult.fromJson({
      'upserts': [],
      'deleted_ids': ['p1', 'p2'],
      'server_time': '2026-03-02T00:00:00.000Z',
    });

    expect(result.upserts, isEmpty);
    expect(result.deletedIds, ['p1', 'p2']);
  });

  test('fromJson treats malformed upserts as empty list', () {
    final result = PlacesSyncResult.fromJson({
      'upserts': 'not-a-list',
      'deleted_ids': null,
      'server_time': '2026-03-02T00:00:00.000Z',
    });

    expect(result.upserts, isEmpty);
    expect(result.deletedIds, isEmpty);
  });
}
