import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class SearchArea {
  const SearchArea({required this.center, required this.radiusInMeters});

  final GeoPosition center;
  final double radiusInMeters;

  @override
  bool operator ==(Object other) =>
      other is SearchArea &&
      other.center == center &&
      other.radiusInMeters == radiusInMeters;

  @override
  int get hashCode => Object.hash(center, radiusInMeters);
}
