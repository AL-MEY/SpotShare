import 'package:spotshare/core/geo/geo_distance.dart';
import 'package:spotshare/features/map/domain/entities/map_marker.dart';

// Ce que fait le toucher d'un groupe de spots.
enum ClusterTap {
  // Zoomer dessus : les spots se séparent en marqueurs.
  zoomIn,

  // Ouvrir la liste des spots : zoomer ne les séparerait pas.
  showList,
}

// Décide si toucher un groupe zoome dessus ou ouvre la liste de ses spots.
//
// La liste s'ouvre quand zoomer ne sert à rien :
// - tous les spots sont au même endroit (à [samePlaceRadiusInMeters] du centre du groupe,
//   par exemple plusieurs spots à la même adresse) ;
// - ou la carte est déjà au niveau de la rue ([listZoom]) : un zoom de plus ne séparerait
//   que des spots presque collés.
class ChooseClusterTap {
  const ChooseClusterTap();

  static const samePlaceRadiusInMeters = 15.0;
  static const listZoom = 18.0;

  ClusterTap call(ClusterMarker cluster, {required double nextZoom}) {
    if (nextZoom > listZoom) return ClusterTap.showList;
    final center = cluster.position;
    final samePlace = cluster.spots.every(
      (spot) =>
          distanceInMeters(
            center.latitude,
            center.longitude,
            spot.location.latitude,
            spot.location.longitude,
          ) <=
          samePlaceRadiusInMeters,
    );
    return samePlace ? ClusterTap.showList : ClusterTap.zoomIn;
  }
}
