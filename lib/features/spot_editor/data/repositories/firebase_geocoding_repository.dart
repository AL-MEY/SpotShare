import 'package:spotshare/core/error/failure.dart';
import 'package:spotshare/core/error/firebase_failure.dart';
import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot_editor/data/datasources/geocoding_remote_data_source.dart';
import 'package:spotshare/features/spot_editor/data/mappers/address_suggestion_mapper.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';
import 'package:spotshare/features/spot_editor/domain/repositories/geocoding_repository.dart';

class FirebaseGeocodingRepository implements GeocodingRepository {
  FirebaseGeocodingRepository(this._remote);

  final GeocodingRemoteDataSource _remote;

  @override
  Future<List<AddressSuggestion>> search(
    String query, {
    required String languageCode,
  }) async {
    try {
      final dtos = await _remote.search(query, languageCode: languageCode);
      return [for (final dto in dtos) dto.toEntity()];
    } catch (e) {
      throw failureFrom(e);
    }
  }

  @override
  Future<String> addressOf(
    GeoPosition position, {
    required String languageCode,
  }) async {
    try {
      final dtos = await _remote.reverse(
        latitude: position.latitude,
        longitude: position.longitude,
        languageCode: languageCode,
      );
      // Aucune adresse connue à cet endroit (en mer, par exemple).
      if (dtos.isEmpty) throw const NotFoundFailure();
      return dtos.first.label;
    } catch (e) {
      throw failureFrom(e);
    }
  }
}
