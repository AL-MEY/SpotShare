import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/entities/spot_media.dart';

// Nombre de spots suivants dont on télécharge la première image à l'avance.
const feedPreloadAhead = 3;

// Images à télécharger avant qu'elles soient affichées, quand le spot [index] est à l'écran :
// - les autres médias du spot affiché (son carrousel horizontal) ;
// - le premier média des [feedPreloadAhead] spots suivants.
// Pour une vidéo, c'est son aperçu (affiché pendant que la vidéo charge).
// Dart pur : testable sans Flutter.
List<String> feedPreloadUrls(List<Spot> spots, int index) {
  if (index < 0 || index >= spots.length) return const [];
  final current = spots[index].media.skip(1).map(_imageUrl);
  final upcoming = spots
      .skip(index + 1)
      .take(feedPreloadAhead)
      .map((spot) => spot.media.firstOrNull)
      .nonNulls
      .map(_imageUrl);
  return [...current, ...upcoming];
}

String _imageUrl(SpotMedia media) => switch (media) {
  SpotPhoto(:final url) => url,
  SpotVideo(:final thumbnailUrl) => thumbnailUrl,
};
