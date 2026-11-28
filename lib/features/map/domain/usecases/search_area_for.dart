import 'dart:math' as math;

import 'package:spotshare/core/geo/geo_distance.dart';
import 'package:spotshare/features/map/domain/entities/search_area.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/repositories/spot_repository.dart';

// Zone à interroger pour ce que la carte montre : centre de la caméra, rayon déduit du zoom.
class SearchAreaFor {
  const SearchAreaFor();

  static const minRadiusInMeters = SpotRepository.defaultNearbyRadiusInMeters;
  static const _earthCircumferenceInMeters = 40075016.686;
  static const _tileSize = 512.0;
  // Distance écran (en points) entre le centre et le bord le plus lointain d'une carte inclinée.
  static const _viewportReach = 750.0;

  SearchArea call(GeoPosition center, {required double zoom}) {
    final metersPerPoint =
        _earthCircumferenceInMeters *
        math.cos(center.latitude * math.pi / 180) /
        (_tileSize * math.pow(2, zoom));
    return SearchArea(
      center: center,
      radiusInMeters: math.max(
        minRadiusInMeters,
        metersPerPoint * _viewportReach,
      ),
    );
  }

  // Vrai quand la carte montre autre chose que la zone déjà chargée : elle a trop glissé, ou le zoom a nettement changé.
  bool isStale({required SearchArea loaded, required SearchArea shown}) {
    final drift = distanceInMeters(
      loaded.center.latitude,
      loaded.center.longitude,
      shown.center.latitude,
      shown.center.longitude,
    );
    return drift > loaded.radiusInMeters * 0.4 ||
        shown.radiusInMeters > loaded.radiusInMeters * 1.3 ||
        shown.radiusInMeters < loaded.radiusInMeters / 2;
  }
}
