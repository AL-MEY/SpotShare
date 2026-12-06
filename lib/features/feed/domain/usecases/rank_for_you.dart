import 'dart:math' as math;

import 'package:spotshare/features/spot/domain/entities/spot.dart';

// Ordre de l'onglet « Pour toi » : un spot populaire remonte, puis redescend en vieillissant.
// Même idée que le classement de Hacker News : score = popularité / âge^1,5.
class RankForYou {
  const RankForYou();

  // Un favori compte double : c'est un geste plus fort qu'un avis.
  static const favoriteWeight = 2;

  // Décalage de l'âge : un spot tout juste publié n'a pas un score infini.
  static const ageOffsetInHours = 2;
  static const gravity = 1.5;

  List<Spot> call(List<Spot> spots, {required DateTime now}) {
    final scored = [for (final spot in spots) (spot, _score(spot, now))];
    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final (spot, _) in scored) spot];
  }

  double _score(Spot spot, DateTime now) {
    // + 1 : un spot sans favori ni avis garde un score, classé par fraîcheur.
    final popularity =
        spot.favoriteCount * favoriteWeight + spot.ratingCount + 1;
    final ageInHours = math.max(
      0,
      now.difference(spot.createdAt).inMinutes / 60,
    );
    return popularity / math.pow(ageInHours + ageOffsetInHours, gravity);
  }
}
