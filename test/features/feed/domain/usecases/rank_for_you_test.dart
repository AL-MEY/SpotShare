import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/feed/domain/usecases/rank_for_you.dart';

import '../../../../helpers/spot_fixtures.dart';

void main() {
  const rank = RankForYou();
  final now = DateTime(2026, 12, 6, 12);

  test('à popularité égale, le spot le plus récent passe devant', () {
    final old = buildSpot(
      id: 'old',
      createdAt: now.subtract(const Duration(days: 3)),
    );
    final fresh = buildSpot(
      id: 'fresh',
      createdAt: now.subtract(const Duration(hours: 1)),
    );

    final ranked = rank([old, fresh], now: now);

    expect(ranked.map((s) => s.id), ['fresh', 'old']);
  });

  test(
    'un spot très populaire de la veille passe devant un spot neuf sans favori',
    () {
      final popular = buildSpot(
        id: 'popular',
        createdAt: now.subtract(const Duration(days: 1)),
        favoriteCount: 40,
        ratingCount: 20,
      );
      final quiet = buildSpot(
        id: 'quiet',
        createdAt: now.subtract(const Duration(hours: 2)),
      );

      final ranked = rank([quiet, popular], now: now);

      expect(ranked.map((s) => s.id), ['popular', 'quiet']);
    },
  );

  test('un favori compte plus qu’un avis', () {
    final createdAt = now.subtract(const Duration(hours: 5));
    final liked = buildSpot(
      id: 'liked',
      createdAt: createdAt,
      favoriteCount: 3,
    );
    final reviewed = buildSpot(
      id: 'reviewed',
      createdAt: createdAt,
      ratingCount: 3,
    );

    final ranked = rank([reviewed, liked], now: now);

    expect(ranked.map((s) => s.id), ['liked', 'reviewed']);
  });

  test(
    'un spot daté dans le futur (horloge décalée) est traité comme neuf',
    () {
      final future = buildSpot(
        id: 'future',
        createdAt: now.add(const Duration(hours: 3)),
      );
      final old = buildSpot(
        id: 'old',
        createdAt: now.subtract(const Duration(days: 2)),
      );

      final ranked = rank([old, future], now: now);

      expect(ranked.map((s) => s.id), ['future', 'old']);
    },
  );

  test('une liste vide reste vide', () {
    expect(rank(const [], now: now), isEmpty);
  });
}
