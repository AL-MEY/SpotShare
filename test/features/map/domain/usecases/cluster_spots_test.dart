import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/map/domain/entities/map_marker.dart';
import 'package:spotshare/features/map/domain/usecases/cluster_spots.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

import '../../../../helpers/spot_fixtures.dart';

void main() {
  const cluster = ClusterSpots();
  const paris = GeoPosition(latitude: 48.8566, longitude: 2.3522);
  const lyon = GeoPosition(latitude: 45.7640, longitude: 4.8357);

  test('ne renvoie rien sans spot', () {
    expect(cluster(const [], zoom: 16), isEmpty);
  });

  test('deux spots éloignés restent deux marqueurs', () {
    final spots = [buildSpot(id: 'a'), buildSpot(id: 'b', location: lyon)];

    final markers = cluster(spots, zoom: 16);

    expect(markers, [SpotMarker(spots[0]), SpotMarker(spots[1])]);
  });

  test('deux spots au même endroit forment un groupe centré dessus', () {
    final spots = [buildSpot(id: 'a'), buildSpot(id: 'b')];

    final markers = cluster(spots, zoom: 16);

    expect(markers, hasLength(1));
    final group = markers.single as ClusterMarker;
    expect(group.spots, spots);
    expect(group.position.latitude, closeTo(paris.latitude, 1e-9));
    expect(group.position.longitude, closeTo(paris.longitude, 1e-9));
  });

  test('dézoomer regroupe des spots séparés à fort zoom', () {
    final spots = [buildSpot(id: 'a'), buildSpot(id: 'b', location: lyon)];

    expect(cluster(spots, zoom: 16), hasLength(2));
    // À zoom 0 le monde fait 512 px : toute la France tient dans une case.
    expect(cluster(spots, zoom: 0), hasLength(1));
  });
}
