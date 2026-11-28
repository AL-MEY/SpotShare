import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/core/geo/geohash.dart';

void main() {
  // Valeurs de référence : geofire-common, la bibliothèque de la Cloud Function.
  test('donne le même geohash que la Cloud Function', () {
    expect(geohashFor(48.8566, 2.3522), 'u09tvw0f6');
    expect(geohashFor(45.7640, 4.8357), 'u05kq514x');
    expect(geohashFor(-33.8688, 151.2093, precision: 5), 'r3gx2');
  });

  test('un préfixe plus court désigne la cellule qui contient le point', () {
    expect(
      geohashFor(48.8566, 2.3522),
      startsWith(geohashFor(48.8566, 2.3522, precision: 5)),
    );
  });

  test('les préfixes autour d’un point contiennent sa propre cellule', () {
    final prefixes = geohashPrefixesAround(48.8566, 2.3522, 2000);

    expect(prefixes, contains('u09tv'));
    expect(prefixes.length, inInclusiveRange(1, 9));
    expect(prefixes.every((p) => p.length == 5), isTrue);
  });

  test('un grand rayon passe à des cellules plus grandes', () {
    final city = geohashPrefixesAround(48.8566, 2.3522, 10000);
    final region = geohashPrefixesAround(48.8566, 2.3522, 100000);
    final continent = geohashPrefixesAround(48.8566, 2.3522, 2000000);

    expect(city, contains('u09t'));
    expect(city.every((p) => p.length == 4), isTrue);
    expect(region, contains('u09'));
    expect(region.every((p) => p.length == 3), isTrue);
    expect(continent, contains('u'));
    expect(continent.every((p) => p.length == 1), isTrue);
    expect(continent.length, lessThanOrEqualTo(9));
  });

  test('un point à la limite du rayon tombe dans une cellule retenue', () {
    // 2 km au nord de Paris : environ 0,018° de latitude.
    final prefixes = geohashPrefixesAround(48.8566, 2.3522, 2000);

    expect(prefixes, contains(geohashFor(48.8745, 2.3522, precision: 5)));
  });
}
