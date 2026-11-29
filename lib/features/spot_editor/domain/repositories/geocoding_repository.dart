import 'package:spotshare/features/spot/domain/entities/geo_position.dart';
import 'package:spotshare/features/spot_editor/domain/entities/address_suggestion.dart';

// Conversion adresse <-> position. [languageCode] : langue des adresses renvoyées (« fr », « en »).
abstract interface class GeocodingRepository {
  Future<List<AddressSuggestion>> search(
    String query, {
    required String languageCode,
  });

  Future<String> addressOf(
    GeoPosition position, {
    required String languageCode,
  });
}
