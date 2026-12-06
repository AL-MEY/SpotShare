import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/presentation/external_map_urls.dart';

void main() {
  const spot = GeoPosition(latitude: 48.8566, longitude: 2.3522);

  group('directionsUrl', () {
    test('Google Maps : itinéraire à pied vers le spot', () {
      final url = directionsUrl(spot, apple: false);

      expect(url.scheme, 'https');
      expect(url.host, 'www.google.com');
      expect(url.path, '/maps/dir/');
      expect(url.queryParameters, {
        'api': '1',
        'destination': '48.8566,2.3522',
        'travelmode': 'walking',
      });
    });

    test('Apple Plans : itinéraire à pied vers le spot', () {
      final url = directionsUrl(spot, apple: true);

      expect(url.host, 'maps.apple.com');
      expect(url.queryParameters, {'daddr': '48.8566,2.3522', 'dirflg': 'w'});
    });
  });

  group('placeUrl', () {
    test('Google Maps : recherche sur les coordonnées', () {
      final url = placeUrl(spot, label: 'Café', apple: false);

      expect(url.path, '/maps/search/');
      expect(url.queryParameters['query'], '48.8566,2.3522');
    });

    test('Apple Plans : coordonnées et nom du spot encodé', () {
      final url = placeUrl(spot, label: 'Café du coin', apple: true);

      expect(url.queryParameters, {
        'll': '48.8566,2.3522',
        'q': 'Café du coin',
      });
      expect(url.toString(), contains('q=Caf%C3%A9+du+coin'));
    });
  });
}
