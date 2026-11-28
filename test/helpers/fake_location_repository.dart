import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/map/domain/repositories/location_repository.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class FakeLocationRepository implements LocationRepository {
  FakeLocationRepository({this.position = paris, this.failure});

  static const paris = GeoPosition(latitude: 48.8566, longitude: 2.3522);

  GeoPosition position;
  Failure? failure;
  int requests = 0;

  @override
  Future<GeoPosition> currentPosition() async {
    requests++;
    final failure = this.failure;
    if (failure != null) throw failure;
    return position;
  }
}
