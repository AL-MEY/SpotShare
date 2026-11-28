import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/map/domain/entities/search_area.dart';
import 'package:spotshare/features/map/domain/usecases/search_area_for.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

void main() {
  const areaFor = SearchAreaFor();
  const paris = GeoPosition(latitude: 48.8566, longitude: 2.3522);
  const lyon = GeoPosition(latitude: 45.7640, longitude: 4.8357);
  // ~500 m au nord de Paris.
  const nearParis = GeoPosition(latitude: 48.8611, longitude: 2.3522);

  test('carte zoomée sur un quartier : rayon minimal de 2 km', () {
    final area = areaFor(paris, zoom: 16);

    expect(area.center, paris);
    expect(area.radiusInMeters, SearchAreaFor.minRadiusInMeters);
  });

  test('carte dézoomée : le rayon suit ce que l’écran montre', () {
    // Zoom 8 à la latitude de Paris : ~201 m par point, soit ~151 km de portée.
    expect(areaFor(paris, zoom: 8).radiusInMeters, closeTo(150900, 1500));
    expect(
      areaFor(paris, zoom: 7).radiusInMeters,
      closeTo(2 * areaFor(paris, zoom: 8).radiusInMeters, 1),
    );
  });

  group('isStale', () {
    const loaded = SearchArea(center: paris, radiusInMeters: 2000);

    test('un petit glissement garde la zone chargée', () {
      const shown = SearchArea(center: nearParis, radiusInMeters: 2000);

      expect(areaFor.isStale(loaded: loaded, shown: shown), isFalse);
    });

    test('un grand déplacement demande une nouvelle zone', () {
      const shown = SearchArea(center: lyon, radiusInMeters: 2000);

      expect(areaFor.isStale(loaded: loaded, shown: shown), isTrue);
    });

    test('un dézoom net demande une zone plus grande', () {
      const shown = SearchArea(center: paris, radiusInMeters: 8000);

      expect(areaFor.isStale(loaded: loaded, shown: shown), isTrue);
    });

    test('revenir d’une grande zone à un quartier la resserre', () {
      const wide = SearchArea(center: paris, radiusInMeters: 100000);

      expect(areaFor.isStale(loaded: wide, shown: loaded), isTrue);
    });
  });
}
