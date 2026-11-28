import 'dart:math' as math;

const _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';
const _metersPerDegree = 111320.0;

// Geohash standard (base 32), identique à celui que la Cloud Function écrit sur les spots.
String geohashFor(double latitude, double longitude, {int precision = 9}) {
  var latMin = -90.0, latMax = 90.0;
  var lonMin = -180.0, lonMax = 180.0;
  final hash = StringBuffer();
  var isLongitude = true;
  var bits = 0;
  var index = 0;
  while (hash.length < precision) {
    if (isLongitude) {
      final mid = (lonMin + lonMax) / 2;
      final upper = longitude >= mid;
      index = index * 2 + (upper ? 1 : 0);
      upper ? lonMin = mid : lonMax = mid;
    } else {
      final mid = (latMin + latMax) / 2;
      final upper = latitude >= mid;
      index = index * 2 + (upper ? 1 : 0);
      upper ? latMin = mid : latMax = mid;
    }
    isLongitude = !isLongitude;
    if (++bits == 5) {
      hash.write(_base32[index]);
      bits = 0;
      index = 0;
    }
  }
  return hash.toString();
}

const _maxPrefixPrecision = 5;

// Préfixes des cellules qui recouvrent le disque. La précision est la plus fine dont une cellule reste plus grande que le rayon : une grille 3 × 3 autour du centre suffit alors.
Set<String> geohashPrefixesAround(
  double latitude,
  double longitude,
  double radiusInMeters,
) {
  final metersPerLonDegree =
      _metersPerDegree * math.cos(latitude * math.pi / 180).abs();
  var precision = _maxPrefixPrecision;
  while (precision > 1 &&
      (_cellHeightInDegrees(precision) * _metersPerDegree < radiusInMeters ||
          _cellWidthInDegrees(precision) * metersPerLonDegree <
              radiusInMeters)) {
    precision--;
  }
  final latStep = radiusInMeters / _metersPerDegree;
  final lonStep = radiusInMeters / metersPerLonDegree;
  return {
    for (final dLat in [-latStep, 0.0, latStep])
      for (final dLon in [-lonStep, 0.0, lonStep])
        geohashFor(
          (latitude + dLat).clamp(-90.0, 90.0),
          _wrapLongitude(longitude + dLon),
          precision: precision,
        ),
  };
}

// 5 bits par caractère, en alternant longitude puis latitude.
double _cellHeightInDegrees(int precision) =>
    180 / math.pow(2, (5 * precision) ~/ 2);

double _cellWidthInDegrees(int precision) =>
    360 / math.pow(2, (5 * precision + 1) ~/ 2);

double _wrapLongitude(double longitude) => (longitude + 180) % 360 - 180;
