import 'dart:math' as math;

import 'package:spotshare/features/map/domain/entities/map_marker.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

// Regroupe les spots qui tombent dans la même case d'une grille en pixels écran.
class ClusterSpots {
  const ClusterSpots({this.cellSize = 56});

  static const _tileSize = 512.0;

  final double cellSize;

  List<MapMarker> call(List<Spot> spots, {required double zoom}) {
    final worldSize = _tileSize * math.pow(2, zoom);
    final cells = <(int, int), List<Spot>>{};
    for (final spot in spots) {
      final (x, y) = _project(spot.location, worldSize);
      final cell = ((x / cellSize).floor(), (y / cellSize).floor());
      cells.putIfAbsent(cell, () => []).add(spot);
    }
    return [
      for (final group in cells.values)
        if (group.length == 1)
          SpotMarker(group.single)
        else
          ClusterMarker(spots: group, position: _center(group)),
    ];
  }

  // Projection Web Mercator, celle de la carte.
  (double, double) _project(GeoPosition position, double worldSize) {
    final sinLatitude = math.sin(
      position.latitude.clamp(-85.0, 85.0) * math.pi / 180,
    );
    final x = (position.longitude + 180) / 360 * worldSize;
    final y =
        (0.5 -
            math.log((1 + sinLatitude) / (1 - sinLatitude)) / (4 * math.pi)) *
        worldSize;
    return (x, y);
  }

  GeoPosition _center(List<Spot> spots) => GeoPosition(
    latitude:
        spots.fold(0.0, (sum, s) => sum + s.location.latitude) / spots.length,
    longitude:
        spots.fold(0.0, (sum, s) => sum + s.location.longitude) / spots.length,
  );
}
