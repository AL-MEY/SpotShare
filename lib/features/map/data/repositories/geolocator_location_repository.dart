import 'package:geolocator/geolocator.dart';
import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/features/map/domain/repositories/location_repository.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

class GeolocatorLocationRepository implements LocationRepository {
  const GeolocatorLocationRepository(this._geolocator);

  static const _timeLimit = Duration(seconds: 10);

  final GeolocatorPlatform _geolocator;

  @override
  Future<GeoPosition> currentPosition() async {
    try {
      if (!await _geolocator.isLocationServiceEnabled()) {
        throw const LocationUnavailableFailure();
      }
      var permission = await _geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await _geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw const LocationDeniedFailure();
      }
      final position = await _geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(timeLimit: _timeLimit),
      );
      return GeoPosition(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } on Failure {
      rethrow;
    } catch (_) {
      // Délai dépassé ou erreur de la plateforme : pas de position exploitable.
      throw const LocationUnavailableFailure();
    }
  }
}
