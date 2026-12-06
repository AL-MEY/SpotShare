import 'package:flutter_test/flutter_test.dart';
import 'package:spotshare/features/map/domain/entities/map_marker.dart';
import 'package:spotshare/features/map/domain/usecases/choose_cluster_tap.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

import '../../../../helpers/spot_fixtures.dart';

void main() {
  const choose = ChooseClusterTap();
  const center = GeoPosition(latitude: 48.8566, longitude: 2.3522);

  ClusterMarker clusterAt(List<GeoPosition> positions) => ClusterMarker(
    spots: [
      for (var i = 0; i < positions.length; i++)
        buildSpot(id: 's$i', location: positions[i]),
    ],
    position: center,
  );

  test('des spots à la même adresse ouvrent la liste', () {
    final cluster = clusterAt([center, center, center]);

    expect(choose(cluster, nextZoom: 17.5), ClusterTap.showList);
  });

  test('des spots à quelques mètres comptent comme le même endroit', () {
    // 0,0001° de latitude ≈ 11 m.
    final cluster = clusterAt([
      center,
      const GeoPosition(latitude: 48.8567, longitude: 2.3522),
    ]);

    expect(choose(cluster, nextZoom: 17.5), ClusterTap.showList);
  });

  test('des spots séparables zooment', () {
    // 0,0005° de latitude ≈ 55 m.
    final cluster = clusterAt([
      const GeoPosition(latitude: 48.85635, longitude: 2.3522),
      const GeoPosition(latitude: 48.85685, longitude: 2.3522),
    ]);

    expect(choose(cluster, nextZoom: 17.5), ClusterTap.zoomIn);
  });

  test(
    'au niveau de la rue, la liste s’ouvre même pour des spots séparables',
    () {
      final cluster = clusterAt([
        const GeoPosition(latitude: 48.85635, longitude: 2.3522),
        const GeoPosition(latitude: 48.85685, longitude: 2.3522),
      ]);

      expect(choose(cluster, nextZoom: 19), ClusterTap.showList);
    },
  );
}
