import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/features/map/place_share_text.dart';

void main() {
  group('formatPlaceShareMessage', () {
    test('includes title types map coordinates and attribution', () {
      final message = formatPlaceShareMessage(
        title: 'Cafe La Habana',
        typeLabels: const ['Cafe', 'Market'],
        latitude: 23.1,
        longitude: -82.4,
        attribution: 'Shared from the Paga Aquí app',
      );

      expect(
        message,
        'Cafe La Habana\n'
        'Cafe, Market\n\n'
        'https://www.google.com/maps/search/?api=1&query=23.1%2C-82.4\n\n'
        'Shared from the Paga Aquí app',
      );
    });

    test('omits the types line and its newline when types are empty', () {
      final message = formatPlaceShareMessage(
        title: 'Cafe La Habana',
        typeLabels: const [],
        latitude: 0,
        longitude: 0,
        attribution: 'Shared from the Paga Aquí app',
      );

      expect(message, startsWith('Cafe La Habana\n\nhttps://'));
      expect(message, isNot(contains('Cafe La Habana\n\n\n')));
    });

    test('preserves signed decimal coordinates in the map query', () {
      final url = googleMapsSearchUrl(
        latitude: -0.000001,
        longitude: 179.999999,
      );
      final uri = Uri.parse(url);

      expect(uri.queryParameters['query'], '-0.000001,179.999999');
      expect(uri.queryParameters['api'], '1');
    });
  });
}
