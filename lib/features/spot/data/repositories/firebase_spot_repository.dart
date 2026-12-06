import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/core/geo/geo_distance.dart';
import 'package:spotshare/core/geo/geohash.dart';
import 'package:spotshare/features/spot/data/datasources/spot_remote_data_source.dart';
import 'package:spotshare/features/spot/data/mappers/spot_mapper.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';

class FirebaseSpotRepository implements SpotRepository {
  const FirebaseSpotRepository(this._remote);

  final SpotRemoteDataSource _remote;

  @override
  Stream<Spot> watchSpot(String spotId) => _remote
      .watchSpot(spotId)
      .map((doc) {
        final spot = doc.dto?.toEntity();
        if (spot != null) return spot;
        // Un document mal formé est traité comme introuvable.
        if (doc.dto != null) throw const NotFoundFailure();
        // Absent du cache : on ne sait pas encore s'il existe, donc réseau.
        throw doc.isFromCache
            ? const NetworkFailure()
            : const NotFoundFailure();
      })
      .handleError((Object e) => throw failureFrom(e));

  @override
  Stream<List<Spot>> watchRecentSpots({int limit = 20}) => _remote
      .watchRecentSpots(limit)
      .map((dtos) => dtos.map((d) => d.toEntity()).nonNulls.toList())
      .handleError((Object e) => throw failureFrom(e));

  @override
  Stream<List<Spot>> watchSpotsByAuthor(String authorId, {int limit = 50}) =>
      _remote
          .watchSpotsByAuthor(authorId, limit)
          .map((dtos) => dtos.map((d) => d.toEntity()).nonNulls.toList())
          .handleError((Object e) => throw failureFrom(e));

  @override
  Stream<List<Spot>> watchNearbySpots(
    GeoPosition center, {
    double radiusInMeters = SpotRepository.defaultNearbyRadiusInMeters,
  }) {
    double distanceTo(Spot spot) => distanceInMeters(
      center.latitude,
      center.longitude,
      spot.location.latitude,
      spot.location.longitude,
    );
    return _remote
        .watchSpotsByGeohash(
          geohashPrefixesAround(
            center.latitude,
            center.longitude,
            radiusInMeters,
          ),
        )
        .map(
          // Les cellules débordent du disque : on refiltre sur la distance réelle.
          (dtos) =>
              dtos
                  .map((d) => d.toEntity())
                  .nonNulls
                  .where((spot) => distanceTo(spot) <= radiusInMeters)
                  .toList()
                ..sort((a, b) => distanceTo(a).compareTo(distanceTo(b))),
        )
        .handleError((Object e) => throw failureFrom(e));
  }
}
