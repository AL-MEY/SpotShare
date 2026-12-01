import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

String _coordinates(GeoPosition p) => '${p.latitude},${p.longitude}';

Uri directionsUrl(GeoPosition destination, {required bool apple}) => apple
    ? Uri.https('maps.apple.com', '/', {
        'daddr': _coordinates(destination),
        'dirflg': 'w',
      })
    : Uri.https('www.google.com', '/maps/dir/', {
        'api': '1',
        'destination': _coordinates(destination),
        'travelmode': 'walking',
      });

Uri placeUrl(
  GeoPosition position, {
  required String label,
  required bool apple,
}) => apple
    ? Uri.https('maps.apple.com', '/', {
        'll': _coordinates(position),
        'q': label,
      })
    : Uri.https('www.google.com', '/maps/search/', {
        'api': '1',
        'query': _coordinates(position),
      });
