import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_category.dart';

// Filtre par catégorie et par texte (titre, tags, adresse), sans tenir compte de la casse.
class FilterSpots {
  const FilterSpots();

  List<Spot> call(
    List<Spot> spots, {
    SpotCategory? category,
    String query = '',
  }) {
    final needle = query.trim().toLowerCase();
    return [
      for (final spot in spots)
        if ((category == null || spot.category == category) &&
            (needle.isEmpty || _matches(spot, needle)))
          spot,
    ];
  }

  bool _matches(Spot spot, String needle) =>
      spot.title.toLowerCase().contains(needle) ||
      spot.address.toLowerCase().contains(needle) ||
      spot.tags.any((tag) => tag.toLowerCase().contains(needle));
}
