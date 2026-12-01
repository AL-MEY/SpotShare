import 'package:spotshare/features/map/domain/repositories/location_repository.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class GetCurrentPosition {
  const GetCurrentPosition(this._repository);

  final LocationRepository _repository;

  Future<GeoPosition> call() => _repository.currentPosition();
}
