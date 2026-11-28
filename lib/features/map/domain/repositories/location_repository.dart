import 'package:spotshare/features/spot/domain/entities/geo_position.dart';

abstract interface class LocationRepository {
  // Demande la permission si besoin ; lève LocationDeniedFailure ou LocationUnavailableFailure.
  Future<GeoPosition> currentPosition();
}
