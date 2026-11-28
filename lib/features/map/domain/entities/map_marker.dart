import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot/domain/entities/spot.dart';

// Ce que la carte affiche : un spot seul ou un groupe de spots trop proches à ce zoom.
sealed class MapMarker {
  const MapMarker();

  GeoPosition get position;
}

final class SpotMarker extends MapMarker {
  const SpotMarker(this.spot);

  final Spot spot;

  @override
  GeoPosition get position => spot.location;

  @override
  bool operator ==(Object other) => other is SpotMarker && other.spot == spot;

  @override
  int get hashCode => spot.hashCode;
}

final class ClusterMarker extends MapMarker {
  const ClusterMarker({required this.spots, required this.position});

  final List<Spot> spots;

  @override
  final GeoPosition position;

  @override
  bool operator ==(Object other) =>
      other is ClusterMarker &&
      other.position == position &&
      other.spots.length == spots.length &&
      Iterable<int>.generate(spots.length)
          .every((i) => other.spots[i] == spots[i]);

  @override
  int get hashCode => Object.hash(position, Object.hashAll(spots));
}
