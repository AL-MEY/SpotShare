import 'package:spotshare/features/map/domain/entities/map_zone.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

// Zones de carte téléchargées sur cet appareil.
abstract interface class MapZoneRepository {
  // De la plus récente à la plus ancienne.
  Future<List<MapZone>> zones();

  // Avancement de 0 à 1 ; le flux se termine quand la zone est enregistrée.
  // En échec, rien n'est gardé.
  Stream<double> download({
    required String name,
    required GeoPosition center,
    required double radiusInMeters,
  });

  Future<void> delete(int id);
}
