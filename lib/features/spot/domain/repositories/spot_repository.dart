import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

abstract interface class SpotRepository {
  Stream<Spot> watchSpot(String spotId);

  Stream<List<Spot>> watchRecentSpots({int limit = 20});

  // Spots déjà gardés sur l'appareil, du plus récent au plus ancien, sans interroger le serveur.
  Stream<List<Spot>> watchSavedSpots({required int limit});

  // Spots créés par [authorId], du plus récent au plus ancien.
  Stream<List<Spot>> watchSpotsByAuthor(String authorId, {int limit = 50});

  // Spots à moins de [radiusInMeters] de [center], du plus proche au plus loin.
  Stream<List<Spot>> watchNearbySpots(
    GeoPosition center, {
    double radiusInMeters = defaultNearbyRadiusInMeters,
  });

  static const defaultNearbyRadiusInMeters = 2000.0;
}
