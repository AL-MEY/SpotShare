import 'dart:math' as math;

const _earthRadiusInMeters = 6371000.0;

// Distance à vol d'oiseau (formule de haversine).
double distanceInMeters(
  double latitude1,
  double longitude1,
  double latitude2,
  double longitude2,
) {
  final lat1 = _radians(latitude1);
  final lat2 = _radians(latitude2);
  final dLat = lat2 - lat1;
  final dLon = _radians(longitude2 - longitude1);
  final a =
      math.pow(math.sin(dLat / 2), 2) +
      math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLon / 2), 2);
  return 2 * _earthRadiusInMeters * math.asin(math.sqrt(a));
}

double _radians(double degrees) => degrees * math.pi / 180;
