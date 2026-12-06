import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/map/domain/entities/place_spots_sort.dart';
import 'package:spotshare/features/map/domain/usecases/sort_spots.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

import '../../../../helpers/spot_fixtures.dart';

void main() {
  const sort = SortSpots();
  final old = buildSpot(id: 'old', createdAt: DateTime(2026), favoriteCount: 9);
  final recent = buildSpot(
    id: 'recent',
    createdAt: DateTime(2026, 11),
    favoriteCount: 2,
  );
  final middle = buildSpot(
    id: 'middle',
    createdAt: DateTime(2026, 6),
    favoriteCount: 2,
    ratingCount: 5,
  );

  List<String> ids(List<Spot> spots) => [for (final s in spots) s.id];

  test('Plus récents : du plus récent au plus ancien', () {
    expect(ids(sort([old, recent, middle], PlaceSpotsSort.recent)), [
      'recent',
      'middle',
      'old',
    ]);
  });

  test('Plus aimés : par favoris, puis par avis, puis du plus récent', () {
    final twin = buildSpot(
      id: 'twin',
      createdAt: DateTime(2026, 12),
      favoriteCount: 2,
      ratingCount: 5,
    );

    expect(ids(sort([recent, middle, old, twin], PlaceSpotsSort.mostLiked)), [
      'old',
      'twin',
      'middle',
      'recent',
    ]);
  });

  test('ne modifie pas la liste reçue', () {
    final spots = [old, recent];

    sort(spots, PlaceSpotsSort.recent);

    expect(ids(spots), ['old', 'recent']);
  });
}
