import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

// Centre de la zone de l'onglet « À proximité » : ma position, ou un point choisi sur la carte.
sealed class FeedZoneCenter {
  const FeedZoneCenter();
}

final class AroundMe extends FeedZoneCenter {
  const AroundMe();

  @override
  bool operator ==(Object other) => other is AroundMe;

  @override
  int get hashCode => (AroundMe).hashCode;
}

final class ChosenPlace extends FeedZoneCenter {
  const ChosenPlace(this.position);

  final GeoPosition position;

  @override
  bool operator ==(Object other) =>
      other is ChosenPlace && other.position == position;

  @override
  int get hashCode => Object.hash(ChosenPlace, position);
}

// Zone de l'onglet « À proximité » : un centre et un rayon pris dans une liste fixe.
class FeedZone {
  const FeedZone({
    this.center = const AroundMe(),
    this.radiusInMeters = defaultRadiusInMeters,
  });

  // Les crans du curseur : un nombre fixe de valeurs « rondes », faciles à lire.
  static const radiiInMeters = [
    500.0,
    1000.0,
    2000.0,
    5000.0,
    10000.0,
    20000.0,
  ];
  static const defaultRadiusInMeters = 2000.0;

  final FeedZoneCenter center;
  final double radiusInMeters;

  FeedZone copyWith({FeedZoneCenter? center, double? radiusInMeters}) =>
      FeedZone(
        center: center ?? this.center,
        radiusInMeters: radiusInMeters ?? this.radiusInMeters,
      );

  @override
  bool operator ==(Object other) =>
      other is FeedZone &&
      other.center == center &&
      other.radiusInMeters == radiusInMeters;

  @override
  int get hashCode => Object.hash(center, radiusInMeters);
}
