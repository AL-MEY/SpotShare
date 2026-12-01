import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

abstract interface class SpotRepository {
  Stream<Spot> watchSpot(String spotId);

  Stream<List<Spot>> watchRecentSpots({int limit = 20});

  // Spots à moins de [radiusInMeters] de [center], du plus proche au plus loin.
  Stream<List<Spot>> watchNearbySpots(
    GeoPosition center, {
    double radiusInMeters = defaultNearbyRadiusInMeters,
  });

  static const defaultNearbyRadiusInMeters = 2000.0;
}
