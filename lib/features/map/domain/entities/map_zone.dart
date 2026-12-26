import 'package:spotshare/core/geo/geo_distance.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

// Morceau de carte gardé sur l'appareil, visible sans réseau.
class MapZone {
  const MapZone({
    required this.id,
    required this.name,
    required this.center,
    required this.sizeInBytes,
    required this.downloadedAt,
  });

  // OpenFreeMap (serveur gratuit) demande de petits téléchargements : 50 Mo au plus par demande.
  static const radiusInMeters = 5000.0;

  final int id;
  final String name;
  final GeoPosition center;
  final int sizeInBytes;
  final DateTime downloadedAt;

  bool covers(GeoPosition position) =>
      distanceInMeters(
        center.latitude,
        center.longitude,
        position.latitude,
        position.longitude,
      ) <=
      radiusInMeters;
}
