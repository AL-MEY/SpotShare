import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/profile/domain/entities/profile_stats.dart';
import 'package:spotshare/features/profile/domain/usecases/compute_profile_stats.dart';

import '../../../../helpers/spot_fixtures.dart';

void main() {
  const compute = ComputeProfileStats();

  test('aucun spot : tout à zéro', () {
    expect(compute([]), const ProfileStats());
  });

  test('additionne les favoris et les avis reçus sur chaque spot', () {
    final stats = compute([
      buildSpot(id: 'a', favoriteCount: 3, ratingCount: 2),
      buildSpot(id: 'b', favoriteCount: 1, ratingCount: 5),
    ]);

    expect(
      stats,
      const ProfileStats(
        spotCount: 2,
        favoritesReceived: 4,
        reviewsReceived: 7,
      ),
    );
  });
}
