import 'package:flutter_test/flutter_test.dart';
import 'package:paga_aqui/features/map/data/cuba_basemap.dart';
import 'package:paga_aqui/features/map/data/cuba_basemap_loader.dart';
import 'package:paga_aqui/features/map/presentation/map_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    CubaBasemapLoader.reset(clearTheme: true);
  });

  test('initial camera floor is above pure portrait bounds-fit', () {
    expect(MapPage.initialZoom, 6.2);
    expect(MapPage.initialZoom, greaterThan(CubaBasemap.minZoom));
  });

  test('loader reset clears memoized resources', () async {
    CubaBasemapLoader.reset(clearTheme: true);
    // A second reset must stay safe even with nothing cached.
    expect(() => CubaBasemapLoader.reset(), returnsNormally);
  });

  test('loadTheme caches Neutrino for the process', () async {
    final first = await CubaBasemapLoader.loadTheme();
    final second = await CubaBasemapLoader.loadTheme();
    expect(identical(first, second), isTrue);
    expect(first.id, isNotEmpty);
  });
}
