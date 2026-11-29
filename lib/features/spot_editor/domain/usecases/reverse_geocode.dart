import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/geocoding_repository.dart';

// Adresse lisible d'une position (bouton « Ma position »).
class ReverseGeocode {
  const ReverseGeocode(this._repository);

  final GeocodingRepository _repository;

  Future<String> call(GeoPosition position, {required String languageCode}) =>
      _repository.addressOf(position, languageCode: languageCode);
}
