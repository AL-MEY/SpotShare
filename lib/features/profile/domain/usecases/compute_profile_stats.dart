import 'package:spotshare/features/profile/domain/entities/profile_stats.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

// Additionne les compteurs que Firestore tient déjà à jour sur chaque spot
// (favoriteCount, ratingCount) : pas de requête en plus.
class ComputeProfileStats {
  const ComputeProfileStats();

  ProfileStats call(List<Spot> spots) => ProfileStats(
    spotCount: spots.length,
    favoritesReceived: spots.fold(0, (sum, s) => sum + s.favoriteCount),
    reviewsReceived: spots.fold(0, (sum, s) => sum + s.ratingCount),
  );
}
