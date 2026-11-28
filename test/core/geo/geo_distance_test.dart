import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/geo/geo_distance.dart';

void main() {
  test('vaut zéro entre un point et lui-même', () {
    expect(distanceInMeters(48.8566, 2.3522, 48.8566, 2.3522), 0);
  });

  test('Paris-Lyon fait environ 391,5 km', () {
    final distance = distanceInMeters(48.8566, 2.3522, 45.7640, 4.8357);

    expect(distance, closeTo(391499, 500));
  });

  test('est symétrique', () {
    expect(
      distanceInMeters(48.8566, 2.3522, 45.7640, 4.8357),
      distanceInMeters(45.7640, 4.8357, 48.8566, 2.3522),
    );
  });
}
