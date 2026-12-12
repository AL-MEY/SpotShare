import 'package:spotshare/features/map/domain/entities/place_spots_sort.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

// Trie les spots d'un même endroit. Renvoie une nouvelle liste, sans modifier l'entrée.
class SortSpots {
  const SortSpots();

  List<Spot> call(List<Spot> spots, PlaceSpotsSort sort) {
    final sorted = [...spots];
    sorted.sort(switch (sort) {
      PlaceSpotsSort.recent => _byNewest,
      PlaceSpotsSort.mostLiked => _byMostLiked,
    });
    return sorted;
  }

  static int _byNewest(Spot a, Spot b) => b.createdAt.compareTo(a.createdAt);

  // À favoris égaux, le plus noté d'abord, puis le plus récent.
  static int _byMostLiked(Spot a, Spot b) {
    final favorites = b.favoriteCount.compareTo(a.favoriteCount);
    if (favorites != 0) return favorites;
    final ratings = b.ratingCount.compareTo(a.ratingCount);
    if (ratings != 0) return ratings;
    return _byNewest(a, b);
  }
}
