import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/geo/geo_distance.dart';

void main() {
  test('Paris-Lyon fait environ 391,5 km, dans les deux sens', () {
    final distance = distanceInMeters(48.8566, 2.3522, 45.7640, 4.8357);

    expect(distance, closeTo(391499, 500));
    expect(distance, distanceInMeters(45.7640, 4.8357, 48.8566, 2.3522));
    expect(distanceInMeters(48.8566, 2.3522, 48.8566, 2.3522), 0);
  });
}
